import SwiftUI

/// "Ask a Character": chat with one character from the book.
struct CharacterChatView: View {
    let book: Book
    let character: AIPersona
    var initialMessage: String?

    var body: some View {
        AIPersonaChatView(book: book, persona: character, initialMessage: initialMessage)
    }
}

#Preview {
    let repo = MockRepository()
    NavigationStack {
        if let book = repo.book("book-dune") {
            CharacterChatView(book: book, character: AIPersonaCatalog.characters(for: book)[0])
        }
    }
    .environment(repo)
}
