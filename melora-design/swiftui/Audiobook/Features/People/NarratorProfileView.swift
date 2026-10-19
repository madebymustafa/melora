import SwiftUI

/// Profile of a narrator: bio, follower stats and every title they have voiced.
struct NarratorProfileView: View {
    let narrator: Narrator
    var onSelectBook: (Book) -> Void = { _ in }

    @Environment(MockRepository.self) private var repo

    private var books: [Book] { repo.books.filter { $0.narratorId == narrator.id } }

    var body: some View {
        PersonProfileScaffold(
            name: narrator.name,
            roleLabel: "Narrator",
            avatarSymbol: narrator.avatarSymbol,
            avatarImage: narrator.avatarImage,
            bio: narrator.bio,
            followers: narrator.followers,
            books: books,
            caption: { book in
                "Written by: \(repo.author(book.authorId)?.name ?? "")"
            },
            onSelectBook: onSelectBook
        )
    }
}

#Preview {
    let repo = MockRepository()
    NavigationStack {
        if let narrator = repo.narrators.first { NarratorProfileView(narrator: narrator) }
    }
    .environment(repo)
    .environment(PlayerStore())
}
