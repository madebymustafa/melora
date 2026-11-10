import SwiftUI

// MARK: - Router
//
// Each tab owns a `Router` (a navigation path). Screens push values onto it
// and `.appDestinations()` maps those values to screens, so any screen can
// open a book, author, narrator, series or category from anywhere in a tab.

@Observable
final class Router {
    var path = NavigationPath()

    func push<V: Hashable>(_ value: V) { path.append(value) }
    func popToRoot() { path = NavigationPath() }
}

extension EnvironmentValues {
    /// The router of the current tab, if any.
    @Entry var router: Router?
}

/// Secondary destinations that are not a plain model type.
enum AppRoute: Hashable {
    /// Always the book detail, even for books that belong to a series.
    case bookDetail(Book)
    case reviews(Book)
    case characters(Book)
    case askAuthor(Book)
    /// Chat with one character of a book.
    case characterChat(Book, AIPersona)
    /// "Show All" list for a Home shelf.
    case bookList(String, [String])
}

extension View {
    /// Registers every app-wide navigation destination.
    /// Also gives every screen a minimal (icon-only) back button.
    func appDestinations() -> some View {
        self
            .toolbarRole(.editor)
            .navigationDestination(for: Book.self) { BookEntryView(book: $0).toolbarRole(.editor) }
            .navigationDestination(for: Author.self) { AuthorProfileView(author: $0).toolbarRole(.editor) }
            .navigationDestination(for: Narrator.self) { NarratorProfileView(narrator: $0).toolbarRole(.editor) }
            .navigationDestination(for: Series.self) { SeriesDetailView(series: $0).toolbarRole(.editor) }
            .navigationDestination(for: Category.self) { CategoryDetailView(category: $0).toolbarRole(.editor) }
            .navigationDestination(for: AppRoute.self) { route in
                Group {
                    switch route {
                    case .bookDetail(let book): BookDetailView(book: book)
                    case .reviews(let book): RatingReviewsView(book: book)
                    case .characters(let book): MeetCharactersView(book: book)
                    case .askAuthor(let book): AskAuthorView(book: book)
                    case .characterChat(let book, let persona): CharacterChatView(book: book, character: persona)
                    case .bookList(let title, let ids): BookListView(title: title, bookIds: ids)
                    }
                }
                .toolbarRole(.editor)
            }
    }
}

/// A NavigationStack backed by its own `Router`.
struct RoutedStack<Root: View>: View {
    @State private var router = Router()
    @ViewBuilder let root: () -> Root

    var body: some View {
        NavigationStack(path: $router.path) {
            root().appDestinations()
        }
        .environment(\.router, router)
    }
}

/// Opening a book: books that belong to a series open the full-screen series
/// page first (its Listen button continues to the book detail); others open
/// the book detail directly.
struct BookEntryView: View {
    let book: Book
    @Environment(MockRepository.self) private var repo

    var body: some View {
        if let series = repo.series.first(where: { $0.bookIds.contains(book.id) }) {
            SeriesDetailView(series: series)
        } else {
            BookDetailView(book: book)
        }
    }
}
