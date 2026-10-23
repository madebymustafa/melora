import SwiftUI

// MARK: - ProfileBookshelfView
//
// The user's books with listening progress (content of the profile's Bookshelf tab).

struct ProfileBookshelfView: View {
    @Environment(MockRepository.self) private var repo

    private var items: [ProfileShelfItem] {
        repo.books.prefix(8).enumerated().map { index, book in
            let listened = repo.user?.progress[book.id] ?? (index % 3 == 2 ? book.durationSeconds : index % 3 * 1_800)
            return ProfileShelfItem(book: book, authorName: repo.author(book.authorId)?.name ?? "", listened: listened)
        }
    }

    var body: some View {
        LazyVStack(spacing: 0) {
            ForEach(Array(items.enumerated()), id: \.element.id) { index, item in
                ProfileShelfRow(item: item)
                if index < items.count - 1 {
                    Rectangle().fill(Color.Theme.border).frame(height: 0.5).padding(.leading, 80)
                }
            }
        }
    }
}

// MARK: - Model

struct ProfileShelfItem: Identifiable {
    let book: Book
    let authorName: String
    let listened: Int

    var id: String { book.id }
    var isFinished: Bool { listened >= book.durationSeconds }
    var fraction: Double { min(1, Double(listened) / Double(max(1, book.durationSeconds))) }
    var remaining: Int { max(0, book.durationSeconds - listened) }
}

// MARK: - Row

private struct ProfileShelfRow: View {
    let item: ProfileShelfItem
    @State private var barProgress = 0.0

    var body: some View {
        HStack(spacing: Spacing.md) {
            BookCover(book: item.book, width: 64, cornerRadius: Radius.sm)

            VStack(alignment: .leading, spacing: 4) {
                Text(item.book.title)
                    .appFont(.smMedium)
                    .foregroundStyle(Color.Theme.foreground)
                    .lineLimit(1)
                Text(item.authorName)
                    .appFont(.xs)
                    .foregroundStyle(Color.Theme.foregroundMuted)

                if item.isFinished {
                    Label("Finished", systemImage: "checkmark")
                        .appFont(.xs)
                        .foregroundStyle(Color.Theme.successBright)
                } else {
                    Capsule()
                        .fill(Color.Theme.foreground(0.12))
                        .frame(width: 100, height: 4)
                        .overlay(alignment: .leading) {
                            Capsule()
                                .fill(Color.Theme.foreground)
                                .frame(width: 100 * item.fraction * barProgress, height: 4)
                        }
                        .padding(.top, 4)
                    Text("\(DurationFormat.short(item.remaining)) left")
                        .appFont(.xs)
                        .foregroundStyle(Color.Theme.foreground(0.7))
                }
            }
            Spacer(minLength: 0)
            LucideIcon("ellipsis", size: 16)
                .rotationEffect(.degrees(90))
                .foregroundStyle(Color.Theme.foreground(0.7))
        }
        .padding(.vertical, Spacing.sm)
        .accessibilityElement(children: .combine)
        .task {
            try? await Task.sleep(for: .milliseconds(250))
            withAnimation(.smooth(duration: 0.8)) { barProgress = 1 }
        }
    }
}

#Preview {
    ScrollView { ProfileBookshelfView().padding() }
        .environment(MockRepository())
}
