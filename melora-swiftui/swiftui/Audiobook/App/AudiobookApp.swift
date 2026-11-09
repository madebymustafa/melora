import SwiftUI

@main
struct AudiobookApp: App {
    // Shared with the CarPlay scene, see `AppServices`.
    @State private var repository = AppServices.repository
    @State private var player = AppServices.player
    @State private var deepLinks = DeepLinkStore()
    /// Set in Account → Preferences.
    @AppStorage("appearance") private var appearance = ""

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(repository)
                .environment(player)
                .environment(deepLinks)
                .onOpenURL { deepLinks.handle($0) }
                .preferredColorScheme(AppearanceOption(rawValue: appearance)?.colorScheme)
        }
    }
}

struct RootView: View {
    var body: some View {
        #if DEBUG
        // Launch with `-gallery` (or `-screen <id>`) to open the debug screen gallery.
        let args = ProcessInfo.processInfo.arguments
        if args.contains("-gallery") || args.contains("-screen") {
            DevMenuView()
        } else {
            AppFlowView()
        }
        #else
        AppFlowView()
        #endif
    }
}
