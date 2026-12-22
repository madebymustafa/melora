import SwiftUI

/// Two-step "Write a review" flow followed by a small celebratory success state.
///
/// 1. Pick the emotions the title evoked.
/// 2. Rate with stars and write a few words.
///
/// The finished review is handed to `onSubmit`; `onFinish` fires when the
/// user leaves the flow (Back on step 1, Cancel, or Done on the success state).
struct WriteReviewFlowView: View {
    let book: Book
    var onSubmit: (Review) -> Void
    let onFinish: () -> Void

    @Environment(MockRepository.self) private var repo
    @State private var step: Step = .feelings
    @State private var movingForward = true
    @State private var selectedEmotions: Set<String> = []
    @State private var rating = 0
    @State private var text = ""
    @FocusState private var editorFocused: Bool

    private enum Step { case feelings, write, success }

    private static let characterLimit = 500

    init(book: Book, onSubmit: @escaping (Review) -> Void = { _ in }, onFinish: @escaping () -> Void) {
        self.book = book
        self.onSubmit = onSubmit
        self.onFinish = onFinish
    }

    var body: some View {
        ZStack {
            Color.Theme.background.ignoresSafeArea()
            switch step {
            case .feelings: feelingsStep.transition(transition)
            case .write: writeStep.transition(transition)
            case .success: successStep.transition(.opacity.combined(with: .scale(scale: 0.96)))
            }
        }
    }

    private var transition: AnyTransition {
        .asymmetric(
            insertion: .offset(x: movingForward ? 60 : -60).combined(with: .opacity),
            removal: .offset(x: movingForward ? -60 : 60).combined(with: .opacity)
        )
    }

    private func go(to next: Step, forward: Bool) {
        movingForward = forward
        withAnimation(Motion.spring) { step = next }
    }

    // MARK: Step 1 — feelings

