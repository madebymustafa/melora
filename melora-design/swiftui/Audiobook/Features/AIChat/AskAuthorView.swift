import SwiftUI

/// "Ask the Author": Q&A with the author persona, with suggested questions and streamed answers.
struct AskAuthorView: View {
    let book: Book
    @Environment(MockRepository.self) private var repo

    var body: some View {
        let name = repo.author(book.authorId)?.name ?? "The Author"
        AIPersonaChatView(book: book, persona: AIPersonaCatalog.author(named: name, book: book))
    }
}

#Preview {
    let repo = MockRepository()
    NavigationStack {
        if let book = repo.book("book-dune") {
            AskAuthorView(book: book)
        }
    }
    .environment(repo)
}
