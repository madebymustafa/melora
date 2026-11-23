import SwiftUI

// MARK: - Filter

/// Top-level filters shown in the Bookshelf segmented control.
enum BookshelfFilter: String, CaseIterable, Identifiable {
    case all, started, finished, series, downloads

    var id: String { rawValue }

    var title: LocalizedStringKey {
        switch self {
        case .all: "All"
        case .started: "Started"
        case .finished: "Finished"
        case .series: "Series"
        case .downloads: "Downloads"
        }
    }

    /// Plain-string title for UIKit controls.
    var localizedTitle: String {
        switch self {
        case .all: String(localized: "All")
        case .started: String(localized: "Started")
        case .finished: String(localized: "Finished")
        case .series: String(localized: "Series")
        case .downloads: String(localized: "Downloads")
        }
    }

    /// Message shown by the empty state when this filter has no books.
    var emptyMessage: LocalizedStringKey {
        switch self {
        case .all: "You don't have any books yet"
        case .started: "You haven't started a book yet"
        case .finished: "No finished books yet"
        case .series: "No series on your shelf yet"
        case .downloads: "Nothing downloaded yet"
        }
    }
}

/// Sort orders offered by the sort menu.
enum BookshelfSort: String, CaseIterable, Identifiable {
    case recent, title, author, duration

    var id: String { rawValue }

    var title: LocalizedStringKey {
        switch self {
        case .recent: "Recently Added"
        case .title: "Title"
        case .author: "Author"
        case .duration: "Duration"
        }
    }
}

// MARK: - Filter bar

/// Native segmented control for the top-level shelf filters. Wraps `UISegmentedControl`
/// so the labels can use a smaller type size and all five options stay visible.
struct BookshelfFilterBar: View {
    @Binding var selection: BookshelfFilter

    var body: some View {
        SegmentedControl(
            titles: BookshelfFilter.allCases.map(\.localizedTitle),
            selectedIndex: Binding(
                get: { BookshelfFilter.allCases.firstIndex(of: selection) ?? 0 },
                set: { selection = BookshelfFilter.allCases[$0] }
            )
        )
        .frame(height: 44)
        .padding(.horizontal, Spacing.md)
        .sensoryFeedback(.selection, trigger: selection)
    }
}

private struct SegmentedControl: UIViewRepresentable {
    let titles: [String]
    @Binding var selectedIndex: Int

    func makeCoordinator() -> Coordinator { Coordinator(self) }

    func makeUIView(context: Context) -> UISegmentedControl {
        let control = UISegmentedControl(items: titles)
        control.setTitleTextAttributes([.font: UIFont.systemFont(ofSize: 12, weight: .medium)], for: .normal)
        control.setTitleTextAttributes([.font: UIFont.systemFont(ofSize: 12, weight: .semibold)], for: .selected)
        control.apportionsSegmentWidthsByContent = true
        control.addTarget(context.coordinator, action: #selector(Coordinator.changed(_:)), for: .valueChanged)
        control.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)
        return control
    }

    func updateUIView(_ control: UISegmentedControl, context: Context) {
        context.coordinator.parent = self
        if control.selectedSegmentIndex != selectedIndex { control.selectedSegmentIndex = selectedIndex }
    }

    final class Coordinator: NSObject {
        var parent: SegmentedControl
        init(_ parent: SegmentedControl) { self.parent = parent }

        @objc func changed(_ sender: UISegmentedControl) {
            parent.selectedIndex = sender.selectedSegmentIndex
        }
    }
}

// MARK: - Status

/// Listening state of a book on the shelf.
enum ShelfStatus {
    case fresh
    case inProgress(fraction: Double, secondsLeft: Int)
    case finished

    init(book: Book, listened: Int, isFinished: Bool) {
        if isFinished {
            self = .finished
        } else if listened > 0 {
            self = .inProgress(
                fraction: Double(listened) / Double(max(book.durationSeconds, 1)),
                secondsLeft: max(book.durationSeconds - listened, 0)
            )
        } else {
            self = .fresh
        }
    }
}

// MARK: - Rows

