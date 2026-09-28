import SwiftUI

/// The Series section of the Bookshelf: one row per series with stacked covers.
struct BookshelfSeriesView: View {
    @Environment(\.router) private var router
    var onSelectBook: (Book) -> Void = { _ in }
    var onExplore: () -> Void = {}

    @Environment(MockRepository.self) private var repo
    @Environment(PlayerStore.self) private var player
    @State private var removedIDs: Set<String> = []

    private var items: [Series] { repo.series.filter { !removedIDs.contains($0.id) } }

    var body: some View {
        if items.isEmpty {
            BookshelfEmptyState(message: BookshelfFilter.series.emptyMessage, onExplore: onExplore)
        } else {
            List {
                ForEach(Array(items.enumerated()), id: \.element.id) { index, series in
                    let books = series.bookIds.compactMap(repo.book)
                    if let first = books.first {
                        Button { router?.push(series) } label: {
                            SeriesRow(series: series, books: books, author: repo.author(first.authorId)?.name ?? "",
                                      showsDivider: index < items.count - 1)
                        }
                        .buttonStyle(.pressable)
                        .shelfRowStyle()
                        .contextMenu {
                            Button { player.play(first) } label: { Label("Play First Book", systemImage: "play.fill") }
                            Button(role: .destructive) { remove(series) } label: { Label("Remove Series", systemImage: "trash") }
                        } preview: {
                            BookshelfPreviewCard(book: first, author: repo.author(first.authorId)?.name ?? "")
                        }
                        .swipeActions(edge: .trailing) {
                            Button(role: .destructive) { remove(series) } label: { Label("Remove", systemImage: "trash") }
                        }
                        .appear(delay: min(Double(index) * 0.06, 0.4))
                    }
                }
            }
            .listStyle(.plain)
            .scrollContentBackground(.hidden)
        }
    }

    private func remove(_ series: Series) {
        withAnimation(Motion.spring) { _ = removedIDs.insert(series.id) }
    }
}

/// A series row: stacked covers with a "Series" tag, author and total length.
private struct SeriesRow: View {
    let series: Series
    let books: [Book]
    let author: String
    var showsDivider = true

    var body: some View {
        ExploreRow(showsDivider: showsDivider) {
            ZStack(alignment: .bottom) {
                if books.count > 1 {
                    BookCover(book: books[1], width: 64)
                        .offset(x: 8)
                        .opacity(0.6)
                }
                BookCover(book: books[0], width: 64)
                Text("Series")
                    .font(.system(size: 11, weight: .medium))
                    .foregroundStyle(Color.white)
                    .padding(.horizontal, Spacing.xs)
                    .frame(height: 20)
                    .background(.ultraThinMaterial, in: Capsule())
                    .overlay { Capsule().strokeBorder(Color.white.opacity(0.2), lineWidth: 0.5) }
                    .padding(.bottom, Spacing.xxs)
            }
            .frame(width: 72, height: 64, alignment: .leading)
        } content: {
            HStack(spacing: Spacing.md) {
                Text(series.title)
                    .appFont(.smMedium)
                    .foregroundStyle(Color.Theme.foreground(0.9))
                    .lineLimit(1)
                    .frame(maxWidth: .infinity, alignment: .leading)
                ExploreMoreIcon(size: 18)
            }
            Text(author)
                .appFont(.sm)
                .foregroundStyle(Color.Theme.foreground(0.7))
                .lineLimit(1)
            Text(DurationFormat.short(books.reduce(0) { $0 + $1.durationSeconds }))
                .appFont(.xs)
                .foregroundStyle(Color.Theme.foreground(0.6))
        }
        .accessibilityElement(children: .combine)
    }
}

#Preview {
    NavigationStack { BookshelfSeriesView() }
        .environment(MockRepository())
        .environment(PlayerStore())
}
