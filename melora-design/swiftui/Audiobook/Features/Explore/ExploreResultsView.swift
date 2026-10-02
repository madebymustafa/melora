import SwiftUI

/// Search results for the active scope, with a filter/sort bar and an empty state.
struct ExploreResultsView: View {
    @Environment(\.router) private var router
    let query: String
    let scope: ExploreScope
    @Binding var filter: ExploreFilter
    @Binding var sort: ExploreSort
    var onSelectBook: (Book) -> Void
    var onSelectAuthor: (Author) -> Void
    var onSelectNarrator: (Narrator) -> Void
    var onSelectSeries: (Series) -> Void
    var onBrowse: () -> Void

    @Environment(MockRepository.self) private var repo
    @State private var showFilter = false
    @State private var showSort = false

    private var engine: ExploreSearchEngine { ExploreSearchEngine(repo: repo) }
    private var books: [Book] { engine.books(query: query, filter: filter, sort: sort) }
    private var authors: [Author] { engine.authors(query: query) }
    private var narrators: [Narrator] { engine.narrators(query: query) }
    private var series: [Series] { engine.series(query: query) }

    private var isEmpty: Bool {
        switch scope {
        case .books: books.isEmpty
        case .authors: authors.isEmpty
        case .narrators: narrators.isEmpty
        case .series: series.isEmpty
        }
    }

    var body: some View {
        ScrollView {
            LazyVStack(spacing: 0) {
                if isEmpty {
                    emptyState
                        .transition(.opacity.combined(with: .scale(scale: 0.96)))
                } else {
                    ExploreToolbar(onFilter: { showFilter = true }, onSort: { showSort = true })
                        .padding(.top, Spacing.md)
                        .padding(.bottom, Spacing.lg - Spacing.sm)
                        .appear()
                    list
                }
            }
            .padding(.horizontal, Spacing.md)
            .animation(Motion.spring, value: isEmpty)
            .animation(Motion.spring, value: books.map(\.id))
        }
        .scrollDismissesKeyboard(.interactively)
        .sheet(isPresented: $showFilter) {
            ExploreFilterSheet(filter: $filter)
                .presentationDetents([.large])
                .presentationDragIndicator(.hidden)
        }
        .sheet(isPresented: $showSort) {
            ExploreSortSheet(sort: $sort)
                .presentationDetents([.height(560)])
                .presentationDragIndicator(.hidden)
        }
    }

    @ViewBuilder
    private var list: some View {
        switch scope {
        case .books:
            ForEach(Array(books.enumerated()), id: \.element.id) { index, book in
                Button { onSelectBook(book); router?.push(book) } label: {
                    BookResultRow(book: book, author: repo.author(book.authorId)?.name ?? "",
                                  progress: repo.user?.progress[book.id] ?? 0,
                                  showsDivider: index < books.count - 1)
                }
                .buttonStyle(.pressable)
                .rowStyle(index: index)
            }
        case .authors:
            ForEach(Array(authors.enumerated()), id: \.element.id) { index, author in
                Button { onSelectAuthor(author); router?.push(author) } label: {
                    let titles = repo.books(by: author.id)
                    PersonResultRow(name: author.name, image: author.avatarImage, symbol: author.avatarSymbol,
                                    followers: author.followers, titleCount: titles.count,
                                    newRelease: index == 0 ? titles.last?.title : nil,
                                    showsDivider: index < authors.count - 1)
                }
                .buttonStyle(.pressable)
                .rowStyle(index: index)
            }
        case .narrators:
            ForEach(Array(narrators.enumerated()), id: \.element.id) { index, narrator in
                Button { onSelectNarrator(narrator); router?.push(narrator) } label: {
                    PersonResultRow(name: narrator.name, image: narrator.avatarImage, symbol: narrator.avatarSymbol,
                                    followers: narrator.followers,
                                    titleCount: repo.books.filter { $0.narratorId == narrator.id }.count,
                                    newRelease: nil, showsDivider: index < narrators.count - 1)
                }
                .buttonStyle(.pressable)
                .rowStyle(index: index)
            }
        case .series:
            ForEach(Array(series.enumerated()), id: \.element.id) { index, item in
                Button { onSelectSeries(item); router?.push(item) } label: {
                    let seriesBooks = item.bookIds.compactMap(repo.book)
                    SeriesResultRow(series: item, books: seriesBooks,
                                    authorName: seriesBooks.first.flatMap { repo.author($0.authorId)?.name } ?? "",
                                    showsDivider: index < series.count - 1)
                }
                .buttonStyle(.pressable)
                .rowStyle(index: index)
            }
        }
    }

    private var emptyState: some View {
        VStack(spacing: 0) {
            ExploreEmptyIllustration()
                .padding(.bottom, 28)
            VStack(spacing: Spacing.xxs) {
                Text("No results for ‘\(query)’")
                    .appFont(.baseMedium)
                    .foregroundStyle(Color.Theme.foreground)
                Text("Try a different keyword or check the library")
                    .appFont(.xs)
                    .foregroundStyle(Color.Theme.foregroundMuted)
            }
            .multilineTextAlignment(.center)
            ExplorePillButton(title: "Browse Popular Titles", action: onBrowse)
                .padding(.top, Spacing.lg + Spacing.xs)
        }
        .padding(.top, 80)
        .frame(maxWidth: .infinity)
        .appear()
    }
}

