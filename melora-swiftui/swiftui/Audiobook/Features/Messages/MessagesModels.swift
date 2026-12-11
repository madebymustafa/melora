import SwiftUI

/// A mock person you can chat with.
struct DirectContact: Identifiable, Hashable {
    let id: String
    let name: String
    let symbol: String
    let image: String?
    let tint: Color
    var isVerified = false
    var isOnline = false
    /// Canned replies used by the mock auto-responder.
    var replies: [String] = []
}

struct DirectMessage: Identifiable, Hashable {
    enum Kind: Hashable {
        case text(String)
        case book(coverImage: String)
    }

    let id = UUID()
    let kind: Kind
    let isMine: Bool
    let date: Date

    var preview: String {
        switch kind {
        case .text(let text): text
        case .book: "Shared a book"
        }
    }
}

struct DirectConversation: Identifiable, Hashable {
    let id: String
    let contact: DirectContact
    var messages: [DirectMessage]
    var isUnread = false
    var isMuted = false

    var lastMessage: DirectMessage? { messages.last }

    static var samples: [DirectConversation] {
        let now = Date.now
        let yesterday = now.addingTimeInterval(-86_400)

        let emily = DirectContact(
            id: "emily", name: "Emily Carter", symbol: "person.crop.circle.fill", image: "avatar-person-10",
            tint: Color.Theme.successBright, isVerified: true, isOnline: true,
            replies: ["Ha, I knew you'd say that!", "Send me your next pick.", "Let's listen together tonight.", "That chapter was wild."]
        )
        let sophia = DirectContact(id: "sophia", name: "Sophia Bennett", symbol: "leaf.fill", image: "avatar-person-12", tint: Color.Theme.info,
                                 replies: ["Try a short story collection.", "I'll dig up a few titles."])
        let olivia = DirectContact(id: "olivia", name: "Olivia Turner", symbol: "headphones", image: "avatar-olivia", tint: Color.Theme.warning,
                                 replies: ["Chapter nine is the best so far.", "Join me, I'm halfway through."])
        let hannah = DirectContact(id: "hannah", name: "Hannah Collins", symbol: "sun.max.fill", image: "avatar-person-11", tint: Color.Theme.destructive,
                                 isVerified: true, replies: ["Morning!", "Coffee and an audiobook, perfect."])

        return [
            DirectConversation(id: "emily", contact: emily, messages: [
                DirectMessage(kind: .text("Hey!"), isMine: false, date: yesterday),
                DirectMessage(kind: .text("👋"), isMine: false, date: yesterday),
                DirectMessage(kind: .text("What are you listening to these days?"), isMine: false, date: yesterday),
                DirectMessage(kind: .text("Hey!"), isMine: true, date: yesterday),
                DirectMessage(kind: .text("Sapiens right now, super intense."), isMine: true, date: yesterday),
                DirectMessage(kind: .book(coverImage: "cover-sapiens"), isMine: true, date: yesterday),
                DirectMessage(kind: .text("Haha perfect match for your vibe 😄"), isMine: false, date: now.addingTimeInterval(-600)),
                DirectMessage(kind: .text("Finished Dune, world-building's insane!"), isMine: false, date: now.addingTimeInterval(-120))
            ], isUnread: true),
            DirectConversation(id: "sophia", contact: sophia, messages: [
                DirectMessage(kind: .text("Any recommendations for short audiobooks?"), isMine: false, date: yesterday)
            ]),
            DirectConversation(id: "olivia", contact: olivia, messages: [
                DirectMessage(kind: .text("Listening to Oblomov right now, and you?"), isMine: false, date: now.addingTimeInterval(-28_800))
            ]),
            DirectConversation(id: "hannah", contact: hannah, messages: [
                DirectMessage(kind: .text("Good morning 🥰"), isMine: false, date: now.addingTimeInterval(-259_200))
            ])
        ]
    }
}

/// Circular avatar with an optional online dot.
struct DirectAvatar: View {
    let contact: DirectContact
    var size: CGFloat = 56

    var body: some View {
        Avatar(image: contact.image, symbol: contact.symbol, size: size)
            .overlay(alignment: .bottomTrailing) {
                if contact.isOnline {
                    Circle()
                        .fill(Color(hex: 0x059669))
                        .frame(width: size * 0.24, height: size * 0.24)
                        .overlay(Circle().strokeBorder(Color.Theme.background, lineWidth: 2))
                }
            }
    }
}

/// Compact relative time: "2m", "8h", "3d".
func directShortAgo(_ date: Date) -> String {
    let seconds = max(0, Date.now.timeIntervalSince(date))
    switch seconds {
    case ..<60: return "now"
    case ..<3600: return "\(Int(seconds / 60))m"
    case ..<86_400: return "\(Int(seconds / 3600))h"
    default: return "\(Int(seconds / 86_400))d"
    }
}
