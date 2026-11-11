import Foundation
import SwiftUI

// MARK: - Domain models
//
// Plain value types decoded from the bundled mock JSON files in
// `Resources/MockData`. Replace `MockRepository` with your own API client
// to connect a real backend; the views only depend on these models.

struct Book: Identifiable, Hashable, Codable, Sendable {
    let id: String
    let title: String
    let subtitle: String?
    let authorId: String
    let narratorId: String
    let seriesId: String?
    let categoryIds: [String]
    let synopsis: String
    let durationSeconds: Int
    let releaseYear: Int
    let language: String
    let rating: Double
    let ratingCount: Int
    let tags: [String]
    /// Asset catalog image name of the cover (e.g. "cover-dune").
    /// To load covers from a server instead, add a URL field and use `AsyncImage`.
    let coverImage: String
    /// Dominant cover color ("#RRGGBB"), used for tinted backgrounds such as the player.
    let coverColor: String
    let chapters: [Chapter]
    let isPremium: Bool
}

struct Chapter: Identifiable, Hashable, Codable, Sendable {
    let id: String
    let title: String
    let durationSeconds: Int
}

struct Author: Identifiable, Hashable, Codable, Sendable {
    let id: String
    let name: String
    let bio: String
    let born: String
    let avatarSymbol: String
    /// Optional photo from the asset catalog; falls back to `avatarSymbol`.
    var avatarImage: String? = nil
    let followers: Int
}

struct Narrator: Identifiable, Hashable, Codable, Sendable {
    let id: String
    let name: String
    let bio: String
    let avatarSymbol: String
    /// Optional photo from the asset catalog; falls back to `avatarSymbol`.
    var avatarImage: String? = nil
    let followers: Int
}

struct Series: Identifiable, Hashable, Codable, Sendable {
    let id: String
    let title: String
    let bookIds: [String]
}

struct Category: Identifiable, Hashable, Codable, Sendable {
    let id: String
    let name: String
    let symbol: String
    let color: String

    /// The category color interpreted in Display P3 for vivid accents.
    var accent: Color { Color(p3HexString: color) }
}

struct Review: Identifiable, Hashable, Codable, Sendable {
    let id: String
    let bookId: String
    let userName: String
    let rating: Int
    let text: String
    let tags: [String]
    let likes: Int
    let comments: Int
    let date: String
}

/// A named horizontal shelf on the Home screen ("Trending Now", "Just for You", ...).
struct Shelf: Identifiable, Hashable, Codable, Sendable {
    let id: String
    let title: String
    let style: String   // "cover", "ranked", "featured", "wide"
    let bookIds: [String]
}

struct UserProfile: Codable, Sendable {
    let name: String
    let handle: String
    let avatarSymbol: String
    /// Optional photo from the asset catalog; falls back to `avatarSymbol`.
    var avatarImage: String? = nil
    let isPremium: Bool
    let listeningStreakDays: Int
    let minutesListenedThisWeek: Int
    let dailyGoalMinutes: Int
    /// Book id → seconds listened.
    let progress: [String: Int]
}
