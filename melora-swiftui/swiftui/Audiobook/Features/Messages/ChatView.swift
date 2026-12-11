import SwiftUI

/// A single chat thread with a glass composer and a mocked auto-reply.
struct ChatView: View {
    @Environment(PlayerStore.self) private var player

    let conversation: DirectConversation

    @State private var messages: [DirectMessage]
    @State private var draft = ""
    @State private var isTyping = false
    @State private var replyCount = 0
    @State private var replyTask: Task<Void, Never>?
    @FocusState private var focused: Bool

    init(conversation: DirectConversation) {
        self.conversation = conversation
        _messages = State(initialValue: conversation.messages)
    }

    private var contact: DirectContact { conversation.contact }
    private var canSend: Bool { !draft.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }

    private enum Item: Identifiable {
        case day(String)
        case message(DirectMessage, tail: Bool)

        var id: String {
            switch self {
            case .day(let label): "day-\(label)"
            case .message(let message, _): message.id.uuidString
            }
        }
    }

    private var items: [Item] {
        let calendar = Calendar.current
        var result: [Item] = []
        var lastDay: Date?
        for (index, message) in messages.enumerated() {
            let day = calendar.startOfDay(for: message.date)
            if day != lastDay {
                result.append(.day(dayLabel(day)))
                lastDay = day
            }
            let next = messages.indices.contains(index + 1) ? messages[index + 1] : nil
            let tail = next == nil
                || next?.isMine != message.isMine
                || calendar.startOfDay(for: next?.date ?? message.date) != day
            result.append(.message(message, tail: tail))
        }
        return result
    }

    private func dayLabel(_ day: Date) -> String {
        if Calendar.current.isDateInToday(day) { return "Today" }
        if Calendar.current.isDateInYesterday(day) { return "Yesterday" }
        return day.formatted(date: .abbreviated, time: .omitted)
    }

    var body: some View {
        ScrollViewReader { proxy in
            ScrollView {
                LazyVStack(spacing: 6) {
                    ForEach(items) { item in
                        switch item {
                        case .day(let label):
                            Text(label)
                                .appFont(.xs)
                                .foregroundStyle(Color.Theme.foregroundMuted)
                                .padding(.horizontal, Spacing.xs)
                                .padding(.vertical, 4)
                                .background(Color.Theme.elevated, in: RoundedRectangle(cornerRadius: Radius.sm, style: .continuous))
                                .padding(.vertical, Spacing.xs)
                        case .message(let message, let tail):
                            DirectMessageRow(message: message, contact: contact, tail: tail)
                                .transition(.scale(scale: 0.8, anchor: message.isMine ? .bottomTrailing : .bottomLeading)
                                    .combined(with: .opacity))
                        }
                    }
                    if isTyping {
                        DirectTypingIndicator(contact: contact)
                            .transition(.scale(scale: 0.8, anchor: .bottomLeading).combined(with: .opacity))
                    }
                    Color.clear.frame(height: 1).id("bottom")
                }
                .padding(.horizontal, Spacing.md)
                .padding(.top, Spacing.xs)
            }
            .defaultScrollAnchor(.bottom)
            .scrollDismissesKeyboard(.interactively)
            .onChange(of: messages.count) { scrollToEnd(proxy) }
            .onChange(of: isTyping) { scrollToEnd(proxy) }
            .onChange(of: focused) { scrollToEnd(proxy) }
        }
        .background(Color.Theme.background)
        .safeAreaInset(edge: .bottom) { composer }
        .navigationBarTitleDisplayMode(.inline)
        .hidesTabBarAndMiniPlayer()
        .toolbar {
            ToolbarItem(placement: .principal) {
                HStack(spacing: Spacing.xs) {
                    DirectAvatar(contact: contact, size: 28)
                    Text(contact.name).appFont(.lgMedium).foregroundStyle(Color.Theme.foreground)
                    if contact.isVerified { FeedVerifiedBadge() }
                }
            }
            ToolbarItem(placement: .topBarTrailing) {
                Menu {
                    Button("Clear chat", systemImage: "trash", role: .destructive) {
                        withAnimation(Motion.spring) { messages = [] }
                    }
                } label: {
                    KitIcon("ellipsis", size: 14).rotationEffect(.degrees(90))
                        .foregroundStyle(Color.Theme.foreground)
                }
            }
        }
        .onDisappear { replyTask?.cancel() }
    }

    // MARK: Composer

    private var composer: some View {
        HStack(spacing: Spacing.xs) {
            Menu {
                Button("Share current book", systemImage: "book.closed") { shareCurrentBook() }
                    .disabled(player.book == nil)
            } label: {
                Image("icon-plus").renderingMode(.template).resizable()
                    .frame(width: 16, height: 16)
                    .foregroundStyle(Color.Theme.foreground(0.7))
                    .frame(width: 48, height: 48)
                    .background(Color.Theme.elevated, in: Circle())
            }
            .accessibilityLabel("Add")

            TextField("", text: $draft, prompt: Text("Message...").foregroundStyle(Color.Theme.foregroundMuted))
                .focused($focused)
                .appFont(.base)
                .foregroundStyle(Color.Theme.foreground)
                .submitLabel(.send)
                .onSubmit(send)
                .padding(.horizontal, Spacing.md + Spacing.xxs)
                .frame(height: 48)
                .background(Color.Theme.elevated, in: RoundedRectangle(cornerRadius: 24, style: .continuous))

            Button {} label: {
                Image("icon-camera").renderingMode(.template).resizable()
                    .frame(width: 16, height: 16)
                    .foregroundStyle(Color.Theme.foreground(0.7))
                    .frame(width: 48, height: 48)
                    .background(Color.Theme.elevated, in: Circle())
            }
            .buttonStyle(.pressable)
            .accessibilityLabel("Camera")
        }
        .padding(.horizontal, Spacing.md)
        .padding(.vertical, Spacing.xs)
    }

