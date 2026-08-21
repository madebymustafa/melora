package com.example.audiobook.app

import androidx.activity.compose.BackHandler
import androidx.compose.foundation.background
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.PaddingValues
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.items
import androidx.compose.material3.HorizontalDivider
import androidx.compose.material3.ListItem
import androidx.compose.material3.ListItemDefaults
import androidx.compose.material3.SegmentedButton
import androidx.compose.material3.SegmentedButtonDefaults
import androidx.compose.material3.SingleChoiceSegmentedButtonRow
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.key
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.saveable.rememberSaveable
import androidx.compose.runtime.setValue
import androidx.compose.ui.Modifier
import androidx.compose.ui.unit.dp
import com.example.audiobook.core.AppServices
import com.example.audiobook.designsystem.AppTheme
import com.example.audiobook.designsystem.Appearance
import com.example.audiobook.designsystem.Spacing
import com.example.audiobook.designsystem.components.AppScreen
import com.example.audiobook.feature.account.AccountDetailScreen
import com.example.audiobook.feature.account.AccountScreen
import com.example.audiobook.feature.account.FeedbackScreen
import com.example.audiobook.feature.account.NotificationSettingsScreen
import com.example.audiobook.feature.account.PreferencesScreen
import com.example.audiobook.feature.aichat.AskAuthorScreen
import com.example.audiobook.feature.aichat.MeetCharactersScreen
import com.example.audiobook.feature.auth.AuthFlowScreen
import com.example.audiobook.feature.bookdetail.BookDetailMenuDemo
import com.example.audiobook.feature.bookdetail.BookDetailScreen
import com.example.audiobook.feature.bookdetail.ShareBookDemo
import com.example.audiobook.feature.bookshelf.BookshelfScreen
import com.example.audiobook.feature.categories.CategoriesScreen
import com.example.audiobook.feature.explore.ExploreScreen
import com.example.audiobook.feature.feed.FeedScreen
import com.example.audiobook.feature.gift.GiftScreen
import com.example.audiobook.feature.goals.ListeningGoalsScreen
import com.example.audiobook.feature.home.HomeScreen
import com.example.audiobook.feature.kids.KidsModeScreen
import com.example.audiobook.feature.listentogether.ListenTogetherScreen
import com.example.audiobook.feature.messages.MessagesScreen
import com.example.audiobook.feature.narrators.ChooseNarratorScreen
import com.example.audiobook.feature.notifications.NotificationsScreen
import com.example.audiobook.feature.offline.OfflineScreen
import com.example.audiobook.feature.onboarding.SplashScreen
import com.example.audiobook.feature.onboarding.WalkthroughScreen
import com.example.audiobook.feature.people.AuthorProfileScreen
import com.example.audiobook.feature.people.NarratorProfileScreen
import com.example.audiobook.feature.personalization.PersonalizationFlowScreen
import com.example.audiobook.feature.player.PlayerScreen
import com.example.audiobook.feature.playerextras.BookmarksDemoScreen
import com.example.audiobook.feature.playerextras.FinishedListeningScreen
import com.example.audiobook.feature.premium.GetPremiumScreen
import com.example.audiobook.feature.premium.PurchaseSuccessScreen
import com.example.audiobook.feature.profile.AddNoteDemoScreen
import com.example.audiobook.feature.profile.BadgeUnlockedScreen
import com.example.audiobook.feature.profile.LeaderboardsScreen
import com.example.audiobook.feature.profile.ProfileReviewsScreen
import com.example.audiobook.feature.profile.ProfileScreen
import com.example.audiobook.feature.reviews.AppRatingScreen
import com.example.audiobook.feature.reviews.RatingReviewsScreen
import com.example.audiobook.feature.reviews.WriteReviewFlowScreen
import com.example.audiobook.feature.series.SeriesDetailScreen
import com.example.audiobook.feature.wrapped.WrappedScreen

/**
 * Debug-only screen gallery. Jump straight to any screen while developing or
 * customizing the kit, without walking through the whole app flow.
 *
 * ```
 * adb shell am start -n com.example.audiobook/.MainActivity --ez gallery true
 * adb shell am start -n com.example.audiobook/.MainActivity --es screen purchase-success
 * ```
 */
object Gallery {
    class Entry(val id: String, val title: String, val group: String, val screen: () -> Screen)

    private fun entry(id: String, title: String, group: String, content: @Composable () -> Unit) =
        Entry(id, title, group) { GalleryScreen(id, content) }

    private const val DUNE = "book-dune"
    private const val OBLOMOV = "book-oblomov"

