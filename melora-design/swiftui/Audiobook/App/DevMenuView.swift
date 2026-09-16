#if DEBUG
import SwiftUI

/// Debug-only screen gallery. Jump straight to any screen while developing
/// or customizing the kit, without walking through the whole app flow.
///
/// Launch argument `-screen <id>` opens a screen directly, e.g.
/// `-screen purchase-success`.
struct DevMenuView: View {
    struct Entry: Identifiable {
        let id: String
        let title: String
        let group: String
        let view: () -> AnyView
    }

    static let entries: [Entry] = [
        Entry(id: "app", title: "Full App Flow", group: "1 · App") {
            AnyView(AppFlowView())
        },
        Entry(id: "main", title: "Main Tabs", group: "1 · App") {
            AnyView(MainTabView())
        },
        Entry(id: "splash", title: "Splash", group: "2 · Onboarding") {
            AnyView(SplashView(duration: 3600))
        },
        Entry(id: "walkthrough", title: "Walkthrough", group: "2 · Onboarding") {
            AnyView(WalkthroughView())
        },
        Entry(id: "auth", title: "Sign In → Email → Forgot → Code → New Password", group: "2 · Onboarding") {
            AnyView(AuthFlowView(onFinish: {}))
        },
        Entry(id: "personalization", title: "Onboarding Steps 1–4", group: "2 · Onboarding") {
            AnyView(PersonalizationFlowView(onFinish: {}))
        },
        Entry(id: "get-premium", title: "Get Premium", group: "3 · Premium") {
            AnyView(GetPremiumView(onPurchase: {}, onClose: {}))
        },
        Entry(id: "purchase-success", title: "Purchase Successful (All Set!)", group: "3 · Premium") {
            AnyView(PurchaseSuccessView())
        },
        Entry(id: "home", title: "Home", group: "4 · Home") {
            AnyView(RoutedStack { HomeView() })
        },
        Entry(id: "detail", title: "Book Detail (Dune)", group: "4 · Home") {
            AnyView(DevBookDetail())
        },
        Entry(id: "player", title: "Player (Listening) + Chapters / Sleep / Speed", group: "5 · Player") {
            AnyView(DevPlayer())
        },
        Entry(id: "explore", title: "Explore → Search / Filter / Sort", group: "6 · Explore & Library") {
            AnyView(NavigationStack { ExploreView() })
        },
        Entry(id: "bookshelf", title: "Bookshelf (+Series, Downloads)", group: "6 · Explore & Library") {
            AnyView(NavigationStack { BookshelfView() })
        },
        Entry(id: "bookshelf-empty", title: "Bookshelf → Empty State", group: "6 · Explore & Library") {
            AnyView(NavigationStack { BookshelfView(forceEmpty: true) })
        },
        Entry(id: "reviews", title: "Rating & Reviews", group: "7 · Reviews") {
            AnyView(WithRepo { repo in repo.book("book-dune").map { RatingReviewsView(book: $0) } })
        },
        Entry(id: "write-review", title: "Write Review (Step 1–2)", group: "7 · Reviews") {
            AnyView(WithRepo { repo in repo.book("book-dune").map { WriteReviewFlowView(book: $0, onFinish: {}) } })
        },
        Entry(id: "choose-narrator", title: "Choose Narrator", group: "7 · Reviews") {
            AnyView(WithRepo { repo in repo.book("book-dune").map { ChooseNarratorView(book: $0) } })
        },
        Entry(id: "app-rating", title: "App Rating", group: "7 · Reviews") {
            AnyView(AppRatingView(onClose: {}))
        },
        Entry(id: "author", title: "Author Profile", group: "6 · Explore & Library") {
            AnyView(WithRepo { repo in repo.authors.first.map { AuthorProfileView(author: $0) } })
        },
        Entry(id: "narrator", title: "Narrator Profile", group: "6 · Explore & Library") {
            AnyView(WithRepo { repo in repo.narrators.first.map { NarratorProfileView(narrator: $0) } })
        },
        Entry(id: "series", title: "Series Detail", group: "6 · Explore & Library") {
            AnyView(WithRepo { repo in repo.series.first.map { SeriesDetailView(series: $0) } })
        },
        Entry(id: "feed", title: "Feed (+Post Detail, New Post, Add Book, Public Profile)", group: "9 · Social & AI") {
            AnyView(NavigationStack { FeedView() })
        },
        Entry(id: "wrapped", title: "Wrapped (Year in Listening, 6 slides)", group: "9 · Social & AI") {
            AnyView(WrappedView())
        },
        Entry(id: "listen-together", title: "Listen Together (+Choose Book, Invite, Listeners)", group: "9 · Social & AI") {
            AnyView(NavigationStack { ListenTogetherView() })
        },
        Entry(id: "messages", title: "Messages → Chat", group: "9 · Social & AI") {
            AnyView(NavigationStack { MessagesView() })
        },
        Entry(id: "characters", title: "Meet / Ask / Talk to a Character (AI)", group: "9 · Social & AI") {
            AnyView(WithRepo { repo in repo.book("book-dune").map { MeetCharactersView(book: $0) } })
        },
        Entry(id: "ask-author", title: "Ask the Author (AI)", group: "9 · Social & AI") {
            AnyView(WithRepo { repo in repo.book("book-dune").map { AskAuthorView(book: $0) } })
        },
        Entry(id: "feed-empty", title: "Feed → Empty", group: "9 · Social & AI") {
            AnyView(NavigationStack { FeedView(startEmpty: true) })
        },
        Entry(id: "my-reviews", title: "My Reviews", group: "8 · Account") {
            AnyView(NavigationStack { ProfileReviewsScreen() })
        },
        Entry(id: "account", title: "Account", group: "8 · Account") {
            AnyView(NavigationStack { AccountView() })
        },
        Entry(id: "profile", title: "Profile (+Bookshelf, Notes, Reviews)", group: "8 · Account") {
            AnyView(NavigationStack { ProfileView() })
        },
        Entry(id: "add-note", title: "Profile → Add Note", group: "8 · Account") {
            AnyView(NavigationStack { AddNoteView(onSave: { _ in }) })
        },
        Entry(id: "leaderboards", title: "Leaderboards", group: "8 · Account") {
            AnyView(NavigationStack { LeaderboardsView() })
        },
        Entry(id: "badge", title: "Badge Unlocked", group: "8 · Account") {
            AnyView(BadgeUnlockedView(onClose: {}))
        },
        Entry(id: "goals", title: "Listening Goals (Daily / Period + Set)", group: "8 · Account") {
            AnyView(NavigationStack { ListeningGoalsView() })
        },
        Entry(id: "kids", title: "Kids Mode (Empty → Create → Parental)", group: "8 · Account") {
            AnyView(NavigationStack { KidsModeView() })
        },
        Entry(id: "offline", title: "Offline", group: "8 · Account") {
            AnyView(NavigationStack { OfflineView() })
        },
        Entry(id: "gift", title: "Gift", group: "8 · Account") {
            AnyView(WithRepo { repo in GiftView(book: repo.book("book-dune")) })
        },
        Entry(id: "account-detail", title: "Account Detail", group: "8 · Account") {
            AnyView(NavigationStack { AccountDetailView() })
        },
        Entry(id: "preferences", title: "Preferences", group: "8 · Account") {
            AnyView(NavigationStack { PreferencesView() })
        },
        Entry(id: "notification-settings", title: "Notification Settings", group: "8 · Account") {
            AnyView(NavigationStack { NotificationSettingsView() })
        },
        Entry(id: "feedback", title: "Feedback", group: "8 · Account") {
            AnyView(NavigationStack { FeedbackView() })
        },
        Entry(id: "bookmarks", title: "Bookmarks (+Add)", group: "5 · Player") {
            AnyView(DevPlayerSheet { BookmarksSheet() })
        },
        Entry(id: "bookmarks-empty", title: "Bookmarks → Empty State", group: "5 · Player") {
            AnyView(DevPlayerSheet { BookmarksSheet(startEmpty: true) })
        },
        Entry(id: "finished", title: "Finished Listening", group: "5 · Player") {
            AnyView(WithRepo { repo in repo.book("book-oblomov").map { FinishedListeningView(book: $0, onClose: {}) } })
        },
        Entry(id: "share", title: "Share", group: "5 · Player") {
            AnyView(WithRepo { repo in repo.book("book-dune").map { ShareBookSheet(book: $0) } })
        },
        Entry(id: "detail-menu", title: "Detail → Menu", group: "4 · Home") {
            AnyView(WithRepo { repo in repo.book("book-dune").map { BookDetailMenuSheet(book: $0) } })
        },
        Entry(id: "categories", title: "Categories → Detail", group: "4 · Home") {
            AnyView(NavigationStack { CategoriesView() })
        },
        Entry(id: "notifications", title: "Notifications", group: "4 · Home") {
            AnyView(NavigationStack { NotificationsView() })
        },
    ]

