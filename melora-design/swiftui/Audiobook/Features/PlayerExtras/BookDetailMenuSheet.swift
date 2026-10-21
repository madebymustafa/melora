import SwiftUI

/// The "..." menu of the book detail screen: a native list of actions.
struct BookDetailMenuSheet: View {
    let book: Book

    private enum DownloadState { case idle, downloading, done }

    @Environment(\.dismiss) private var dismiss
    @Environment(MockRepository.self) private var repo
    @Environment(\.router) private var router
    @State private var onShelf = true
    @State private var finished = true
    @State private var download: DownloadState = .idle
    @State private var showShare = false
    @State private var tick = 0

    var body: some View {
        List {
            row(onShelf ? "Remove from Shelf" : "Add to Bookshelf",
                icon: "icon-heart-filled",
                tint: onShelf ? Color.Theme.destructive : nil) { onShelf.toggle() }
            row(finished ? "Mark as Unread" : "Mark as Finished",
                icon: "icon-check",
                tint: finished ? Color.Theme.successBright : nil) { finished.toggle() }
            downloadRow
            row("View author", icon: "icon-feather") {
                if let author = repo.author(book.authorId) { dismiss(); router?.push(author) }
            }
            row("View narrator", icon: "icon-microphone") {
                if let narrator = repo.narrator(book.narratorId) { dismiss(); router?.push(narrator) }
            }
            row("Share with Friends", icon: "icon-share") { showShare = true }
        }
        .listStyle(.insetGrouped)
        .extrasSheet(title: LocalizedStringKey(book.title))
        .presentationDetents([.medium])
        .presentationDragIndicator(.visible)
        .sensoryFeedback(.impact(weight: .light), trigger: tick)
        .sensoryFeedback(.success, trigger: download == .done)
        .sheet(isPresented: $showShare) { ShareBookSheet(book: book) }
    }

    private var downloadRow: some View {
        row(download == .done ? "Downloaded" : download == .downloading ? "Downloading..." : "Download for Offline",
            icon: download == .done ? "icon-check" : "icon-download",
            tint: download == .done ? Color.Theme.successBright : nil,
            trailing: {
                if download == .downloading { ProgressView() }
            }
        ) {
            switch download {
            case .idle:
                download = .downloading
                Task {
                    try? await Task.sleep(for: .seconds(1.8))
                    download = .done
                }
            case .downloading: break
            case .done: download = .idle
            }
        }
    }

    private func row<Trailing: View>(
        _ title: LocalizedStringKey,
        icon: String,
        tint: Color? = nil,
        @ViewBuilder trailing: () -> Trailing = { EmptyView() },
        action: @escaping () -> Void
    ) -> some View {
        Button {
            tick += 1
            action()
        } label: {
            HStack(spacing: Spacing.sm) {
                Image(icon)
                    .renderingMode(.template)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 20, height: 20)
                    .foregroundStyle(tint ?? Color.Theme.foreground(0.8))
                Text(title)
                    .appFont(.base)
                    .foregroundStyle(Color.Theme.foreground)
                Spacer()
                trailing()
            }
        }
    }
}

#Preview {
    let repo = MockRepository()
    return Color.clear.sheet(isPresented: .constant(true)) { BookDetailMenuSheet(book: repo.books[0]) }
        .environment(repo).environment(PlayerStore())
}
