import SwiftUI

/// Share card preview with a format picker, plus system sharing.
struct ShareBookSheet: View {
    let book: Book

    private enum Format: String, CaseIterable, Identifiable {
        case reels = "Reels", story = "Story", tikTok = "TikTok", post = "Post"
        var id: String { rawValue }
    }

    @Environment(MockRepository.self) private var repo
    @State private var format: Format = .reels

    private var message: String { "I just finished listening to \(book.title)" }

    var body: some View {
        VStack(spacing: Spacing.md) {
            Picker("Format", selection: $format) {
                ForEach(Format.allCases) { Text($0.rawValue).tag($0) }
            }
            .pickerStyle(.segmented)
            .controlSize(.large)

            card

            ShareLink(
                item: message,
                subject: Text(book.title),
                preview: SharePreview(book.title, image: Image(book.coverImage))
            ) {
                HStack(spacing: Spacing.xs) {
                    Text("Share as \(format.rawValue.lowercased())")
                    KitIcon("square.and.arrow.up", size: 16)
                }
                .font(.system(size: 14, weight: .medium))
                .foregroundStyle(Color.Theme.primaryForeground)
                .frame(maxWidth: .infinity)
                .frame(height: 48)
                .background(Color.Theme.primary, in: Capsule())
            }
            .buttonStyle(.pressable)
        }
        .padding(.horizontal, Spacing.md)
        .padding(.bottom, Spacing.md)
        .extrasSheet(title: "Share")
        .presentationDetents([.large])
        .presentationDragIndicator(.visible)
        .sensoryFeedback(.selection, trigger: format)
    }

    private var card: some View {
        let tint = Color(hexString: book.coverColor)
        return VStack(spacing: 0) {
            Spacer(minLength: 0)
            BookCover(book: book, width: format == .post ? 150 : 256, cornerRadius: Radius.sm)
                .shadow(color: .black.opacity(0.3), radius: 16, y: 8)
            VStack(spacing: Spacing.xs) {
                Text(book.title).font(.system(size: 13, weight: .medium))
                Text(repo.author(book.authorId)?.name ?? "")
                    .font(.system(size: 13))
                    .foregroundStyle(Color.Theme.foreground(0.8))
            }
            .padding(.top, Spacing.md)
            Text("\u{1F389}")
                .font(.system(size: 24))
                .padding(.top, Spacing.lg)
            Text(message)
                .font(.system(size: 24, weight: .medium))
                .multilineTextAlignment(.center)
                .padding(.horizontal, Spacing.xl)
                .padding(.top, Spacing.xs)
            Spacer(minLength: 0)
        }
        .foregroundStyle(Color.Theme.foreground)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background {
            LinearGradient(
                colors: [tint.opacity(0.6), Color.Theme.cardInner],
                startPoint: .top, endPoint: .bottom
            )
        }
        .clipShape(RoundedRectangle(cornerRadius: Radius.xl, style: .continuous))
    }
}

#Preview {
    let repo = MockRepository()
    return Color.clear.sheet(isPresented: .constant(true)) { ShareBookSheet(book: repo.books[0]) }
        .environment(repo).environment(PlayerStore())
}
