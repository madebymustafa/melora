import SwiftUI

/// The Bookshelf tab: filterable list or grid of the user's books, with
/// embedded Series and Downloads sections and an empty state.
///
/// ```swift
/// NavigationStack { BookshelfView(onSelectBook: { open($0) }) }
/// ```
struct BookshelfView: View {
    @Environment(\.router) private var router
    var forceEmpty = false
    var onSelectBook: (Book) -> Void = { _ in }
    var onExplore: () -> Void = {}

    @Environment(MockRepository.self) private var repo
    @Environment(PlayerStore.self) private var player

    @State private var filter: BookshelfFilter = .all
    @State private var sort: BookshelfSort = .recent
    @State private var isReversed = false
    @State private var removedIDs: Set<String> = []
    @State private var finishedIDs: Set<String> = ["book-1984"]

    init(forceEmpty: Bool = false, onSelectBook: @escaping (Book) -> Void = { _ in }, onExplore: @escaping () -> Void = {}) {
        self.forceEmpty = forceEmpty
        self.onSelectBook = onSelectBook
        self.onExplore = onExplore
    }

    var body: some View {
        VStack(spacing: 0) {
            if !forceEmpty {
                BookshelfFilterBar(selection: $filter)
                    .padding(.top, Spacing.md)
                controlsRow
                    .padding(.top, Spacing.lg)
                    .padding(.bottom, Spacing.sm)
            }
            content
                .id(filter)
                .transition(.opacity.combined(with: .scale(scale: 0.98)))
        }
        .background { Color.Theme.layout.ignoresSafeArea() }
        .navigationTitle("")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar { toolbar }
    }

    // MARK: Content

    @ViewBuilder
    private var content: some View {
        switch filter {
        case .series where !forceEmpty:
            BookshelfSeriesView(onSelectBook: onSelectBook, onExplore: onExplore)
        case .downloads where !forceEmpty:
            DownloadsView(onSelectBook: onSelectBook, onExplore: onExplore)
        default:
            if visibleBooks.isEmpty {
                BookshelfEmptyState(message: forceEmpty ? BookshelfFilter.all.emptyMessage : filter.emptyMessage, onExplore: onExplore)
            } else {
                list
            }
        }
    }

    /// "Filter" menu (sort order) on the left, reverse-order toggle on the right.
    private var controlsRow: some View {
        HStack {
            Menu {
                Picker("Sort by", selection: $sort.animation(Motion.spring)) {
                    ForEach(BookshelfSort.allCases) { Text($0.title).tag($0) }
                }
            } label: {
                HStack(spacing: Spacing.xs) {
                    Image("icon-filter").renderingMode(.template).resizable().frame(width: 16, height: 16)
                    Text("Filter").appFont(.smMedium)
                }
                .foregroundStyle(Color.Theme.foreground(0.9))
            }
            Spacer()
            Button {
                withAnimation(Motion.spring) { isReversed.toggle() }
            } label: {
                Image("icon-sort").renderingMode(.template).resizable().frame(width: 16, height: 16)
                    .foregroundStyle(Color.Theme.foreground(0.9))
            }
            .buttonStyle(.pressable)
            .accessibilityLabel("Reverse order")
        }
        .frame(height: 16)
        .padding(.horizontal, Spacing.md)
        .sensoryFeedback(.impact(flexibility: .soft), trigger: isReversed)
    }

    private var list: some View {
        List {
            ForEach(Array(visibleBooks.enumerated()), id: \.element.id) { index, book in
                Button { onSelectBook(book); router?.push(book) } label: {
                    BookshelfRow(book: book, author: authorName(book), status: status(book),
                                 showsDivider: index < visibleBooks.count - 1)
                }
                .buttonStyle(.pressable)
                .shelfRowStyle()
                .contextMenu { menu(for: book) } preview: {
                    BookshelfPreviewCard(book: book, author: authorName(book))
                }
                .swipeActions(edge: .trailing) {
                    Button(role: .destructive) { remove(book) } label: {
                        Label("Remove", systemImage: "trash")
                    }
                }
                .swipeActions(edge: .leading) {
                    Button { toggleFinished(book) } label: {
                        Label(finishedIDs.contains(book.id) ? "Unfinished" : "Finished", systemImage: "checkmark.circle")
                    }
                    .tint(Color.Theme.success)
                }
                .appear(delay: delay(index))
            }
        }
        .listStyle(.plain)
        .scrollContentBackground(.hidden)
        .sensoryFeedback(.success, trigger: finishedIDs)
    }