    private var feelingsStep: some View {
        VStack(spacing: Spacing.md) {
            HStack {
                Button(action: onFinish) {
                    HStack(spacing: Spacing.sm) {
                        KitIcon("chevron.left", size: 20)
                        Text("Back").appFont(.lgMedium)
                    }
                    .foregroundStyle(Color.Theme.foreground)
                }
                .buttonStyle(.pressable)
                Spacer()
            }

            Spacer()

            VStack(spacing: Spacing.sm) {
                Text("How did this title make you feel?")
                    .appFont(.lgMedium)
                    .foregroundStyle(Color.Theme.foreground)
                    .multilineTextAlignment(.center)
                Text("Pick the emotions that best match your listening experience.")
                    .appFont(.xs)
                    .foregroundStyle(Color.Theme.foregroundMuted)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, Spacing.sm)

                ReviewWrapLayout {
                    ForEach(Array(ReviewEmotion.all.enumerated()), id: \.element.id) { offset, emotion in
                        EmotionChip(
                            emotion: emotion,
                            isSelected: selectedEmotions.contains(emotion.id)
                        ) {
                            withAnimation(Motion.pop) {
                                if selectedEmotions.contains(emotion.id) {
                                    selectedEmotions.remove(emotion.id)
                                } else {
                                    selectedEmotions.insert(emotion.id)
                                }
                            }
                        }
                        .appear(delay: 0.1 + Double(offset) * 0.04, scale: 0.7, offset: 8)
                    }
                }
                .padding(.top, Spacing.sm)
            }
            .padding(Spacing.lg)
            .frame(maxWidth: .infinity)
            .background(Color.Theme.elevated, in: RoundedRectangle(cornerRadius: Radius.xl, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: Radius.xl, style: .continuous)
                    .strokeBorder(Color.Theme.border, lineWidth: 0.5)
            }

            PrimaryButton("Next") {
                go(to: .write, forward: true)
            }
        }
        .padding(.horizontal, Spacing.md)
        .padding(.top, Spacing.lg)
        .padding(.bottom, Spacing.xs)
    }

    // MARK: Step 2 — rate and write

    private var writeStep: some View {
        VStack(spacing: Spacing.md) {
            HStack {
                Button("Cancel") { onFinish() }
                    .appFont(.base)
                    .foregroundStyle(Color.Theme.foreground)
                    .buttonStyle(.pressable)
                Spacer()
                Button(action: submit) {
                    Text("Send")
                        .appFont(.baseMedium)
                        .foregroundStyle(Color.Theme.primaryForeground)
                        .padding(.horizontal, Spacing.lg)
                        .frame(height: 40)
                        .background(Color.Theme.primary, in: Capsule())
                }
                .buttonStyle(.pressable)
                .disabled(!canSend)
                .opacity(canSend ? 1 : 0.4)
                .animation(Motion.spring, value: canSend)
            }

            bookRow

            VStack(spacing: Spacing.sm) {
                HStack(alignment: .top, spacing: Spacing.sm) {
                    Avatar(image: repo.user?.avatarImage, symbol: repo.user?.avatarSymbol ?? "person.fill", size: 32)
                    ZStack(alignment: .topLeading) {
                        if text.isEmpty {
                            Text("Share your thoughts…")
                                .foregroundStyle(Color.Theme.foregroundMuted)
                                .padding(.top, 8)
                                .padding(.leading, 5)
                                .allowsHitTesting(false)
                        }
                        TextEditor(text: $text)
                            .scrollContentBackground(.hidden)
                            .foregroundStyle(Color.Theme.foreground)
                            .focused($editorFocused)
                            .onChange(of: text) { _, newValue in
                                if newValue.count > Self.characterLimit {
                                    text = String(newValue.prefix(Self.characterLimit))
                                }
                            }
                    }
                    .appFont(.lg)
                }

                ratingBar
            }
            .padding(Spacing.md)
            .background(Color.Theme.elevated, in: RoundedRectangle(cornerRadius: Radius.xl, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: Radius.xl, style: .continuous)
                    .strokeBorder(Color.Theme.border, lineWidth: 0.5)
            }
        }
        .padding(.horizontal, Spacing.md)
        .padding(.top, Spacing.lg)
        .padding(.bottom, Spacing.xs)
        .task {
            try? await Task.sleep(for: .milliseconds(450))
            editorFocused = true
        }
    }

    private var bookRow: some View {
        HStack(spacing: Spacing.sm) {
            BookCover(book: book, width: 56)
            VStack(alignment: .leading, spacing: 2) {
                Text(book.title)
                    .appFont(.xsMedium)
                    .foregroundStyle(Color.Theme.foreground)
                Text(repo.author(book.authorId)?.name ?? "")
                    .appFont(.xs)
                    .foregroundStyle(Color.Theme.foreground(0.7))
            }
            Spacer()
        }
        .padding(Spacing.xs)
        .background(Color.Theme.elevated, in: RoundedRectangle(cornerRadius: Radius.md, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: Radius.md, style: .continuous)
                .strokeBorder(Color.Theme.border, lineWidth: 0.5)
        }
    }

    private var ratingBar: some View {
        StarRatingInput(rating: $rating, size: 32, spacing: 8,
                        filledColor: Color(dark: 0xF0ABFC, light: 0xC026D3))
            .padding(.vertical, Spacing.md)
            .frame(maxWidth: .infinity)
            .background(Color.Theme.background, in: RoundedRectangle(cornerRadius: Radius.lg, style: .continuous))
            // Rating keeps the keyboard up so the reader can keep typing.
    }

    private var canSend: Bool {
        rating > 0 && !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    private func submit() {
        let tags = ReviewEmotion.all
            .filter { selectedEmotions.contains($0.id) }
            .map { $0.label.lowercased() }
        let review = Review(
            id: UUID().uuidString,
            bookId: book.id,
            userName: "You",
            rating: rating,
            text: text.trimmingCharacters(in: .whitespacesAndNewlines),
            tags: tags,
            likes: 0,
            comments: 0,
            date: Date.now.formatted(.iso8601.year().month().day())
        )
        editorFocused = false
        onSubmit(review)
        go(to: .success, forward: true)
    }

    // MARK: Success

    private var successStep: some View {
        VStack(spacing: Spacing.lg) {
            Spacer()
            ReviewSuccessBadge()
                .frame(height: 220)
            VStack(spacing: Spacing.sm) {
                Text("Thanks for your review!")
                    .appFont(.title)
                    .foregroundStyle(Color.Theme.foreground)
                    .appear(delay: 0.7)
                Text("Your thoughts help other listeners find their next story.")
                    .appFont(.base)
                    .foregroundStyle(Color.Theme.foregroundMuted)
                    .multilineTextAlignment(.center)
                    .appear(delay: 0.8)
                StarRatingDisplay(rating: Double(rating), size: 22, spacing: 6)
                    .padding(.top, Spacing.xs)
                    .appear(delay: 0.9)
            }
            .padding(.horizontal, Spacing.lg)
            Spacer()
            PrimaryButton("Done", action: onFinish)
                .padding(.horizontal, Spacing.md)
                .appear(delay: 1.0)
        }
        .padding(.bottom, Spacing.xs)
    }
}

