import SwiftUI

/// "No connection" state with a retry action and a shortcut to downloaded books.
struct OfflineView: View {
    @Environment(MockRepository.self) private var repo

    private var downloads: [Book] { Array(repo.books.prefix(3)) }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Spacing.lg) {
                banner
                    .appear(delay: 0.05)
                if !downloads.isEmpty {
                    downloadsSection
                        .padding(.horizontal, Spacing.md)
                        .appear(delay: 0.15)
                }
            }
            .padding(.bottom, Spacing.xl)
        }
        .scrollBounceBehavior(.basedOnSize)
        .background(Color.Theme.background)
    }

    /// Red connectivity banner.
    private var banner: some View {
        HStack(alignment: .top, spacing: Spacing.xs) {
            LucideIcon("wifi-off", size: 16)
                .padding(.top, 2)
            VStack(alignment: .leading, spacing: Spacing.xxs) {
                Text("You're Offline")
                    .appFont(.lgMedium)
                Text("No internet connection right now. Don't worry, you can still enjoy your downloads.")
                    .appFont(.sm)
            }
            Spacer(minLength: 0)
        }
        .foregroundStyle(Color.white)
        .padding(.horizontal, Spacing.md)
        .padding(.vertical, Spacing.md)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(p3Dark: (0.86, 0.15, 0.15), p3Light: (0.86, 0.15, 0.15)))
    }

    private var downloadsSection: some View {
        VStack(alignment: .leading, spacing: Spacing.md) {
            Text("Downloads")
                .appFont(.lgMedium)
                .foregroundStyle(Color.Theme.foreground)
            ForEach(Array(downloads.enumerated()), id: \.element.id) { index, book in
                HStack(alignment: .top, spacing: Spacing.sm) {
                    BookCover(book: book, width: 64, cornerRadius: Radius.sm)
                    VStack(alignment: .leading, spacing: Spacing.xxs) {
                        Text(book.title)
                            .appFont(.smMedium)
                            .foregroundStyle(Color.Theme.foreground)
                            .lineLimit(1)
                        Text(repo.author(book.authorId)?.name ?? "")
                            .appFont(.xs)
                            .foregroundStyle(Color.Theme.foregroundMuted)
                            .lineLimit(1)
                        ExploreProgressBar(fraction: 0.2 + 0.3 * Double(index))
                            .padding(.top, Spacing.xxs)
                        Text(DurationFormat.short(book.durationSeconds) + " left")
                            .appFont(.xs)
                            .foregroundStyle(Color.Theme.foreground(0.7))
                    }
                    Spacer(minLength: 0)
                    LucideIcon("download", size: 16)
                        .foregroundStyle(Color(p3Dark: (0.95, 0.25, 0.3), p3Light: (0.86, 0.15, 0.15)))
                }
            }
        }
    }
}

#Preview {
    OfflineView()
        .environment(MockRepository())
}
