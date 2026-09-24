import SwiftUI

/// Shared chat screen used for characters ("Ask a Character") and the author persona.
struct AIPersonaChatView: View {
    let book: Book
    let persona: AIPersona
    var initialMessage: String?

    @State private var session: AIChatSession
    @State private var draft = ""
    @State private var showTalk = false
    @FocusState private var focused: Bool

    init(book: Book, persona: AIPersona, initialMessage: String? = nil, responder: any AIChatResponding = MockAIResponder()) {
        self.book = book
        self.persona = persona
        self.initialMessage = initialMessage
        _session = State(initialValue: AIChatSession(persona: persona, responder: responder))
    }

    private var followersLabel: LocalizedStringKey { persona.kind == .author ? "Followers" : "Fans" }

    var body: some View {
        ScrollViewReader { proxy in
            ScrollView {
                VStack(spacing: Spacing.xs) {
                    header
                    ForEach(Array(session.messages.enumerated()), id: \.element.id) { index, message in
                        if let day = message.dayLabel {
                            AIDaySeparator(text: day).padding(.vertical, Spacing.xs)
                        }
                        AIChatBubble(message: message, persona: persona, showsAvatar: endsGroup(index))
                            .id(message.id)
                            .transition(.scale(scale: 0.9, anchor: .bottomLeading).combined(with: .opacity))
                    }
                    Color.clear.frame(height: 1).id("bottom")
                }
                .padding(.horizontal, Spacing.md)
                .animation(Motion.spring, value: session.messages.count)
            }
            .scrollDismissesKeyboard(.interactively)
            .defaultScrollAnchor(.bottom)
            .onChange(of: session.messages.count) { scrollToEnd(proxy) }
            .onChange(of: session.messages.last?.text) { scrollToEnd(proxy, animated: false) }
            .onChange(of: focused) { if focused { scrollToEnd(proxy) } }
        }
        .background(Color.Theme.background)
        .safeAreaInset(edge: .bottom, spacing: 0) {
            AIComposer(text: $draft, onSubmit: { send(draft) }, onVoice: { focused = false; showTalk = true },
                       onPhoto: { session.send(imageData: $0) }, focused: $focused)
                .padding(.top, Spacing.xs)
                .padding(.bottom, Spacing.xs)
        }
        .navigationBarTitleDisplayMode(.inline)
        .hidesTabBarAndMiniPlayer()
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                ToolbarIconButton(systemImage: "ellipsis") {}
                    .rotationEffect(.degrees(90))
                    .accessibilityLabel("More")
            }
        }
        .sensoryFeedback(.impact(weight: .light), trigger: session.messages.count)
        .navigationDestination(isPresented: $showTalk) {
            AITalkView(book: book, session: session)
        }
        .onAppear {
            if let initialMessage, session.messages.count <= persona.history.count + 1 { send(initialMessage) }
        }
        .onDisappear { if !showTalk { session.cancel() } }
    }

    /// An assistant bubble carries the portrait when it is the last of a run of assistant replies.
    private func endsGroup(_ index: Int) -> Bool {
        let messages = session.messages
        let message = messages[index]
        guard message.role == .assistant, !(message.text.hasPrefix("Hey ") && message.text.count < 20) else { return false }
        return index + 1 >= messages.count || messages[index + 1].role != .assistant
    }

    // MARK: Header

    private var header: some View {
        VStack(spacing: Spacing.xs) {
            AIPortrait(persona: persona, size: 64)
            VStack(spacing: Spacing.xxs) {
                AIPersonaName(name: persona.name)
                Text(persona.tagline)
                    .appFont(.sm)
                    .foregroundStyle(Color.Theme.foreground(0.8))
                    .multilineTextAlignment(.center)
                HStack(spacing: Spacing.sm) {
                    AIDetailItem(icon: "icon-map-pin", text: persona.location)
                    AIDetailItem(icon: "icon-book-open", text: persona.booksLabel)
                }
            }
            HStack(spacing: Spacing.xs) {
                AIStatTag(value: persona.headerFans ?? persona.fans, label: followersLabel)
                AIStatTag(value: persona.questions, label: "Questions")
            }
            .padding(.top, Spacing.xxs)
        }
        .padding(.top, Spacing.xs)
        .padding(.bottom, Spacing.sm)
        .appear()
    }

    // MARK: Actions

    private func send(_ text: String) {
        session.send(text)
        draft = ""
    }

    private func scrollToEnd(_ proxy: ScrollViewProxy, animated: Bool = true) {
        if animated {
            withAnimation(Motion.spring) { proxy.scrollTo("bottom", anchor: .bottom) }
        } else {
            proxy.scrollTo("bottom", anchor: .bottom)
        }
    }
}