// MARK: - Emotions & mood copy

private struct ReviewEmotion: Identifiable {
    let emoji: String
    let label: String
    var id: String { label }

    static let all: [ReviewEmotion] = [
        .init(emoji: "😂", label: "Funny"), .init(emoji: "🥰", label: "Heartwarming"),
        .init(emoji: "😴", label: "Boring"), .init(emoji: "😕", label: "Confusing"),
        .init(emoji: "😊", label: "Cozy"), .init(emoji: "🧑‍🏫", label: "Informative"),
        .init(emoji: "💡", label: "Inspiring"), .init(emoji: "🤯", label: "Mind-blowing"),
        .init(emoji: "💪", label: "Motivating"), .init(emoji: "📖", label: "Page-turner"),
        .init(emoji: "🙄", label: "Predictable"), .init(emoji: "😮", label: "Unpredictable")
    ]
}

private struct EmotionChip: View {
    let emotion: ReviewEmotion
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: Spacing.xs) {
                Text(emotion.emoji).font(.system(size: 12))
                Text(emotion.label).appFont(isSelected ? .smMedium : .sm)
            }
            .foregroundStyle(isSelected ? Color.Theme.foreground : Color.Theme.foreground(0.6))
            .padding(.horizontal, Spacing.md)
            .frame(height: 40)
            .overlay {
                Capsule().strokeBorder(isSelected ? Color.Theme.foreground(0.9) : Color.Theme.border, lineWidth: isSelected ? 1 : 0.5)
            }
            .contentShape(Capsule())
        }
        .buttonStyle(.pressable)
        .sensoryFeedback(.selection, trigger: isSelected)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}

// MARK: - Success badge

/// Pops in a badge, draws its checkmark and bursts a little confetti.
private struct ReviewSuccessBadge: View {
    @State private var badgeVisible = false
    @State private var check: CGFloat = 0
    @State private var burst = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private let palette: [Color] = [
        Color.Theme.warning, Color.Theme.successBright, Color.Theme.info,
        Color.Theme.destructive, Color.Theme.foreground
    ]

    var body: some View {
        ZStack {
            ForEach(0..<18, id: \.self) { index in
                let angle = Double(index) / 18 * 2 * .pi + Double(index % 3) * 0.12
                let distance: CGFloat = 80 + CGFloat((index * 37) % 50)
                RoundedRectangle(cornerRadius: 2)
                    .fill(palette[index % palette.count])
                    .frame(width: index.isMultiple(of: 2) ? 8 : 5, height: index.isMultiple(of: 2) ? 5 : 10)
                    .rotationEffect(.degrees(burst ? Double(index) * 70 : 0))
                    .offset(x: burst ? cos(angle) * distance : 0, y: burst ? sin(angle) * distance : 0)
                    .opacity(burst ? 0 : 1)
                    .animation(.easeOut(duration: 1.3).delay(Double(index % 4) * 0.04), value: burst)
            }

            Circle()
                .fill(Color.Theme.success)
                .frame(width: 104, height: 104)
                .overlay {
                    ReviewCheckShape()
                        .trim(from: 0, to: check)
                        .stroke(Color.white, style: StrokeStyle(lineWidth: 7, lineCap: .round, lineJoin: .round))
                        .frame(width: 44, height: 34)
                }
                .scaleEffect(badgeVisible || reduceMotion ? 1 : 0.2)
                .opacity(badgeVisible ? 1 : 0)
                .breathing(amount: 0.03, period: 3)
        }
        .sensoryFeedback(.success, trigger: badgeVisible)
        .task {
            withAnimation(Motion.pop.delay(0.1)) { badgeVisible = true }
            try? await Task.sleep(for: .milliseconds(450))
            withAnimation(.easeOut(duration: 0.4)) { check = 1 }
            try? await Task.sleep(for: .milliseconds(250))
            burst = !reduceMotion
        }
    }
}

private struct ReviewCheckShape: Shape {
    nonisolated func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.minX, y: rect.midY + rect.height * 0.1))
        path.addLine(to: CGPoint(x: rect.width * 0.36, y: rect.maxY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.minY))
        return path
    }
}

#Preview {
    let repo = MockRepository()
    WriteReviewFlowView(book: repo.books[0], onFinish: {})
        .environment(repo)
        .preferredColorScheme(.dark)
}
