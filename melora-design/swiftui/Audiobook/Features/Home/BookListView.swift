import SwiftUI

/// Full list behind a Home shelf's "Show All" or section chevron.
struct BookListView: View {
    let title: String
    let bookIds: [String]

    @Environment(MockRepository.self) private var repo

    private var books: [Book] { bookIds.compactMap(repo.book) }

    var body: some View {
        ScrollView {
            ProfileBookList(books: books, caption: caption, onSelect: { _ in })
                .padding(.horizontal, Spacing.md)
                .padding(.top, Spacing.xs)
                .padding(.bottom, Spacing.xl)
        }
        .scrollIndicators(.hidden)
        .background(Color.Theme.background)
        .navigationTitle(title)
        .navigationBarTitleDisplayMode(.inline)
    }

    private func caption(_ book: Book) -> String {
        repo.author(book.authorId)?.name ?? ""
    }
}

#Preview {
    let repo = MockRepository()
    NavigationStack {
        BookListView(title: "Editor's Pick", bookIds: repo.books.prefix(4).map(\.id))
    }
    .environment(repo)
}