    val entries: List<Entry> = listOf(
        Entry("app", "Full App Flow", "1 · App") { GalleryScreen("app") { AppFlow() } },
        Entry("main", "Main Tabs", "1 · App") { GalleryScreen("main") { MainTabs() } },
        entry("splash", "Splash", "2 · Onboarding") { SplashScreen(onFinish = {}) },
        entry("walkthrough", "Walkthrough", "2 · Onboarding") { WalkthroughScreen(onFinish = {}) },
        entry("auth", "Sign In → Email → Forgot → Code → New Password", "2 · Onboarding") { AuthFlowScreen(onFinish = {}) },
        entry("personalization", "Onboarding Steps 1–4", "2 · Onboarding") { PersonalizationFlowScreen(onFinish = {}) },
        entry("get-premium", "Get Premium", "3 · Premium") { GetPremiumScreen(onPurchase = {}, onClose = {}) },
        entry("purchase-success", "Purchase Successful (All Set!)", "3 · Premium") { PurchaseSuccessScreen(onContinue = {}) },
        entry("home", "Home", "4 · Home") { HomeScreen() },
        entry("detail", "Book Detail (Dune)", "4 · Home") { BookDetailScreen(DUNE) },
        entry("detail-menu", "Detail → Menu", "4 · Home") { BookDetailMenuDemo(DUNE) },
        entry("categories", "Categories → Detail", "4 · Home") { CategoriesScreen() },
        entry("notifications", "Notifications", "4 · Home") { NotificationsScreen() },
        entry("player", "Player (Listening) + Chapters / Sleep / Speed", "5 · Player") {
            LaunchedEffect(Unit) { AppServices.repository.book(OBLOMOV)?.let { AppServices.player.play(it) } }
            PlayerScreen(onClose = {})
        },
        entry("bookmarks", "Bookmarks (+Add)", "5 · Player") { WithBook { BookmarksDemoScreen(startEmpty = false) } },
        entry("bookmarks-empty", "Bookmarks → Empty State", "5 · Player") { WithBook { BookmarksDemoScreen(startEmpty = true) } },
        entry("finished", "Finished Listening", "5 · Player") { FinishedListeningScreen(OBLOMOV, onClose = {}) },
        entry("share", "Share", "5 · Player") { ShareBookDemo(DUNE) },
        entry("explore", "Explore → Search / Filter / Sort", "6 · Explore & Library") { ExploreScreen() },
        entry("bookshelf", "Bookshelf (+Series, Downloads)", "6 · Explore & Library") { BookshelfScreen() },
        entry("bookshelf-empty", "Bookshelf → Empty State", "6 · Explore & Library") { BookshelfScreen(forceEmpty = true) },
        entry("author", "Author Profile", "6 · Explore & Library") { AuthorProfileScreen(AppServices.repository.authors.first().id) },
        entry("narrator", "Narrator Profile", "6 · Explore & Library") { NarratorProfileScreen(AppServices.repository.narrators.first().id) },
        entry("series", "Series Detail", "6 · Explore & Library") { SeriesDetailScreen(AppServices.repository.series.first().id) },
        entry("reviews", "Rating & Reviews", "7 · Reviews") { RatingReviewsScreen(DUNE) },
        entry("write-review", "Write Review (Step 1–2)", "7 · Reviews") { WriteReviewFlowScreen(DUNE, onFinish = {}) },
        entry("choose-narrator", "Choose Narrator", "7 · Reviews") { ChooseNarratorScreen(DUNE) },
        entry("app-rating", "App Rating", "7 · Reviews") { AppRatingScreen(onClose = {}) },
        entry("account", "Account", "8 · Account") { AccountScreen() },
        entry("profile", "Profile (+Bookshelf, Notes, Reviews)", "8 · Account") { ProfileScreen() },
        entry("add-note", "Profile → Add Note", "8 · Account") { AddNoteDemoScreen() },
        entry("my-reviews", "My Reviews", "8 · Account") { ProfileReviewsScreen() },
        entry("leaderboards", "Leaderboards", "8 · Account") { LeaderboardsScreen() },
        entry("badge", "Badge Unlocked", "8 · Account") { BadgeUnlockedScreen(onClose = {}) },
        entry("goals", "Listening Goals (Daily / Period + Set)", "8 · Account") { ListeningGoalsScreen() },
        entry("kids", "Kids Mode (Empty → Create → Parental)", "8 · Account") { KidsModeScreen() },
        entry("offline", "Offline", "8 · Account") { OfflineScreen() },
        entry("gift", "Gift", "8 · Account") { GiftScreen(DUNE) },
        entry("account-detail", "Account Detail", "8 · Account") { AccountDetailScreen() },
        entry("preferences", "Preferences", "8 · Account") { PreferencesScreen() },
        entry("notification-settings", "Notification Settings", "8 · Account") { NotificationSettingsScreen() },
        entry("feedback", "Feedback", "8 · Account") { FeedbackScreen() },
        entry("feed", "Feed (+Post Detail, New Post, Add Book, Public Profile)", "9 · Social & AI") { FeedScreen() },
        entry("feed-empty", "Feed → Empty", "9 · Social & AI") { FeedScreen(startEmpty = true) },
        entry("wrapped", "Wrapped (Year in Listening, 6 slides)", "9 · Social & AI") { WrappedScreen(onClose = {}) },
        entry("listen-together", "Listen Together (+Choose Book, Invite, Listeners)", "9 · Social & AI") { ListenTogetherScreen() },
        entry("messages", "Messages → Chat", "9 · Social & AI") { MessagesScreen() },
        entry("characters", "Meet / Ask / Talk to a Character (AI)", "9 · Social & AI") { MeetCharactersScreen(DUNE) },
        entry("ask-author", "Ask the Author (AI)", "9 · Social & AI") { AskAuthorScreen(DUNE) },
    )
}

