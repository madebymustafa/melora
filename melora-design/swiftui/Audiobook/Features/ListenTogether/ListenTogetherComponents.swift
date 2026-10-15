import SwiftUI

/// A mock friend who can join a listening session.
struct ListenFriend: Identifiable, Hashable {
    let id: String
    let name: String
    let symbol: String
    let image: String?
    let tint: Color

    static let samples: [ListenFriend] = [
        ListenFriend(id: "maya", name: "Maya Brooks", symbol: "person.fill", image: "avatar-person-01", tint: Color.Theme.info),
        ListenFriend(id: "theo", name: "Theo Walker", symbol: "figure.wave", image: "avatar-person-02", tint: Color.Theme.successBright),
        ListenFriend(id: "nora", name: "Nora Hayes", symbol: "bird.fill", image: "avatar-person-03", tint: Color.Theme.warning),
        ListenFriend(id: "leo", name: "Leo Grant", symbol: "leaf.fill", image: "avatar-person-04", tint: Color.Theme.destructive),
        ListenFriend(id: "iris", name: "Iris Monroe", symbol: "moon.stars.fill", image: "avatar-person-05", tint: Color.Theme.foregroundMuted)
    ]
}

/// Session settings controlled from the listeners sheet.
struct SessionOptions: Equatable {
    var allowReactions = true
    var allowMessages = true
}

/// Round avatar for a listening-session friend.
struct ListenerAvatar: View {
    let friend: ListenFriend
    var size: CGFloat = 48

    var body: some View {
        Avatar(image: friend.image, symbol: friend.symbol, size: size)
    }
}

/// Avatars that orbit an elliptical path and bob gently.
struct OrbitingListeners: View {
    let friends: [ListenFriend]
    var radiusX: CGFloat
    var radiusY: CGFloat
    var avatarSize: CGFloat = 44

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        TimelineView(.animation(paused: reduceMotion)) { context in
            let t = reduceMotion ? 0 : context.date.timeIntervalSinceReferenceDate
            ZStack {
                ForEach(Array(friends.enumerated()), id: \.element.id) { index, friend in
                    let share = Double(index) / Double(max(friends.count, 1))
                    let angle = t / 24 * 2 * .pi + share * 2 * .pi - .pi / 2
                    let bob = sin(t * 1.3 + Double(index) * 1.7) * 5
                    ListenerAvatar(friend: friend, size: avatarSize)
                        .offset(x: CGFloat(cos(angle)) * radiusX, y: CGFloat(sin(angle)) * radiusY + CGFloat(bob))
                }
            }
        }
        .accessibilityHidden(true)
    }
}

/// Green dot with an expanding ring, used for "listening now".
struct LiveDot: View {
    @State private var pulse = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        ZStack {
            Circle()
                .fill(Color.Theme.successBright.opacity(0.5))
                .frame(width: 8, height: 8)
                .scaleEffect(pulse ? 2.6 : 1)
                .opacity(pulse ? 0 : 1)
            Circle()
                .fill(Color.Theme.successBright)
                .frame(width: 8, height: 8)
        }
        .frame(width: 20, height: 20)
        .onAppear {
            guard !reduceMotion else { return }
            withAnimation(.easeOut(duration: 1.4).repeatForever(autoreverses: false)) { pulse = true }
        }
    }
}

/// An emoji that floats up and fades out.
struct FloatingReaction: Identifiable {
    let id = UUID()
    let emoji: String
    let drift: CGFloat
}

struct ReactionBubble: View {
    let reaction: FloatingReaction
    @State private var risen = false

    var body: some View {
        Text(reaction.emoji)
            .font(.system(size: 36))
            .scaleEffect(risen ? 1.4 : 0.6)
            .offset(x: risen ? reaction.drift : 0, y: risen ? -240 : 40)
            .opacity(risen ? 0 : 1)
            .onAppear { withAnimation(.easeOut(duration: 2)) { risen = true } }
    }
}
