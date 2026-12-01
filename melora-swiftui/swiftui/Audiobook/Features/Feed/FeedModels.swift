import SwiftUI

// MARK: - Feed models
//
// Value types and in-file mock data for the social feed. Replace `FeedMock`
// with your own API client to connect a backend. Posts reference real book
// ids from `MockRepository`.

struct FeedUser: Identifiable, Hashable {
    let id: String
    let name: String
    let handle: String
    let bio: String
    let avatarSymbol: String
    /// Optional photo from the asset catalog; falls back to `avatarSymbol`.
    var avatarImage: String? = nil
    /// Larger portrait shown on the public profile; falls back to `avatarImage`.
    var profileImage: String? = nil
    var isVerified = false
    /// Whether the verified badge is drawn next to the name in the timeline.
    var showsBadgeOnPosts = false
    var location = ""
    var joined = ""
    var followers = 0
    var bookshelfCount = 49
    var following = 0
    /// Book id the user is currently listening to.
    var nowListeningBookId: String?
}

/// Media shown below the text of a post.
enum FeedAttachment: Hashable {
    case book(String)
    /// Achievement badge artwork from the asset catalog.
    case badge(title: String, image: String)
    /// Photo from the asset catalog.
    case photo(String)
    case image(Data)
}

struct FeedPost: Identifiable, Hashable {
    let id: UUID
    let author: FeedUser
    var text: String
    var dateText: String
    var attachment: FeedAttachment?
    var likes: Int
    var comments: Int
    var saves: Int
    var isLiked = false
    var isSaved = false

    init(
        id: UUID = UUID(), author: FeedUser, text: String, dateText: String,
        attachment: FeedAttachment? = nil, likes: Int = 0, comments: Int = 0,
        saves: Int = 0, isLiked: Bool = false, isSaved: Bool = false
    ) {
        self.id = id
        self.author = author
        self.text = text
        self.dateText = dateText
        self.attachment = attachment
        self.likes = likes
        self.comments = comments
        self.saves = saves
        self.isLiked = isLiked
        self.isSaved = isSaved
    }

    static func == (lhs: FeedPost, rhs: FeedPost) -> Bool { lhs.id == rhs.id }
    func hash(into hasher: inout Hasher) { hasher.combine(id) }
}

struct FeedComment: Identifiable, Hashable {
    let id: UUID
    let author: FeedUser
    let text: String
    var likes: Int
    var saves: Int
    var commentCount = 1
    var isLiked = false
    var isSaved = false
    var replies: [FeedComment] = []

    init(
        id: UUID = UUID(), author: FeedUser, text: String, likes: Int = 0,
        saves: Int = 0, replies: [FeedComment] = []
    ) {
        self.id = id
        self.author = author
        self.text = text
        self.likes = likes
        self.saves = saves
        self.replies = replies
    }
}

// MARK: - Mock data

enum FeedMock {
    static let me = FeedUser(
        id: "me", name: "Mia Carter", handle: "@miacarter", bio: "Night owl. Always one chapter more.",
        avatarSymbol: "person.fill", avatarImage: "avatar-person-06", location: "Canada", joined: "March 2025",
        followers: 86, following: 120, nowListeningBookId: "book-dune"
    )
    static let enzo = FeedUser(
        id: "enzo", name: "Enzo Santi", handle: "@enzosanti", bio: "Dostoevsky for depth, Gogol for grin.",
        avatarSymbol: "figure.mind.and.body", avatarImage: "avatar-person-06", profileImage: "avatar-person-09", isVerified: true, showsBadgeOnPosts: true, location: "Italy", joined: "July 2025",
        followers: 149, following: 311, nowListeningBookId: "book-oblomov"
    )
    static let daniel = FeedUser(
        id: "daniel", name: "Daniel Kim", handle: "@danielkim", bio: "Sci-fi, dystopias and strong coffee.",
        avatarSymbol: "headphones", avatarImage: "avatar-person-08", isVerified: true, location: "South Korea", joined: "January 2025",
        followers: 412, following: 98, nowListeningBookId: "book-1984"
    )
    static let ethan = FeedUser(
        id: "ethan", name: "Ethan Brown", handle: "@ethanbrown", bio: "Listening on every commute.",
        avatarSymbol: "moon.stars.fill", avatarImage: "avatar-person-07", location: "United Kingdom", joined: "May 2025",
        followers: 57, following: 143, nowListeningBookId: "book-sapiens"
    )
    static let mark = FeedUser(
        id: "mark", name: "Mark Davis", handle: "@markdavis", bio: "Slow reader, fast talker.",
        avatarSymbol: "bolt.fill", avatarImage: "avatar-person-01", isVerified: true, location: "United States", joined: "February 2025",
        followers: 230, following: 75, nowListeningBookId: "book-ikigai"
    )

    static let users = [enzo, daniel, ethan, mark]

    static func posts() -> [FeedPost] {
        [
            FeedPost(author: enzo, text: "Finished reading **War and Peace** by **Leo Tolstoy.**", dateText: "15:24",
                     attachment: nil, likes: 18, comments: 3, saves: 2, isLiked: true),
            FeedPost(author: daniel, text: "Halfway through 1984 and I\u{2019}m both hooked and uncomfortable\u{2026} in a good way. 😅",
                     dateText: "Yesterday", attachment: .photo("post-photo-barbed"), likes: 18, comments: 3, saves: 2),
            FeedPost(author: ethan, text: "", dateText: "Jul 27",
                     attachment: .badge(title: "Night Owl", image: "badge-night-owl"),
                     likes: 18, comments: 3, saves: 2, isLiked: true),
            FeedPost(author: mark, text: "Dune hits different at 1.2x speed. #NowListening", dateText: "Jul 25",
                     attachment: .book("book-dune"), likes: 42, comments: 7, saves: 9),
        ]
    }

    static func comments() -> [FeedComment] {
        [
            FeedComment(author: daniel, text: "Same here, I always end up listening way past midnight 😅", likes: 1, saves: 0, replies: [
                FeedComment(author: enzo, text: "Exactly! Midnight sessions hit different ✨", likes: 1),
                FeedComment(author: daniel, text: "That's when stories sound the best, no distractions.", likes: 1),
            ]),
            FeedComment(author: ethan, text: "Night owl gang ✌️ best time to keep listening.", likes: 1),
            FeedComment(author: mark, text: "Which book were you listening to when you got this badge?", likes: 1),
        ]
    }
}

// MARK: - Text styling

extension String {
    /// Text without the `**highlight**` markers.
    var feedPlain: String { replacing(/\*\*(.+?)\*\*/, with: { String($0.output.1) }) }

    /// Attributed text with `#hashtags` highlighted.
    var feedStyled: AttributedString {
        var source = self
        var highlights: [String] = []
        for match in matches(of: /\*\*(.+?)\*\*/) { highlights.append(String(match.output.1)) }
        source = source.replacing(/\*\*(.+?)\*\*/, with: { String($0.output.1) })
        var result = AttributedString(source)
        for word in highlights {
            if let range = result.range(of: word) { result[range].foregroundColor = Color.Theme.foreground }
        }
        for match in source.matches(of: /#\w+/) {
            if let range = Range(match.range, in: result) {
                result[range].foregroundColor = Color.Theme.info
            }
        }
        return result
    }
}
