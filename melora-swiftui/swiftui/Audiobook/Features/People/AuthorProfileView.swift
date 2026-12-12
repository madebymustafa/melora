import SwiftUI

/// Profile of an author: bio, follower stats and all of their titles.
struct AuthorProfileView: View {
    let author: Author
    var onSelectBook: (Book) -> Void = { _ in }

    @Environment(MockRepository.self) private var repo

    var body: some View {
        PersonProfileScaffold(
            name: author.name,
            roleLabel: "Author",
            avatarSymbol: author.avatarSymbol,
            avatarImage: author.avatarImage,
            bio: author.bio,
            followers: author.followers,
            books: repo.books(by: author.id),
            caption: { book in
                "Narrated by: \(repo.narrator(book.narratorId)?.name ?? "")"
            },
            onSelectBook: onSelectBook,
            showsAskAI: true,
            releaseNote: String(localized: "New Release Coming: “Nexus”")
        )
    }
}

#Preview {
    let repo = MockRepository()
    NavigationStack {
        if let author = repo.authors.first { AuthorProfileView(author: author) }
    }
    .environment(repo)
    .environment(PlayerStore())
}
