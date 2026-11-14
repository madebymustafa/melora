import SwiftUI

/// Draws the kit's own icon (from the Figma icon set in `Assets/Icons`) for a
/// given SF Symbol name, falling back to the SF Symbol when the kit has no
/// matching icon. Mapping lives in `KitIcon.assetName(for:)` and
/// `shared/icons.json`.
///
/// ```swift
/// KitIcon("square.and.arrow.up", size: 20)
/// ```
struct KitIcon: View {
    let symbol: String
    var size: CGFloat = 20

    init(_ symbol: String, size: CGFloat = 20) {
        self.symbol = symbol
        self.size = size
    }

    var body: some View {
        if let asset = Self.assetName(for: symbol) {
            Image(asset)
                .renderingMode(.template)
                .resizable()
                .scaledToFit()
                .frame(width: size, height: size)
        } else {
            Image(systemName: symbol)
                .font(.system(size: size * 0.9, weight: .medium))
                .frame(width: size, height: size)
        }
    }

    /// Asset name of the kit icon that replaces an SF Symbol, if any.
    static func assetName(for symbol: String) -> String? { map[symbol] }

    // Filled variants (house.fill, star.fill, heart.fill, bookmark.fill) intentionally use
    // SF Symbols: the kit's icon set only contains outline glyphs.
    private static let map: [String: String] = [
        "house": "icon-home",
        "square.stack": "icon-feed", "books.vertical": "icon-bookshelf",
        "person.crop.circle": "icon-account", "magnifyingglass": "icon-search",
        "clock": "icon-clock", "globe": "icon-globe", "calendar": "icon-calendar", "mic": "icon-microphone",
        "chevron.left": "icon-back", "chevron.right": "icon-chevron-right", "chevron.down": "icon-chevron-down",
        "square.and.arrow.up": "icon-share", "ellipsis": "icon-more",
        "play.fill": "icon-play", "pause.fill": "icon-pause",
        "gobackward.15": "icon-skip-back-15", "goforward.15": "icon-skip-forward-15",
        "arrow.down.circle": "icon-download", "bookmark": "icon-bookmark",
        "list.bullet": "icon-list", "moon": "icon-moon", "gift": "icon-gift",
        "heart": "icon-heart",
        "bell": "icon-bell", "envelope": "icon-mail", "gearshape": "icon-settings", "xmark": "icon-close",
        "plus": "icon-plus", "slider.horizontal.3": "icon-filter", "arrow.up.arrow.down": "icon-sort",
        "headphones": "icon-headphones", "book": "icon-book", "bubble.left": "icon-chat",
        "sparkles": "icon-sparkles", "checkmark": "icon-check",
    ]
}
