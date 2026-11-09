import SwiftUI

extension View {
    /// For full-height screens with their own bottom composer (chats):
    /// hides the tab bar and the mini player while the screen is visible.
    func hidesTabBarAndMiniPlayer() -> some View {
        modifier(HidesTabBarAndMiniPlayer())
    }
}

private struct HidesTabBarAndMiniPlayer: ViewModifier {
    @Environment(PlayerStore.self) private var player
    @State private var isCounted = false

    func body(content: Content) -> some View {
        content
            .toolbar(.hidden, for: .tabBar)
            .onAppear {
                guard !isCounted else { return }
                isCounted = true
                player.miniPlayerSuppressionCount += 1
            }
            .onDisappear {
                guard isCounted else { return }
                isCounted = false
                player.miniPlayerSuppressionCount -= 1
            }
    }
}
