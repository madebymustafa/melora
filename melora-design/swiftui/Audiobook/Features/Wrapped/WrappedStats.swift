import SwiftUI

/// Aggregated listening statistics shown across the Wrapped slides.
///
/// Everything is derived from `MockRepository`; swap the initializer's source
/// for real listening history to power the screens with live data.
struct WrappedStats {
    /// A ranked row (author, narrator or genre).
    struct Entry: Identifiable {
        let id: String
        let name: String
        let value: Int
        let symbol: String
    }

    let year: Int
    let userSymbol: String
    let totalMinutes: Int
    let yearlyGoalMinutes: Int
    let completedCount: Int
    let topCategoryName: String
    let topCategoryCount: Int
    let coverBooks: [Book]
    let authors: [Entry]
    /// Genres ranked by listening hours (`value` is hours).
    let genres: [Entry]
    /// Narrators ranked by number of books (`value` is the count).
    let narrators: [Entry]
    /// Decorative colors taken from the most listened covers.
    let dataColors: [Color]

    var hours: Int { totalMinutes / 60 }

    /// Plain-text summary used by the share sheet.
    var shareText: String {
        "My \(year) Wrapped: \(hours) hours of audiobooks, \(completedCount) books finished. Top genre: \(genres.first?.name ?? topCategoryName)."
    }

    @MainActor
    init(repo: MockRepository) {
        let calendar = Calendar.current
        year = calendar.component(.year, from: .now)
        userSymbol = repo.user?.avatarSymbol ?? "person.fill"

        // Listening time
        let listened = (repo.user?.progress.values.reduce(0, +)) ?? 0
        let catalogue = repo.books.reduce(0) { $0 + $1.durationSeconds }
        let seconds = listened > 0 ? listened : catalogue
        totalMinutes = seconds > 0 ? seconds / 60 : 14_208
        let goal = (repo.user?.dailyGoalMinutes ?? 0) * 365
        yearlyGoalMinutes = goal > 0 ? goal : 18_000
        let finished = repo.books.filter {
            guard let done = repo.user?.progress[$0.id] else { return false }
            return Double(done) >= Double($0.durationSeconds) * 0.9
        }.count
        completedCount = finished > 0 ? finished : (repo.books.isEmpty ? 18 : repo.books.count)

        // Top category by number of books
        let byCount = repo.categories
            .map { ($0, repo.books(inCategory: $0.id)) }
            .sorted { $0.1.count > $1.1.count }
        let top = byCount.first
        topCategoryName = top?.0.name ?? "Classics"
        topCategoryCount = (top?.1.count).flatMap { $0 > 0 ? $0 : nil } ?? 18

        var covers = (top?.1 ?? []).sorted { $0.rating > $1.rating }
        for book in repo.books where covers.count < 6 && !covers.contains(book) { covers.append(book) }
        coverBooks = Array(covers.prefix(6))

        // Genres by hours
        let hoursByCategory: [Entry] = repo.categories.compactMap { category in
            let total = repo.books(inCategory: category.id).reduce(0) { $0 + $1.durationSeconds }
            guard total > 0 else { return nil }
            return Entry(id: category.id, name: category.name, value: max(1, Int((Double(total) / 3600).rounded())), symbol: category.symbol)
        }
        .sorted { $0.value > $1.value }
        genres = hoursByCategory.isEmpty
            ? Self.fallbackGenres
            : Array(hoursByCategory.prefix(6))

        // Authors by number of books
        let rankedAuthors: [Entry] = repo.authors.compactMap { author in
            let count = repo.books(by: author.id).count
            guard count > 0 else { return nil }
            return Entry(id: author.id, name: author.name, value: count, symbol: author.avatarSymbol)
        }
        .sorted { $0.value > $1.value }
        authors = rankedAuthors.isEmpty ? Self.fallbackAuthors : Array(rankedAuthors.prefix(7))

        // Narrators by number of books
        let rankedNarrators: [Entry] = repo.narrators.compactMap { narrator in
            let count = repo.books.filter { $0.narratorId == narrator.id }.count
            guard count > 0 else { return nil }
            return Entry(id: narrator.id, name: narrator.name, value: count, symbol: narrator.avatarSymbol)
        }
        .sorted { $0.value > $1.value }
        narrators = rankedNarrators.isEmpty ? Self.fallbackNarrators : Array(rankedNarrators.prefix(6))

        let palette = coverBooks.prefix(3).map { Color(hexString: $0.coverColor) }
        dataColors = palette.isEmpty ? [.purple, .orange, .teal] : palette
    }

    // MARK: Fallbacks (used when the repository is empty)

    private static let fallbackGenres: [Entry] = [
        ("Fantasy", 184), ("Classics", 49), ("Sci-Fi", 30), ("Non-Fiction", 18), ("Philosophy", 16), ("Adventure", 2)
    ].map { Entry(id: $0.0, name: $0.0, value: $0.1, symbol: "book.fill") }

    private static let fallbackAuthors: [Entry] = [
        ("Fyodor Dostoevsky", 8), ("Yuval Noah Harari", 5), ("Frank Herbert", 4), ("George Orwell", 3),
        ("Ivan Goncharov", 3), ("J.R.R. Tolkien", 2), ("Leo Tolstoy", 2)
    ].map { Entry(id: $0.0, name: $0.0, value: $0.1, symbol: "person.fill") }

    private static let fallbackNarrators: [Entry] = [
        ("Marisol Quinn", 8), ("Theo Harlan", 5), ("Priya Desai", 3), ("Gideon Ashford", 3),
        ("Lena Okafor", 2), ("Nova", 1)
    ].map { Entry(id: $0.0, name: $0.0, value: $0.1, symbol: "person.fill") }
}
