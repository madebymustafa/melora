import SwiftUI

/// Lists the books of one category with progress and a follow toggle.
struct CategoryDetailView: View {
    @Environment(\.router) private var router
    let category: Category
    var onSelectBook: (Book) -> Void = { _ in }

    @Environment(MockRepository.self) private var repo
    @State private var isFollowing = false
    @State private var isRefreshing = false

    private var books: [Book] { repo.books(inCategory: category.id) }

    var body: some View {
        ScrollView {
            LazyVStack(spacing: 0) {
                ForEach(Array(books.enumerated()), id: \.element.id) { index, book in
                    Button { onSelectBook(book); router?.push(book) } label: {
                        CategoryBookRow(
                            book: book,
                            authorName: repo.author(book.authorId)?.name ?? "",
                            listened: repo.user?.progress[book.id] ?? 0
                        )
                    }
                    .buttonStyle(.pressable)
                    .appear(delay: min(Double(index) * 0.05, 0.4))
                    .scrollTransition { content, phase in
                        content
                            .opacity(phase.isIdentity ? 1 : 0.3)
                            .scaleEffect(phase.isIdentity ? 1 : 0.95)
                    }
                    if index < books.count - 1 {
                        Divider().overlay(Color.Theme.border).padding(.leading, 80)
                    }
                }
            }
            .padding(.horizontal, Spacing.md)
        }
        .background(Color.Theme.background)
        .refreshable { try? await Task.sleep(for: .seconds(1)) }
        .navigationTitle(category.name)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    withAnimation(Motion.spring) { isFollowing.toggle() }
                } label: {
                    HStack(spacing: Spacing.xs) {
                        KitIcon(isFollowing ? "checkmark" : "plus", size: 16)
                        Text(isFollowing ? "Following" : "Follow").font(.system(size: 14, weight: .medium))
                    }
                    .foregroundStyle(Color.Theme.foreground)
                    .padding(.horizontal, Spacing.xs)
                }
                .buttonStyle(.pressable)
                .sensoryFeedback(.selection, trigger: isFollowing)
            }
        }
    }
}

/// One book row: cover, title, author and progress / duration.
private struct CategoryBookRow: View {
    let book: Book
    let authorName: String
    let listened: Int

    private var isFinished: Bool { listened >= book.durationSeconds && listened > 0 }
    private var progress: Double {
        book.durationSeconds > 0 ? min(1, Double(listened) / Double(book.durationSeconds)) : 0
    }

    var body: some View {
        HStack(spacing: Spacing.md) {
            BookCover(book: book, width: 64, cornerRadius: Radius.sm)
            VStack(alignment: .leading, spacing: Spacing.xs) {
                Text(book.title)
                    .font(.system(size: 14, weight: .medium))
                    .foregroundStyle(Color.Theme.foreground)
                    .lineLimit(1)
                Text(authorName)
                    .font(.system(size: 12))
                    .foregroundStyle(Color.Theme.foreground(0.7))
                    .lineLimit(1)
                status
            }
            Spacer(minLength: 0)
            Image("icon-ellipsis-vertical")
                .renderingMode(.template)
                .resizable()
                .frame(width: 16, height: 16)
                .foregroundStyle(Color.Theme.foreground(0.8))
                .frame(maxHeight: .infinity, alignment: .top)
        }
        .frame(height: 64)
        .padding(.vertical, Spacing.sm)
        .contentShape(Rectangle())
    }

    @ViewBuilder private var status: some View {
        if isFinished {
            HStack(spacing: Spacing.xxs) {
                KitIcon("checkmark", size: 12)
                Text("Finished").font(.system(size: 12))
            }
            .foregroundStyle(Color.Theme.successBright)
        } else if listened > 0 {
            VStack(alignment: .leading, spacing: Spacing.xxs) {
                ExploreProgressBar(fraction: progress)
                Text("\(DurationFormat.short(book.durationSeconds - listened)) left")
                    .font(.system(size: 12))
                    .foregroundStyle(Color.Theme.foreground(0.6))
            }
        } else {
            Text(DurationFormat.short(book.durationSeconds))
                .font(.system(size: 12))
                .foregroundStyle(Color.Theme.foreground(0.6))
        }
    }
}

#Preview {
    let repo = MockRepository()
    NavigationStack {
        if let category = repo.categories.first {
            CategoryDetailView(category: category)
        }
    }
    .environment(repo)
}
