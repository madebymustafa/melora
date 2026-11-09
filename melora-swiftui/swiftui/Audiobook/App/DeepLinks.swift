import Observation
import SwiftUI

/// Links opened from the widgets (`audiobook://player`, `audiobook://play`,
/// `audiobook://goals`). A link can arrive before the main tabs exist (during the
/// splash), so it is kept here until `MainTabView` handles it.
@Observable
final class DeepLinkStore {
    enum Link: Equatable { case player, play, goals }

    var pending: Link?

    func handle(_ url: URL) {
        guard url.scheme == "audiobook" else { return }
        switch url.host() {
        case "player": pending = .player
        case "play": pending = .play
        case "goals": pending = .goals
        default: break
        }
    }
}
