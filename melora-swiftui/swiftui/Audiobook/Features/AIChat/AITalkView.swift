import SwiftUI

/// "Talk to a Character": the portrait inside two glass rings, a karaoke-style transcript and the voice controls.
struct AITalkView: View {
    let book: Book
    let session: AIChatSession

    @State private var cursor = 0
    @State private var nextSuggestion = 0
    @State private var voiceLevel: Double = 0
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    /// Words per visual line, used to keep the active line in view.
    private let wordsPerLine = 6
    private let lineHeight: CGFloat = 28
    private let window = 6

    private var passage: String {
        if let reply = session.messages.last(where: { $0.role == .assistant && !$0.text.isEmpty }),
           session.messages.count > session.persona.history.count + 1 || session.persona.spokenSample == nil {
            return reply.text
        }
        return session.persona.spokenSample ?? session.messages.last(where: { $0.role == .assistant })?.text ?? ""
    }

    private var words: [String] { passage.split(separator: " ").map(String.init) }

    var body: some View {
        VStack(spacing: Spacing.lg) {
            hero
            transcript
            Spacer(minLength: 0)
        }
        .padding(.top, 80 - 56 + Spacing.md)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.Theme.background)
        .safeAreaInset(edge: .bottom, spacing: 0) { footer }
        .navigationBarTitleDisplayMode(.inline)
        .hidesTabBarAndMiniPlayer()
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                ToolbarIconButton(systemImage: "ellipsis") {}
                    .rotationEffect(.degrees(90))
                    .accessibilityLabel("More")
            }
        }
        .task(id: passage) { await advance() }
        .sensoryFeedback(.impact(weight: .medium), trigger: session.isReplying)
    }

    // MARK: Hero

    /// The orange sculptural artwork: the wave behind, the blurred backdrop on top.
    private var artwork: some View {
        ZStack {
            Image("talk-wave").resizable().scaledToFit()
                .frame(width: 352.575, height: 352.575)
                .rotationEffect(.degrees(-25.54))
                .offset(x: 4, y: -4)
            Image("talk-bg").resizable().scaledToFit()
                .frame(width: 386.313, height: 386.313)
                .offset(y: -1)
        }
        .frame(width: 470, height: 470)
    }

    /// Two Liquid Glass rings over the artwork. While the character speaks they
    /// pulse to a simulated voice level; when silent they settle.
    private var hero: some View {
        ZStack {
            artwork
            Circle()
                .fill(.clear)
                .frame(width: 260, height: 260)
                .glassEffect(.clear, in: Circle())
                .shadow(color: .black.opacity(0.3), radius: 12, y: 18)
                .scaleEffect(1 + voiceLevel * 0.05)
                .animation(.spring(response: 0.32, dampingFraction: 0.55), value: voiceLevel)
            Circle()
                .fill(.clear)
                .frame(width: 200, height: 200)
                .glassEffect(.clear, in: Circle())
                .shadow(color: .black.opacity(0.3), radius: 10, y: 14)
                .scaleEffect(1 + voiceLevel * 0.08)
                .animation(.spring(response: 0.26, dampingFraction: 0.5).delay(0.04), value: voiceLevel)
            AIPortrait(persona: session.persona, size: 128)
                .overlay { Circle().strokeBorder(Color.Theme.background, lineWidth: 2) }
        }
        .frame(width: 260, height: 260)
        .appear(scale: 0.9)
        .task(id: isSpeaking) { await animateVoice() }
    }

    private var isSpeaking: Bool {
        !reduceMotion && (session.isReplying || cursor < max(words.count - window, 0))
    }

    /// Random syllable-like peaks while speaking, back to rest when done.
    private func animateVoice() async {
        guard isSpeaking else { voiceLevel = 0; return }
        while !Task.isCancelled {
            voiceLevel = Double.random(in: 0.25...1)
            try? await Task.sleep(for: .milliseconds(Int.random(in: 140...260)))
            voiceLevel = Double.random(in: 0...0.3)
            try? await Task.sleep(for: .milliseconds(Int.random(in: 90...180)))
        }
    }

    // MARK: Transcript

    private var transcript: some View {
        let lineOffset = CGFloat(max(0, cursor / wordsPerLine - 3)) * lineHeight
        return Text(styled)
            .font(.system(size: 20, weight: .medium))
            .lineSpacing(8)
            .multilineTextAlignment(.leading)
            .frame(maxWidth: .infinity, alignment: .topLeading)
            .offset(y: -lineOffset)
            .frame(height: 300, alignment: .top)
            .clipped()
            .mask(
                LinearGradient(stops: [.init(color: .black.opacity(0.1), location: 0), .init(color: .black, location: 0.2),
                                       .init(color: .black, location: 0.78), .init(color: .clear, location: 1)],
                               startPoint: .top, endPoint: .bottom)
            )
            .padding(.horizontal, Spacing.lg + Spacing.md)
            .animation(.easeOut(duration: 0.3), value: cursor)
    }

    /// Spoken words are dim, the current phrase is bright, upcoming words are dim again.
    private var styled: AttributedString {
        var result = AttributedString()
        let dim = Color.Theme.foreground(0.6)
        for (index, word) in words.enumerated() {
            var piece = AttributedString(word + (index == words.count - 1 ? "" : " "))
            let active = index >= cursor && index < cursor + window
            piece.foregroundColor = active ? Color.Theme.foreground : dim
            if word.trimmingCharacters(in: .punctuationCharacters).lowercased() == "duke" {
                piece.underlineStyle = Text.LineStyle(pattern: .solid, color: Color(hex: 0x10B981))
            }
            result += piece
        }
        return result
    }

    private func advance() async {
        cursor = reduceMotion ? 14 : 0
        guard !reduceMotion else { return }
        while !Task.isCancelled, cursor < max(words.count - window, 0) {
            try? await Task.sleep(for: .milliseconds(380))
            cursor += 1
        }
    }

    // MARK: Footer

    private var footer: some View {
        HStack(spacing: Spacing.lg) {
            AICircleButton(icon: "icon-plus", label: "Add") {}
            AICircleButton(icon: "icon-feather", label: "Notes") {}
            AICircleButton(icon: "icon-more", label: "More options") {}
            Button(action: askNext) {
                Image("icon-mic").renderingMode(.template).resizable()
                    .frame(width: 16, height: 16)
                    .foregroundStyle(Color.white)
                    .frame(width: 48, height: 48)
                    .background(Color.aiMic, in: Circle())
                    .overlay { Circle().strokeBorder(Color.aiMicRing, lineWidth: 4).padding(-4) }
            }
            .buttonStyle(.pressable)
            .disabled(session.isReplying)
            .accessibilityLabel("Ask a question")
        }
        .padding(Spacing.md)
        .frame(maxWidth: .infinity)
    }

    private func askNext() {
        let list = session.persona.suggestions
        guard !list.isEmpty else { return }
        session.send(list[nextSuggestion % list.count])
        nextSuggestion += 1
    }
}