private extension View {
    /// Staggered entrance and scroll fade for a result row.
    func rowStyle(index: Int) -> some View {
        self
            .appear(delay: min(Double(index) * 0.04, 0.4), scale: 0.98, offset: 8)
            .exploreScrollFade()
    }
}

/// Book result row with cover, author and progress or finished state.
private struct BookResultRow: View {
    let book: Book
    let author: String
    let progress: Int
    let showsDivider: Bool

    private var remaining: Int { max(book.durationSeconds - progress, 0) }
    private var isFinished: Bool { progress >= book.durationSeconds }

    var body: some View {
        ExploreRow(showsDivider: showsDivider) {
            BookCover(book: book, width: 64, cornerRadius: Radius.sm)
        } content: {
            ExploreTitleLine {
                Text(book.title)
                    .appFont(.xsMedium)
                    .foregroundStyle(Color.Theme.foreground)
                    .lineLimit(1)
            }
            Text(author)
                .appFont(.xs)
                .foregroundStyle(Color.Theme.foreground(0.7))
                .lineLimit(1)
            if isFinished {
                HStack(spacing: Spacing.xxs) {
                    Image("icon-check").renderingMode(.template).resizable().frame(width: 12, height: 12)
                    Text("Finished").appFont(.xsMedium)
                }
                .foregroundStyle(Color.Theme.successBright)
            } else if progress > 0 {
                VStack(alignment: .leading, spacing: Spacing.xxs) {
                    ExploreProgressBar(fraction: Double(progress) / Double(book.durationSeconds))
                    Text("\(DurationFormat.short(remaining)) left")
                        .font(.system(size: 11, weight: .medium))
                        .foregroundStyle(Color.Theme.foreground(0.6))
                }
            } else {
                Text(DurationFormat.short(book.durationSeconds))
                    .font(.system(size: 11, weight: .medium))
                    .foregroundStyle(Color.Theme.foreground(0.6))
            }
        }
    }
}

/// Author or narrator result row.
private struct PersonResultRow: View {
    let name: String
    let image: String?
    let symbol: String
    let followers: Int
    let titleCount: Int
    let newRelease: String?
    let showsDivider: Bool

    var body: some View {
        ExploreRow(spacing: Spacing.xs, showsDivider: showsDivider) {
            Avatar(image: image, symbol: symbol, size: 64)
        } content: {
            ExploreTitleLine {
                HStack(spacing: Spacing.xxs) {
                    Text(name)
                        .appFont(.smMedium)
                        .foregroundStyle(Color.Theme.foreground(0.9))
                        .lineLimit(1)
                    PersonVerifiedBadge()
                }
            }
            HStack(spacing: Spacing.xxs) {
                Text("\(ExploreCount.compact(followers)) Followers")
                Text("•").foregroundStyle(Color.Theme.foreground(0.5))
                Text(titleCount == 1 ? "1 Title" : "\(titleCount) Titles")
            }
            .appFont(.xs)
            .foregroundStyle(Color.Theme.foreground(0.6))
            if let newRelease {
                HStack(spacing: Spacing.xs) {
                    Image("icon-feather-plus").renderingMode(.template).resizable().frame(width: 12, height: 12)
                    Text("New Release Coming: “\(newRelease)”").lineLimit(1)
                }
                .appFont(.xs)
                .foregroundStyle(Color.Theme.foreground(0.6))
            }
        }
    }
}

/// Series result row: cover with a "Series" pill, author and total length.
private struct SeriesResultRow: View {
    let series: Series
    let books: [Book]
    let authorName: String
    let showsDivider: Bool

    var body: some View {
        ExploreRow(showsDivider: showsDivider) {
            Group {
                if let first = books.first {
                    BookCover(book: first, width: 64, cornerRadius: Radius.sm)
                } else {
                    Color.Theme.muted.frame(width: 64, height: 64)
                }
            }
            .overlay(alignment: .bottom) {
                Text("Series")
                    .font(.system(size: 11, weight: .medium))
                    .foregroundStyle(Color.white)
                    .padding(.horizontal, Spacing.xs)
                    .frame(height: 20)
                    .background(.ultraThinMaterial, in: Capsule())
                    .overlay { Capsule().strokeBorder(Color.white.opacity(0.2), lineWidth: 0.5) }
                    .padding(.bottom, Spacing.xxs)
            }
        } content: {
            ExploreTitleLine {
                Text(series.title)
                    .appFont(.xsMedium)
                    .foregroundStyle(Color.Theme.foreground)
                    .lineLimit(1)
            }
            Text(authorName)
                .appFont(.xs)
                .foregroundStyle(Color.Theme.foreground(0.7))
                .lineLimit(1)
            Text(DurationFormat.short(books.reduce(0) { $0 + $1.durationSeconds }))
                .appFont(.xs)
                .foregroundStyle(Color.Theme.foreground(0.6))
        }
    }
}