/** A gallery screen (a named data class so the navigation keys are stable). */
private data class GalleryScreen(val id: String, val content: @Composable () -> Unit) : Screen {
    @Composable override fun Content() = content()
    override fun equals(other: Any?) = other is GalleryScreen && other.id == id
    override fun hashCode() = id.hashCode()
}

/** Loads a book into the player for screens that read the current book. */
@Composable
private fun WithBook(content: @Composable () -> Unit) {
    LaunchedEffect(Unit) {
        val player = AppServices.player
        if (player.book == null) AppServices.repository.book("book-oblomov")?.let { player.prepare(it) }
    }
    content()
}

@Composable
fun DebugGallery(initialScreen: String?, request: Int = 0) {
    var open by rememberSaveable { mutableStateOf(initialScreen) }
    // A new launch request (adb `--es screen <id>` while the app runs) opens that screen.
    LaunchedEffect(request) { open = initialScreen }
    val entry = Gallery.entries.firstOrNull { it.id == open }
    if (entry != null) {
        BackHandler { open = null }
        if (entry.id == "app" || entry.id == "main") {
            key(entry.id, request) { entry.screen().Content() }
        } else key(entry.id, request) {
            AppChrome {
                Box(Modifier.fillMaxSize().background(AppTheme.colors.background)) {
                    ScreenStack(rememberNavigator(entry.screen(), onExit = { open = null }))
                }
            }
        }
        return
    }

    AppChrome {
        ScreenStack(rememberNavigator(GalleryListScreen { open = it }))
    }
}

private data class GalleryListScreen(val onOpen: (String) -> Unit) : Screen {
    @Composable
    override fun Content() {
        val settings = AppServices.settings
        AppScreen(title = "Screens", showBack = false) { padding ->
            LazyColumn(Modifier.fillMaxSize(), contentPadding = PaddingValues(top = padding.calculateTopPadding(), bottom = padding.calculateBottomPadding() + 24.dp)) {
                item {
                    SingleChoiceSegmentedButtonRow(Modifier.fillMaxWidth().padding(horizontal = Spacing.md, vertical = Spacing.xs)) {
                        Appearance.entries.forEachIndexed { index, option ->
                            SegmentedButton(
                                selected = settings.appearance == option,
                                onClick = { settings.updateAppearance(option) },
                                shape = SegmentedButtonDefaults.itemShape(index, Appearance.entries.size),
                            ) { Text(option.name) }
                        }
                    }
                }
                Gallery.entries.groupBy { it.group }.toSortedMap().forEach { (group, items) ->
                    item {
                        Text(
                            group,
                            style = AppTheme.type.smMedium,
                            color = AppTheme.colors.foregroundMuted,
                            modifier = Modifier.padding(start = Spacing.md, top = Spacing.lg, bottom = Spacing.xs),
                        )
                    }
                    items(items, key = { it.id }) { e ->
                        ListItem(
                            headlineContent = { Text(e.title, style = AppTheme.type.base) },
                            supportingContent = { Text(e.id, style = AppTheme.type.xs) },
                            colors = ListItemDefaults.colors(containerColor = AppTheme.colors.background),
                            modifier = Modifier.clickableRow { onOpen(e.id) },
                        )
                        HorizontalDivider(color = AppTheme.colors.border, thickness = 0.5.dp)
                    }
                }
            }
        }
    }
}

private fun Modifier.clickableRow(onClick: () -> Unit) = clickable(onClick = onClick)
