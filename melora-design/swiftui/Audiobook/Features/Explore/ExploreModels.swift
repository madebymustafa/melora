import SwiftUI

/// What the user is searching for.
enum ExploreScope: String, CaseIterable, Identifiable {
    case books = "Books"
    case authors = "Authors"
    case narrators = "Narrators"
    case series = "Series"

    var id: String { rawValue }
    var title: LocalizedStringKey { LocalizedStringKey(rawValue) }
}

/// Sort orders available for book results.
enum ExploreSort: String, CaseIterable, Identifiable {
    case popular = "Most Popular"
    case rating = "Top Rated"
    case newest = "Newest First"
    case oldest = "Oldest First"
    case shortest = "Shortest Duration"
    case longest = "Longest Duration"
    case titleAscending = "A → Z (Title)"
    case titleDescending = "Z → A (Title)"

    var id: String { rawValue }
    var title: LocalizedStringKey { LocalizedStringKey(rawValue) }
}

/// Content format filter.
enum ExploreFormat: String, CaseIterable, Identifiable {
    case both = "Both"
    case audiobook = "Audiobook"
    case ebook = "eBook"

    var id: String { rawValue }
    var title: LocalizedStringKey { LocalizedStringKey(rawValue) }
}

/// Filters applied to book results.
struct ExploreFilter: Equatable {
    static let lengthBounds: ClosedRange<Double> = 0...24

    var categoryId: String?
    var language: String?
    var format: ExploreFormat = .both
    var lengthHours: ClosedRange<Double> = ExploreFilter.lengthBounds
    var friendsReading = false
    var mostListened = false

    /// Number of active criteria.
    var activeCount: Int {
        [categoryId != nil, language != nil, format != .both,
         lengthHours != Self.lengthBounds, friendsReading, mostListened]
            .filter { $0 }.count
    }

    var isActive: Bool { activeCount > 0 }
}

/// Local search, filter and sort over repository data.
@MainActor
struct ExploreSearchEngine {
    let repo: MockRepository

    private func matches(_ text: String, _ query: String) -> Bool {
        query.isEmpty || text.localizedStandardContains(query)
    }

    func books(query: String, filter: ExploreFilter, sort: ExploreSort) -> [Book] {
        let q = query.trimmingCharacters(in: .whitespaces)
        let progress = repo.user?.progress ?? [:]
        var result = repo.books.filter { book in
            let haystack = [book.title, book.subtitle ?? "",
                            repo.author(book.authorId)?.name ?? "",
                            repo.narrator(book.narratorId)?.name ?? ""] + book.tags
            guard q.isEmpty || haystack.contains(where: { matches($0, q) }) else { return false }
            if let id = filter.categoryId, !book.categoryIds.contains(id) { return false }
            if let language = filter.language, book.language != language { return false }
            let hours = Double(book.durationSeconds) / 3600
            let upper = filter.lengthHours.upperBound >= Self.maxHours ? Double.infinity : filter.lengthHours.upperBound
            if hours < filter.lengthHours.lowerBound || hours > upper { return false }
            if filter.friendsReading, (progress[book.id] ?? 0) == 0 { return false }
            if filter.mostListened, book.ratingCount < Self.mostListenedThreshold { return false }
            return true
        }
        switch sort {
        case .popular: result.sort { $0.ratingCount > $1.ratingCount }
        case .rating: result.sort { $0.rating > $1.rating }
        case .newest: result.sort { $0.releaseYear > $1.releaseYear }
        case .oldest: result.sort { $0.releaseYear < $1.releaseYear }
        case .shortest: result.sort { $0.durationSeconds < $1.durationSeconds }
        case .longest: result.sort { $0.durationSeconds > $1.durationSeconds }
        case .titleAscending: result.sort { $0.title.localizedCaseInsensitiveCompare($1.title) == .orderedAscending }
        case .titleDescending: result.sort { $0.title.localizedCaseInsensitiveCompare($1.title) == .orderedDescending }
        }
        return result
    }

    private static let mostListenedThreshold = 1000
    private static let maxHours = ExploreFilter.lengthBounds.upperBound

    func authors(query: String) -> [Author] {
        repo.authors.filter { matches($0.name, query) }
    }

    func narrators(query: String) -> [Narrator] {
        repo.narrators.filter { matches($0.name, query) }
    }

    func series(query: String) -> [Series] {
        repo.series.filter { matches($0.title, query) }
    }
}
