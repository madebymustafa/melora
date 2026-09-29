import SwiftUI

/// The Downloads section of the Bookshelf, with animated (simulated) download progress.
struct DownloadsView: View {
    @Environment(\.router) private var router
    var onSelectBook: (Book) -> Void = { _ in }
    var onExplore: () -> Void = {}

    @Environment(MockRepository.self) private var repo
    @Environment(PlayerStore.self) private var player

    @State private var states: [String: DownloadState] = [:]
    @State private var removedIDs: Set<String> = []
    @State private var hasSeeded = false

    /// Demo books listed in Downloads.
    private var books: [Book] {
        Array(repo.books.prefix(3)).filter { !removedIDs.contains($0.id) }
    }

    var body: some View {
        Group {
            if books.isEmpty {
                BookshelfEmptyState(message: BookshelfFilter.downloads.emptyMessage, onExplore: onExplore)
            } else {
                List {
                    ForEach(Array(books.enumerated()), id: \.element.id) { index, book in
                        Button { onSelectBook(book); router?.push(book) } label: {
                            DownloadRow(
                                book: book,
                                author: repo.author(book.authorId)?.name ?? "",
                                progress: repo.user?.progress[book.id] ?? 0,
                                state: states[book.id] ?? .idle,
                                showsDivider: index < books.count - 1,
                                onToggle: { toggle(book) }
                            )
                        }
                        .buttonStyle(.pressable)
                        .shelfRowStyle()
                        .contextMenu {
                            Button { player.play(book) } label: { Label("Play", systemImage: "play.fill") }
                            Button(role: .destructive) { remove(book) } label: { Label("Remove Download", systemImage: "trash") }
                        } preview: {
                            BookshelfPreviewCard(book: book, author: repo.author(book.authorId)?.name ?? "")
                        }
                        .swipeActions(edge: .trailing) {
                            Button(role: .destructive) { remove(book) } label: { Label("Remove", systemImage: "trash") }
                        }
                        .appear(delay: min(Double(index) * 0.04, 0.4))
                    }
                }
                .listStyle(.plain)
                .scrollContentBackground(.hidden)
                .sensoryFeedback(.success, trigger: completedCount)
            }
        }
        .onAppear(perform: seed)
    }

    private var completedCount: Int {
        states.values.filter { if case .done = $0 { true } else { false } }.count
    }

    /// Starts the demo: the first book is ready, the second is downloading.
    private func seed() {
        guard !hasSeeded else { return }
        hasSeeded = true
        let ids = repo.books.prefix(3).map(\.id)
        if ids.indices.contains(0) { states[ids[0]] = .done }
        if ids.indices.contains(1), let book = repo.book(ids[1]) { start(book) }
    }

    private func toggle(_ book: Book) {
        switch states[book.id] ?? .idle {
        case .idle: start(book)
        case .downloading: withAnimation(Motion.spring) { states[book.id] = .idle }
        case .done: onSelectBook(book); router?.push(book)
        }
    }

    private func start(_ book: Book) {
        states[book.id] = .downloading(0)
        Task {
            while case .downloading(let value) = states[book.id] ?? .idle {
                try? await Task.sleep(for: .milliseconds(80))
                guard case .downloading = states[book.id] ?? .idle else { return }
                let next = value + Double.random(in: 0.015...0.04)
                withAnimation(.linear(duration: 0.08)) {
                    states[book.id] = next >= 1 ? .done : .downloading(next)
                }
            }
        }
    }

    private func remove(_ book: Book) {
        withAnimation(Motion.spring) {
            states[book.id] = nil
            _ = removedIDs.insert(book.id)
        }
    }
}

/// Download lifecycle of a single book.
private enum DownloadState: Equatable {
    case idle
    case downloading(Double)
    case done
}

/// A download row: cover, metadata and a download state icon.
private struct DownloadRow: View {
    let book: Book
    let author: String
    let progress: Int
    let state: DownloadState
    let showsDivider: Bool
    let onToggle: () -> Void

    var body: some View {
        BookshelfRow(
            book: book, author: author,
            status: ShelfStatus(book: book, listened: progress, isFinished: false),
            showsDivider: showsDivider,
            trailing: AnyView(DownloadIcon(state: state, action: onToggle))
        )
    }
}

/// Download state glyph: arrow when idle, progress ring while downloading, check when done.
private struct DownloadIcon: View {
    let state: DownloadState
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Group {
                switch state {
                case .idle:
                    Image("icon-download").renderingMode(.template).resizable()
                        .foregroundStyle(Color.Theme.destructive)
                case .downloading(let value):
                    Circle().trim(from: 0, to: value)
                        .stroke(Color.Theme.destructive, style: StrokeStyle(lineWidth: 2, lineCap: .round))
                        .rotationEffect(.degrees(-90))
                        .padding(2)
                case .done:
                    Image("icon-check").renderingMode(.template).resizable()
                        .foregroundStyle(Color.Theme.successBright)
                }
            }
            .frame(width: 18, height: 18)
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Download")
    }
}

#Preview {
    NavigationStack { DownloadsView() }
        .environment(MockRepository())
        .environment(PlayerStore())
}
