import SwiftUI

/// Step two of a session: confirm the invite and start listening.
struct InviteListenersView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(MockRepository.self) private var repo

    let book: Book
    var friendName = "Anna"
    let onStart: (Book, [ListenFriend]) -> Void

    var body: some View {
        VStack(spacing: Spacing.md) {
            ListenSheetHeader(title: "Choose a book to listen with \(friendName)") { dismiss() }
            VStack(spacing: Spacing.lg) {
                VStack(spacing: Spacing.xs) {
                    BookCover(book: book, width: 160, cornerRadius: Radius.sm)
                    Text(book.title).appFont(.smMedium).foregroundStyle(Color.Theme.foreground)
                        .padding(.top, Spacing.xs)
                    Text(repo.author(book.authorId)?.name ?? "")
                        .appFont(.sm).foregroundStyle(Color.Theme.foreground(0.7))
                }
                HStack(spacing: Spacing.md) {
                    Avatar(image: repo.user?.avatarImage ?? "avatar-person-06", symbol: "person.fill", size: 64)
                    KitIcon("link", size: 20).foregroundStyle(Color.Theme.foreground(0.6))
                    Avatar(image: "avatar-person-09", symbol: "person.fill", size: 64)
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .appear(delay: 0.05)

            Button { onStart(book, Array(ListenFriend.samples.prefix(3))) } label: {
                HStack(spacing: Spacing.xs) {
                    Text("Invite to Listen")
                    Image(systemName: "paperplane").font(.system(size: 14))
                }
                .appFont(.baseMedium)
                .foregroundStyle(Color.Theme.primaryForeground)
                .frame(maxWidth: .infinity)
                .frame(height: 48)
                .background(Color.Theme.primary, in: Capsule())
            }
            .buttonStyle(.pressable)
            .padding(.horizontal, Spacing.md)
            .padding(.bottom, Spacing.xs)
        }
        .background(Color.Theme.elevated)
        .toolbar(.hidden, for: .navigationBar)
        .navigationBarBackButtonHidden()
    }
}

#Preview {
    NavigationStack {
        InviteListenersView(book: MockRepository().books[0]) { _, _ in }
    }
    .environment(MockRepository())
}