    @State private var selected: Entry?
    @AppStorage("devMenu.colorScheme") private var scheme = 0  // 0 system, 1 dark, 2 light

    /// A screen passed with `-screen <id>` opens full screen, without the gallery behind it.
    private static let launchEntry: Entry? = {
        let args = ProcessInfo.processInfo.arguments
        guard let i = args.firstIndex(of: "-screen"), i + 1 < args.count else { return nil }
        return entries.first { $0.id == args[i + 1] }
    }()

    var body: some View {
        if let entry = Self.launchEntry {
            entry.view().preferredColorScheme(colorScheme)
        } else {
            gallery
        }
    }

    private var gallery: some View {
        NavigationStack {
            List {
                Section {
                    Picker("Appearance", selection: $scheme) {
                        Text("System").tag(0)
                        Text("Dark").tag(1)
                        Text("Light").tag(2)
                    }
                    .pickerStyle(.segmented)
                }
                ForEach(Dictionary(grouping: Self.entries, by: \.group).sorted(by: { $0.key < $1.key }), id: \.key) { group, items in
                    Section(group) {
                        ForEach(items) { entry in
                            Button(entry.title) { selected = entry }
                        }
                    }
                }
            }
            .navigationTitle("Screens")
        }
        // Presented as a large sheet: swipe down to return to the gallery.
        .sheet(item: $selected) { entry in
            entry.view()
                .presentationDetents([.large])
                .presentationDragIndicator(.visible)
                .preferredColorScheme(colorScheme)
        }
        .preferredColorScheme(colorScheme)
    }

