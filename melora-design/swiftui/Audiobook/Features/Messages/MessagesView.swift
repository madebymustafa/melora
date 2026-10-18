import SwiftUI

/// DirectConversation list with search and swipe actions. Tapping a row opens `ChatView`.
struct MessagesView: View {
    @State private var conversations = DirectConversation.samples
    @State private var query = ""

    private var filtered: [DirectConversation] {
        guard !query.isEmpty else { return conversations }
        return conversations.filter {
            $0.contact.name.localizedCaseInsensitiveContains(query)
                || ($0.lastMessage?.preview.localizedCaseInsensitiveContains(query) ?? false)
        }
    }

    var body: some View {
        Group {
            Group {
                if filtered.isEmpty {
                    if query.isEmpty {
                        ContentUnavailableView("No messages", systemImage: "bubble.left.and.bubble.right",
                                               description: Text("Start a chat with a friend."))
                    } else {
                        ContentUnavailableView.search(text: query)
                    }
                } else {
                    list
                }
            }
            .background(Color.Theme.background)
            .navigationBarTitleDisplayMode(.inline)
            .searchable(text: $query, placement: .navigationBarDrawer(displayMode: .always), prompt: "Search")
            .navigationDestination(for: DirectConversation.self) { ChatView(conversation: $0) }
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Text("Messages").appFont(.xlSemibold).foregroundStyle(Color.Theme.foreground).fixedSize()
                }
                .sharedBackgroundVisibility(.hidden)
                ToolbarItem(placement: .topBarTrailing) {
                    Button {} label: {
                        Image("icon-square-pen").renderingMode(.template).resizable()
                            .frame(width: 20, height: 20)
                            .foregroundStyle(Color.Theme.foreground)
                    }
                    .accessibilityLabel("New message")
                }
            }
        }
    }

    private var list: some View {
        List {
            ForEach(Array(filtered.enumerated()), id: \.element.id) { index, conversation in
                NavigationLink(value: conversation) {
                    DirectConversationRow(conversation: conversation)
                }
                .navigationLinkIndicatorVisibility(.hidden)
                .listRowBackground(Color.clear)
                .listRowInsets(EdgeInsets(top: Spacing.sm, leading: Spacing.md, bottom: Spacing.sm, trailing: Spacing.md))
                .alignmentGuide(.listRowSeparatorLeading) { _ in 64 + Spacing.md }
                .listRowSeparatorTint(Color.Theme.border)
                // Separators only between rows: none above the first or below the last.
                .listRowSeparator(index == 0 ? .hidden : .visible, edges: .top)
                .listRowSeparator(index == filtered.count - 1 ? .hidden : .visible, edges: .bottom)
                .appear(delay: min(Double(index), 8) * Motion.stagger, scale: 0.97, offset: 10)
                .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                    Button("Delete", systemImage: "trash", role: .destructive) { delete(conversation) }
                    Button(conversation.isMuted ? "Unmute" : "Mute",
                           systemImage: conversation.isMuted ? "bell" : "bell.slash") { toggleMute(conversation) }
                        .tint(Color.Theme.warning)
                }
                .swipeActions(edge: .leading) {
                    Button(conversation.isUnread ? "Read" : "Unread",
                           systemImage: conversation.isUnread ? "envelope.open" : "envelope.badge") { toggleUnread(conversation) }
                        .tint(Color.Theme.info)
                }
            }
        }
        .listStyle(.plain)
        .scrollContentBackground(.hidden)
    }

    private func update(_ conversation: DirectConversation, _ change: (inout DirectConversation) -> Void) {
        guard let index = conversations.firstIndex(where: { $0.id == conversation.id }) else { return }
        withAnimation(Motion.spring) { change(&conversations[index]) }
    }

    private func delete(_ conversation: DirectConversation) {
        withAnimation(Motion.spring) { conversations.removeAll { $0.id == conversation.id } }
    }

    private func toggleMute(_ conversation: DirectConversation) { update(conversation) { $0.isMuted.toggle() } }
    private func toggleUnread(_ conversation: DirectConversation) { update(conversation) { $0.isUnread.toggle() } }
}

/// One row of the conversation list.
private struct DirectConversationRow: View {
    let conversation: DirectConversation

    var body: some View {
        HStack(spacing: Spacing.md) {
            DirectAvatar(contact: conversation.contact, size: 44)
            VStack(alignment: .leading, spacing: Spacing.xs) {
                HStack(spacing: Spacing.xxs) {
                    Text(conversation.contact.name)
                        .appFont(.smMedium)
                        .foregroundStyle(Color.Theme.foreground(0.9))
                    if conversation.contact.isVerified { FeedVerifiedBadge() }
                    if conversation.isMuted {
                        KitIcon("bell", size: 12).foregroundStyle(Color.Theme.foregroundMuted)
                    }
                    Spacer(minLength: 0)
                    KitIcon("chevron.right", size: 14).foregroundStyle(Color.Theme.foreground(0.7))
                }
                HStack(spacing: Spacing.xxs) {
                    Text(conversation.lastMessage?.preview ?? "")
                        .font(.system(size: 12, weight: conversation.isUnread ? .medium : .regular))
                        .foregroundStyle(Color.Theme.foreground(conversation.isUnread ? 0.9 : 0.6))
                        .lineLimit(1)
                    if let last = conversation.lastMessage {
                        Text("\u{2022}")
                        Text(directShortAgo(last.date))
                    }
                }
                .appFont(.xs)
                .foregroundStyle(Color.Theme.foreground(0.5))
            }
        }
    }
}

#Preview {
    NavigationStack { MessagesView() }
        .environment(MockRepository())
        .environment(PlayerStore())
}
