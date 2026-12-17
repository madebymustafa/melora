import SwiftUI

/// Celebration card shown when a book ends: cover, a short summary and three
/// follow-up actions, floating over the dimmed player.
struct FinishedListeningView: View {
    let book: Book
    let onClose: () -> Void

    @Environment(\.router) private var router
    @State private var showShare = false

    var body: some View {
        ZStack {
            Color(hexString: book.coverColor).opacity(0.55).ignoresSafeArea()
            Color.black.opacity(0.7).ignoresSafeArea()
            card
        }
        .foregroundStyle(Color.Theme.foreground)
        // Floats over the always-dark player and the confetti art is drawn on dark.
        .environment(\.colorScheme, .dark)
        .sheet(isPresented: $showShare) { ShareBookSheet(book: book) }
    }

    private var card: some View {
        VStack(spacing: Spacing.lg) {
            BookCover(book: book, width: 128, cornerRadius: Radius.sm)
                .appear(delay: 0.1, scale: 0.8, animation: Motion.pop)

            VStack(spacing: Spacing.xs) {
                Text("You\u{2019}ve finished \(book.title)!")
                    .font(.system(size: 16, weight: .medium))
                Text("\(DurationFormat.short(book.durationSeconds)) well spent. Ready to share your thoughts?")
                    .font(.system(size: 14))
                    .foregroundStyle(Color.Theme.foreground(0.7))
                    .multilineTextAlignment(.center)
            }
            .padding(.horizontal, Spacing.md)

            VStack(spacing: Spacing.sm) {
                Button {
                    onClose()
                    router?.push(AppRoute.reviews(book))
                } label: {
                    HStack(spacing: Spacing.xs) {
                        Image("icon-star").renderingMode(.template).resizable().frame(width: 16, height: 16)
                        Text("Rate & Review").font(.system(size: 14, weight: .medium))
                    }
                    .foregroundStyle(Color.Theme.primaryForeground)
                    .frame(maxWidth: .infinity)
                    .frame(height: 48)
                    .background(Color.Theme.primary, in: Capsule())
                }
                Button { showShare = true } label: {
                    HStack(spacing: Spacing.xs) {
                        KitIcon("square.and.arrow.up", size: 16)
                        Text("Share Progress").font(.system(size: 14, weight: .medium))
                    }
                    .frame(maxWidth: .infinity)
                    .frame(height: 48)
                }
                Button(action: onClose) {
                    Text("Discover What\u{2019}s Next")
                        .font(.system(size: 14, weight: .medium))
                        .frame(maxWidth: .infinity)
                        .frame(height: 48)
                }
            }
            .buttonStyle(.pressable)
        }
        .padding(Spacing.md)
        .padding(.top, Spacing.xl + Spacing.xs)
        .padding(.bottom, Spacing.xs)
        .frame(maxWidth: .infinity)
        .background(alignment: .top) {
            Image("finished-confetti")
                .resizable()
                .scaledToFit()
                .padding(.top, -5)
                .allowsHitTesting(false)
        }
        .background(Color.Theme.elevated, in: RoundedRectangle(cornerRadius: Radius.xxl, style: .continuous))
        .clipShape(RoundedRectangle(cornerRadius: Radius.xxl, style: .continuous))
        .padding(.horizontal, Spacing.md)
    }
}

#Preview {
    FinishedListeningView(book: MockRepository().books[0]) {}
        .environment(MockRepository()).environment(PlayerStore())
}