    /// Wraps a screen that needs a repository item, picked once the environment is available.
    private struct WithRepo<Content: View>: View {
        @Environment(MockRepository.self) private var repo
        let content: (MockRepository) -> Content
        var body: some View { NavigationStack { content(repo) } }
    }

    /// Book detail for the second mock book.
    private struct DevBookDetail: View {
        @Environment(MockRepository.self) private var repo
        var body: some View {
            NavigationStack {
                if let book = repo.book("book-dune") ?? repo.books.first { BookDetailView(book: book) }
            }
        }
    }

    /// A player sheet with a book loaded (sheets read the current book from the player).
    private struct DevPlayerSheet<Content: View>: View {
        @Environment(MockRepository.self) private var repo
        @Environment(PlayerStore.self) private var player
        @ViewBuilder let content: () -> Content
        var body: some View {
            content()
                .onAppear {
                    if player.book == nil, let book = repo.book("book-oblomov") { player.prepare(book) }
                }
        }
    }

    /// Full-screen player with a book loaded and playing.
    private struct DevPlayer: View {
        @Environment(MockRepository.self) private var repo
        @Environment(PlayerStore.self) private var player
        var body: some View {
            // The player draws nothing until a book is loaded, so load it from a
            // view that is always on screen.
            ZStack {
                Color.Theme.background.ignoresSafeArea()
                PlayerView()
            }
            .onAppear {
                if player.book == nil, let book = repo.book("book-dune") { player.play(book) }
            }
        }
    }

    private var colorScheme: ColorScheme? {
        switch scheme {
        case 1: .dark
        case 2: .light
        default: nil
        }
    }
}
#endif