/// Caption lines under a book title: duration, progress or finished state.
struct BookshelfStatusLines: View {
    let book: Book
    let status: ShelfStatus

    var body: some View {
        switch status {
        case .fresh:
            Text(DurationFormat.short(book.durationSeconds))
                .appFont(.xs)
                .foregroundStyle(Color.Theme.foreground(0.6))
        case .inProgress(let fraction, let left):
            VStack(alignment: .leading, spacing: Spacing.xxs) {
                ExploreProgressBar(fraction: fraction)
                Text("\(DurationFormat.short(left)) left")
                    .appFont(.xs)
                    .foregroundStyle(Color.Theme.foreground(0.6))
            }
        case .finished:
            HStack(spacing: Spacing.xxs) {
                Image("icon-check").renderingMode(.template).resizable().frame(width: 12, height: 12)
                Text("Finished").appFont(.xsMedium)
            }
            .foregroundStyle(Color.Theme.successBright)
        }
    }
}

/// A list row: cover, title, author and listening status.
struct BookshelfRow: View {
    let book: Book
    let author: String
    let status: ShelfStatus
    var showsDivider = true
    /// Trailing control shown on the title line; the "more" glyph when `nil`.
    var trailing: AnyView? = nil

    var body: some View {
        ExploreRow(showsDivider: showsDivider) {
            BookCover(book: book, width: 64)
        } content: {
            HStack(spacing: Spacing.md) {
                Text(book.title)
                    .appFont(.smMedium)
                    .foregroundStyle(Color.Theme.foreground(0.9))
                    .lineLimit(1)
                    .frame(maxWidth: .infinity, alignment: .leading)
                if let trailing { trailing } else { ExploreMoreIcon(size: 18) }
            }
            Text(author)
                .appFont(.sm)
                .foregroundStyle(Color.Theme.foreground(0.7))
                .lineLimit(1)
            BookshelfStatusLines(book: book, status: status)
        }
        .accessibilityElement(children: .combine)
    }
}

/// Context-menu preview card for a book.
struct BookshelfPreviewCard: View {
    let book: Book
    let author: String

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.sm) {
            BookCover(book: book, width: 240, cornerRadius: Radius.md)
            Text(book.title)
                .appFont(.xlSemibold)
                .foregroundStyle(Color.Theme.foreground)
                .lineLimit(2)
            Text(author)
                .appFont(.base)
                .foregroundStyle(Color.Theme.foregroundMuted)
            RatingLabel(rating: book.rating, count: book.ratingCount)
        }
        .padding(Spacing.md)
        .frame(width: 272, alignment: .leading)
        .background { Color.Theme.elevated }
    }
}

// MARK: - Empty state

/// Illustration, message and CTA shown when a filter yields no books.
struct BookshelfEmptyState: View {
    var message: LocalizedStringKey = "You don't have any books yet"
    var onExplore: () -> Void = {}

    var body: some View {
        VStack(spacing: 0) {
            ExploreEmptyIllustration(frontIcon: "icon-bookshelf")
                .padding(.bottom, 28)
                .appear()
            VStack(spacing: Spacing.xxs) {
                Text(message)
                    .appFont(.baseMedium)
                    .foregroundStyle(Color.Theme.foreground(0.9))
                Text("Add your first one by searching or exploring the library.")
                    .appFont(.xs)
                    .foregroundStyle(Color.Theme.foregroundMuted)
                    .multilineTextAlignment(.center)
                    .frame(maxWidth: 260)
            }
            .appear(delay: 0.1)
            ExplorePillButton(title: "Explore Library", action: onExplore)
                .padding(.top, Spacing.lg + Spacing.xs)
                .appear(delay: 0.2)
        }
        .padding(.horizontal, Spacing.md)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

// MARK: - Shared helpers

extension View {
    /// Applies the list-row styling shared by all Bookshelf lists.
    func shelfRowStyle() -> some View {
        self
            .listRowBackground(Color.clear)
            .listRowSeparator(.hidden)
            .listRowInsets(EdgeInsets(top: 0, leading: Spacing.md, bottom: 0, trailing: Spacing.md))
    }
}