    // MARK: Actions

    private func scrollToEnd(_ proxy: ScrollViewProxy) {
        withAnimation(Motion.spring) { proxy.scrollTo("bottom", anchor: .bottom) }
    }

    private func send() {
        let text = draft.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty else { return }
        draft = ""
        withAnimation(Motion.spring) {
            messages.append(DirectMessage(kind: .text(text), isMine: true, date: .now))
        }
        scheduleReply()
    }

    private func shareCurrentBook() {
        guard let book = player.book else { return }
        withAnimation(Motion.spring) {
            messages.append(DirectMessage(kind: .book(coverImage: book.coverImage), isMine: true, date: .now))
        }
        scheduleReply()
    }

    /// Shows the typing indicator, then delivers a canned reply.
    private func scheduleReply() {
        replyTask?.cancel()
        replyTask = Task {
            try? await Task.sleep(for: .milliseconds(700))
            guard !Task.isCancelled else { return }
            withAnimation(Motion.spring) { isTyping = true }
            try? await Task.sleep(for: .milliseconds(1800))
            guard !Task.isCancelled else { return }
            let replies = contact.replies.isEmpty ? ["Sounds good!"] : contact.replies
            let text = replies[replyCount % replies.count]
            replyCount += 1
            withAnimation(Motion.spring) {
                isTyping = false
                messages.append(DirectMessage(kind: .text(text), isMine: false, date: .now))
            }
        }
    }
}

// MARK: - Message row

private struct DirectMessageRow: View {
    let message: DirectMessage
    let contact: DirectContact
    let tail: Bool

    var body: some View {
        HStack(alignment: .bottom, spacing: Spacing.xs) {
            if message.isMine {
                Spacer(minLength: 56)
            } else {
                Group {
                    if tail { DirectAvatar(contact: contact, size: 28) }
                    else { Color.clear.frame(width: 28, height: 28) }
                }
            }
            content
            if !message.isMine { Spacer(minLength: 56) }
        }
    }

    @ViewBuilder
    private var content: some View {
        switch message.kind {
        case .text(let text):
            Text(text)
                .appFont(.base)
                .foregroundStyle(message.isMine ? Color.white : Color.Theme.foreground)
                .padding(.horizontal, Spacing.md)
                .padding(.vertical, Spacing.sm)
                .background(
                    message.isMine ? Color(hex: 0xF43F5E) : Color.Theme.elevated,
                    in: DirectBubbleShape(isMine: message.isMine, tail: tail)
                )
        case .book(let image):
            Image(image)
                .resizable().scaledToFill()
                .frame(width: 96, height: 128)
                .clipShape(RoundedRectangle(cornerRadius: Radius.md, style: .continuous))
        }
    }
}

/// Rounded bubble with a tighter corner on the tail side.
private struct DirectBubbleShape: Shape {
    let isMine: Bool
    let tail: Bool

    nonisolated func path(in rect: CGRect) -> Path {
        let small: CGFloat = tail ? 6 : 20
        return UnevenRoundedRectangle(
            topLeadingRadius: 20,
            bottomLeadingRadius: isMine ? 20 : small,
            bottomTrailingRadius: isMine ? small : 20,
            topTrailingRadius: 20,
            style: .continuous
        ).path(in: rect)
    }
}

// MARK: - Typing indicator

private struct DirectTypingIndicator: View {
    let contact: DirectContact
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        HStack(alignment: .bottom, spacing: Spacing.xs) {
            DirectAvatar(contact: contact, size: 28)
            TimelineView(.animation(paused: reduceMotion)) { context in
                let t = context.date.timeIntervalSinceReferenceDate
                HStack(spacing: 5) {
                    ForEach(0..<3, id: \.self) { index in
                        let wave = reduceMotion ? 0.5 : (sin(t * 5 - Double(index) * 0.9) + 1) / 2
                        Circle()
                            .fill(Color.Theme.foregroundMuted)
                            .frame(width: 7, height: 7)
                            .offset(y: CGFloat(-wave) * 4)
                            .opacity(0.5 + wave * 0.5)
                    }
                }
            }
            .padding(.horizontal, 14)
            .frame(height: 40)
            .background(Color.Theme.elevated, in: DirectBubbleShape(isMine: false, tail: true))
            Spacer(minLength: 56)
        }
        .accessibilityLabel("\(contact.name) is typing")
    }
}

#Preview {
    NavigationStack { ChatView(conversation: DirectConversation.samples[0]) }
        .environment(MockRepository())
        .environment(PlayerStore())
}
