import Foundation
import Observation

/// Loads the bundled mock data and exposes simple lookups.
///
/// This is the single data source for the whole app. To connect a real
/// backend, keep this API and replace the loading code with network calls.
@Observable
final class MockRepository {
    private(set) var books: [Book] = []
    private(set) var authors: [Author] = []
    private(set) var narrators: [Narrator] = []
    private(set) var series: [Series] = []
    private(set) var categories: [Category] = []
    private(set) var reviews: [Review] = []
    private(set) var shelves: [Shelf] = []
    private(set) var user: UserProfile?

    init(bundle: Bundle = .main) {
        books      = Self.load("books", bundle: bundle) ?? []
        authors    = Self.load("authors", bundle: bundle) ?? []
        narrators  = Self.load("narrators", bundle: bundle) ?? []
        series     = Self.load("series", bundle: bundle) ?? []
        categories = Self.load("categories", bundle: bundle) ?? []
        reviews    = Self.load("reviews", bundle: bundle) ?? []
        shelves    = Self.load("shelves", bundle: bundle) ?? []
        user       = Self.load("user", bundle: bundle)
    }

    // MARK: Lookups

    func book(_ id: String) -> Book? { books.first { $0.id == id } }
    func author(_ id: String) -> Author? { authors.first { $0.id == id } }
    func narrator(_ id: String) -> Narrator? { narrators.first { $0.id == id } }
    func category(_ id: String) -> Category? { categories.first { $0.id == id } }
    func books(in shelf: Shelf) -> [Book] { shelf.bookIds.compactMap(book) }
    func books(by authorId: String) -> [Book] { books.filter { $0.authorId == authorId } }
    func books(inCategory id: String) -> [Book] { books.filter { $0.categoryIds.contains(id) } }
    func reviews(for bookId: String) -> [Review] { reviews.filter { $0.bookId == bookId } }

    // MARK: Loading

    private static func load<T: Decodable>(_ name: String, bundle: Bundle) -> T? {
        guard let url = bundle.url(forResource: name, withExtension: "json") else {
            assertionFailure("Missing mock file \(name).json")
            return nil
        }
        do {
            return try JSONDecoder().decode(T.self, from: Data(contentsOf: url))
        } catch {
            assertionFailure("Failed to decode \(name).json: \(error)")
            return nil
        }
    }
}