    @ViewBuilder
    private func menu(for book: Book) -> some View {
        Button { player.play(book) } label: { Label("Play", systemImage: "play.fill") }
        Button { toggleFinished(book) } label: {
            if finishedIDs.contains(book.id) {
                Label("Mark as Unfinished", systemImage: "arrow.uturn.backward.circle")
            } else {
                Label("Mark as Finished", systemImage: "checkmark.circle")
            }
        }
        Button(role: .destructive) { remove(book) } label: {
            Label("Remove from Shelf", systemImage: "trash")
        }
    }

    @ToolbarContentBuilder
    private var toolbar: some ToolbarContent {
        ToolbarItem(placement: .topBarLeading) {
            Text("Bookshelf")
                .appFont(.xlSemibold)
                .foregroundStyle(Color.Theme.foreground)
                .fixedSize()
        }
        .sharedBackgroundVisibility(.hidden)
        ToolbarItemGroup(placement: .topBarTrailing) {
            ToolbarIconButton(systemImage: "envelope") {}
                .accessibilityLabel("Messages")
            ToolbarIconButton(systemImage: "bell") {}
                .overlay(alignment: .topTrailing) {
                    Circle().fill(Color.Theme.destructive).frame(width: 4, height: 4)
                        .offset(x: -2, y: 4)
                        .allowsHitTesting(false)
                }
                .accessibilityLabel("Notifications")
        }
    }

    // MARK: Data

    private var visibleBooks: [Book] {
        guard !forceEmpty else { return [] }
        let base = repo.books.filter { !removedIDs.contains($0.id) }
        let filtered = base.filter { book in
            switch status(book) {
            case .fresh: filter == .all
            case .inProgress: filter == .all || filter == .started
            case .finished: filter == .all || filter == .finished
            }
        }
        let sorted: [Book]
        switch sort {
        case .recent: sorted = filtered.sorted { listened($0) > listened($1) }
        case .title: sorted = filtered.sorted { $0.title < $1.title }
        case .author: sorted = filtered.sorted { authorName($0) < authorName($1) }
        case .duration: sorted = filtered.sorted { $0.durationSeconds > $1.durationSeconds }
        }
        return isReversed ? sorted.reversed() : sorted
    }

    private func listened(_ book: Book) -> Int { repo.user?.progress[book.id] ?? 0 }
    private func authorName(_ book: Book) -> String { repo.author(book.authorId)?.name ?? "" }
    private func delay(_ index: Int) -> Double { min(Double(index) * 0.04, 0.4) }

    private func status(_ book: Book) -> ShelfStatus {
        ShelfStatus(book: book, listened: listened(book), isFinished: finishedIDs.contains(book.id))
    }

    private func remove(_ book: Book) {
        withAnimation(Motion.spring) { _ = removedIDs.insert(book.id) }
    }

    private func toggleFinished(_ book: Book) {
        withAnimation(Motion.spring) {
            if finishedIDs.contains(book.id) {
                finishedIDs.remove(book.id)
            } else {
                finishedIDs.insert(book.id)
            }
        }
    }
}

#Preview("Bookshelf") {
    NavigationStack { BookshelfView() }
        .environment(MockRepository())
        .environment(PlayerStore())
}

#Preview("Empty") {
    NavigationStack { BookshelfView(forceEmpty: true) }
        .environment(MockRepository())
        .environment(PlayerStore())
}
