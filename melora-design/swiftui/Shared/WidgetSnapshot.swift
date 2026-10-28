import Foundation

/// The data the widgets show, shared between the app and the widget extension
/// through an App Group (`group.<bundle id>`, see `Config/*.entitlements`).
///
/// The app writes a new snapshot whenever playback changes (`PlayerStore`) and
/// asks WidgetKit to reload. Without a shared App Group (for example when signing
/// with a free developer account) the widgets show `WidgetSnapshot.placeholder`.
nonisolated struct WidgetSnapshot: Codable, Sendable, Equatable {
    struct NowPlaying: Codable, Sendable, Equatable {
        var bookId: String
        var title: String
        var author: String
        /// Asset name of the cover. The widget extension bundles its own copies of
        /// the covers (`AudiobookWidgets/Assets.xcassets/Covers`).
        var coverImage: String
        var chapterTitle: String
        /// 0…1 progress through the whole book.
        var progress: Double
        var secondsLeft: Int
        var isPlaying: Bool
    }

    struct Goal: Codable, Sendable, Equatable {
        /// 0…1 progress for each day of the current week window (4 past days, today, 2 upcoming).
        var days: [Double]
        /// Index of today in `days`.
        var todayIndex: Int
        var minutesToday: Int
        var dailyGoalMinutes: Int
        var streakDays: Int
    }

    var nowPlaying: NowPlaying?
    var goal: Goal

    static let placeholder = WidgetSnapshot(
        nowPlaying: NowPlaying(
            bookId: "book-oblomov",
            title: "Oblomov",
            author: "Ivan Goncharov",
            coverImage: "cover-oblomov",
            chapterTitle: "Chapter 1: Ilya Ilyich Wakes Late",
            progress: 0.42,
            secondsLeft: 2 * 3600 + 27 * 60,
            isPlaying: false
        ),
        goal: Goal(days: [0.87, 1, 1, 0.25, 0.97, 0, 0], todayIndex: 4,
                   minutesToday: 29, dailyGoalMinutes: 30, streakDays: 12)
    )
}

// MARK: - Storage

nonisolated enum WidgetStore {
    /// Widget kinds, used to reload timelines from the app.
    static let continueListeningKind = "ContinueListening"
    static let listeningGoalKind = "ListeningGoal"

    private static let key = "widgetSnapshot"

    /// Shared defaults for the App Group named in Info.plist (`AppGroupIdentifier`).
    private static var defaults: UserDefaults? {
        guard let group = Bundle.main.object(forInfoDictionaryKey: "AppGroupIdentifier") as? String,
              !group.isEmpty else { return nil }
        return UserDefaults(suiteName: group)
    }

    static func load() -> WidgetSnapshot {
        guard let data = defaults?.data(forKey: key),
              let snapshot = try? JSONDecoder().decode(WidgetSnapshot.self, from: data)
        else { return .placeholder }
        return snapshot
    }

    static func save(_ snapshot: WidgetSnapshot) {
        guard let data = try? JSONEncoder().encode(snapshot) else { return }
        defaults?.set(data, forKey: key)
    }
}

// MARK: - Deep links

/// URLs the widgets open (`audiobook://…`, registered in `Config/Info.plist`).
nonisolated enum WidgetLink {
    static let player = URL(string: "audiobook://player")!
    static let play = URL(string: "audiobook://play")!
    static let goals = URL(string: "audiobook://goals")!
}
