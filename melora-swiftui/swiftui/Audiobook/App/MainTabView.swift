import SwiftUI

/// Main navigation using the system tab bar (Liquid Glass on iOS 27).
/// The mini player sits above the tab bar as a bottom accessory.
struct MainTabView: View {
    enum TabID: Hashable { case home, feed, bookshelf, account, explore }

    @State private var selection: TabID = .home
    @State private var goalsRequest = 0

    var body: some View {
        TabView(selection: $selection) {
            Tab("Home", image: "icon-home", value: .home) {
                RoutedStack { HomeView() }
            }
            Tab("Feed", image: "icon-feed", value: .feed) {
                RoutedStack { FeedView() }
            }
            Tab("Bookshelf", image: "icon-bookshelf", value: .bookshelf) {
                RoutedStack { BookshelfView() }
            }
            Tab("Account", image: "icon-account", value: .account) {
                AccountTab(goalsRequest: goalsRequest)
            }
            Tab("Explore", image: "icon-explore", value: .explore, role: .search) {
                RoutedStack { ExploreView() }
            }
        }
        .tabBarMinimizeBehavior(.onScrollDown)
        .tabViewBottomAccessory(isEnabled: player.book != nil && !player.isMiniPlayerSuppressed) {
            MiniPlayer()
                .contentShape(Rectangle())
                .onTapGesture { player.isExpanded = true }
        }
        .fullScreenCover(isPresented: Bindable(player).isExpanded) {
            PlayerView()
        }
        .tint(Color.Theme.foreground)
        .onAppear {
            restoreLastBook()
            handle(deepLinks.pending)
        }
        .onChange(of: deepLinks.pending) { _, link in handle(link) }
    }

    @Environment(PlayerStore.self) private var player
    @Environment(MockRepository.self) private var repo
    @Environment(DeepLinkStore.self) private var deepLinks

    /// Opens what a widget asked for.
    private func handle(_ link: DeepLinkStore.Link?) {
        guard let link else { return }
        deepLinks.pending = nil
        switch link {
        case .player:
            restoreLastBook()
            player.isExpanded = player.book != nil
        case .play:
            restoreLastBook()
            player.resume()
            player.isExpanded = player.book != nil
        case .goals:
            selection = .account
            goalsRequest += 1
        }
    }

    /// Shows the most recently listened book in the mini player (mock).
    private func restoreLastBook() {
        guard player.book == nil,
              let id = repo.user?.progress.keys.sorted().first,
              let book = repo.book(id) else { return }
        player.prepare(book)
    }
}

/// Account tab: hosts AccountView and routes its rows to the related screens.
struct AccountTab: View {
    enum Route: Hashable { case profile, goals, kidsMode, leaderboards, offline, gift, reviews, messages }

    /// Incremented to open Listening Goals (from the widget).
    var goalsRequest = 0

    @State private var router = Router()
    @State private var showPremium = false
    @State private var showGift = false
    @State private var handledGoalsRequest = 0

    var body: some View {
        NavigationStack(path: $router.path) {
            AccountView(
                onOpenProfile: { router.push(Route.profile) },
                onOpenGoals: { router.push(Route.goals) },
                onOpenKidsMode: { router.push(Route.kidsMode) },
                onOpenLeaderboards: { router.push(Route.leaderboards) },
                onOpenOffline: { router.push(Route.offline) },
                onOpenGift: { showGift = true },
                onOpenPremium: { showPremium = true },
                onOpenReviews: { router.push(Route.reviews) },
                onOpenMessages: { router.push(Route.messages) }
            )
            .navigationDestination(for: Route.self) { route in
                Group {
                switch route {
                case .profile: ProfileView()
                case .goals: ListeningGoalsView()
                case .kidsMode: KidsModeView()
                case .leaderboards: LeaderboardsView()
                case .offline: OfflineView()
                case .gift: GiftView(book: nil)
                case .reviews: ProfileReviewsScreen()
                case .messages: MessagesView()
                }
                }
                .toolbarRole(.editor)
            }
            .appDestinations()
        }
        .environment(\.router, router)
        .onAppear(perform: openGoalsIfRequested)
        .onChange(of: goalsRequest) { openGoalsIfRequested() }
        .sheet(isPresented: $showGift) {
            GiftView(book: nil)
                .presentationDragIndicator(.visible)
        }
        .fullScreenCover(isPresented: $showPremium) {
            GetPremiumView(onPurchase: { showPremium = false }, onClose: { showPremium = false })
        }
    }
}

extension AccountTab {
    private func openGoalsIfRequested() {
        guard goalsRequest != handledGoalsRequest else { return }
        handledGoalsRequest = goalsRequest
        router.popToRoot()
        router.push(Route.goals)
    }
}

/// Temporary content for tabs that are not built yet.
struct PlaceholderScreen: View {
    let title: String

    var body: some View {
        ScrollView {
            Text("Coming soon")
                .appFont(.base)
                .foregroundStyle(Color.Theme.foreground(0.5))
                .frame(maxWidth: .infinity)
                .padding(.top, 200)
        }
        .background(Color.Theme.background)
        .navigationTitle(title)
    }
}

#Preview {
    MainTabView()
        .environment(DeepLinkStore())
}
