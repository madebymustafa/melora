package com.example.audiobook.app

import androidx.compose.animation.AnimatedVisibility
import androidx.compose.animation.core.MutableTransitionState
import androidx.compose.animation.core.tween
import androidx.compose.animation.fadeIn
import androidx.compose.animation.fadeOut
import androidx.compose.animation.slideInVertically
import androidx.compose.animation.slideOutVertically
import androidx.compose.foundation.background
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.WindowInsets
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.navigationBars
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.windowInsetsBottomHeight
import androidx.compose.foundation.layout.windowInsetsTopHeight
import androidx.compose.foundation.layout.statusBars
import androidx.compose.ui.graphics.Brush
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material3.NavigationBar
import androidx.compose.material3.NavigationBarItem
import androidx.compose.material3.NavigationBarItemDefaults
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.CompositionLocalProvider
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.key
import androidx.compose.runtime.mutableIntStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.saveable.rememberSaveable
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.unit.dp
import com.example.audiobook.core.AppServices
import com.example.audiobook.designsystem.AppTheme
import com.example.audiobook.designsystem.GlassBackdrop
import com.example.audiobook.designsystem.KitIcon
import com.example.audiobook.designsystem.Spacing
import com.example.audiobook.designsystem.components.LocalBottomInset
import com.example.audiobook.designsystem.glass
import com.example.audiobook.designsystem.glassSource
import com.example.audiobook.feature.account.AccountScreen
import com.example.audiobook.feature.bookshelf.BookshelfScreen
import com.example.audiobook.feature.explore.ExploreScreen
import com.example.audiobook.feature.feed.FeedScreen
import com.example.audiobook.feature.home.HomeScreen
import com.example.audiobook.feature.player.MiniPlayer
import com.example.audiobook.feature.player.PlayerScreen

/** The five main tabs (order from the design's tab bar). */
enum class Tab(val title: String, val icon: String, val selectedIcon: String) {
    Home("Home", "icon-home", "icon-home-fill"),
    Feed("Feed", "icon-feed", "icon-feed"),
    Explore("Explore", "icon-explore", "icon-explore"),
    Bookshelf("Bookshelf", "icon-bookshelf", "icon-bookshelf"),
    Account("Account", "icon-account", "icon-account"),
}

private data object HomeRoot : Screen { @Composable override fun Content() = HomeScreen() }
private data object FeedRoot : Screen { @Composable override fun Content() = FeedScreen() }
private data object ExploreRoot : Screen { @Composable override fun Content() = ExploreScreen() }
private data object BookshelfRoot : Screen { @Composable override fun Content() = BookshelfScreen() }
private data object AccountRoot : Screen { @Composable override fun Content() = AccountScreen() }

/**
 * Main navigation: a Material 3 navigation bar on translucent glass, one
 * back stack per tab, and the floating mini player above the bar.
 */
@Composable
fun MainTabs() {
    AppChrome {
        val player = AppServices.player
        var selected by rememberSaveable { mutableIntStateOf(0) }
        val navigators = Tab.entries.associateWith { tab ->
            rememberNavigator(
                when (tab) {
                    Tab.Home -> HomeRoot
                    Tab.Feed -> FeedRoot
                    Tab.Explore -> ExploreRoot
                    Tab.Bookshelf -> BookshelfRoot
                    Tab.Account -> AccountRoot
                }
            )
        }
        val current = Tab.entries[selected]

        LaunchedEffect(Unit) { restoreLastBook() }
        val link = DeepLinks.pending
        LaunchedEffect(link) {
            when (link) {
                null -> Unit
                DeepLink.Player -> { restoreLastBook(); player.isExpanded = player.book != null }
                DeepLink.Play -> { restoreLastBook(); player.resume(); player.isExpanded = player.book != null }
                DeepLink.Goals -> {
                    selected = Tab.Account.ordinal
                    navigators.getValue(Tab.Account).run { popToRoot(); push(ListeningGoalsRoute) }
                }
            }
            DeepLinks.pending = null
        }

        // Full-height screens (chats) hide the tab bar and the mini player.
        val showBars = !player.isMiniPlayerSuppressed
        val showMini = player.book != null && showBars
        val bottomInset = when {
            !showBars -> 0.dp
            showMini -> 80.dp + 72.dp
            else -> 80.dp + Spacing.md
        }

        GlassBackdrop {
            Box(Modifier.fillMaxSize().background(AppTheme.colors.background)) {
                CompositionLocalProvider(LocalBottomInset provides bottomInset) {
                    Box(Modifier.fillMaxSize().glassSource()) {
                        ScreenStack(navigators.getValue(current))
                    }
                }

                // Soft fade behind the status bar so scrolled content never runs into the system icons.
                Box(
                    Modifier
                        .fillMaxWidth()
                        .windowInsetsTopHeight(WindowInsets.statusBars)
                        .background(
                            Brush.verticalGradient(
                                listOf(AppTheme.colors.background, AppTheme.colors.background.copy(alpha = 0.6f))
                            )
                        )
                )

                Column(Modifier.align(Alignment.BottomCenter).fillMaxWidth()) {
                    AnimatedVisibility(
                        visible = showMini,
                        enter = fadeIn(tween(250)) + slideInVertically(tween(300)) { it / 2 },
                        exit = fadeOut(tween(200)) + slideOutVertically(tween(250)) { it / 2 },
                    ) {
                        MiniPlayer(
                            modifier = Modifier.padding(horizontal = Spacing.sm, vertical = Spacing.xs),
                            onOpen = { player.isExpanded = true },
                        )
                    }
                    AnimatedVisibility(
                        visible = showBars,
                        enter = fadeIn(tween(200)) + slideInVertically(tween(250)) { it },
                        exit = fadeOut(tween(150)) + slideOutVertically(tween(200)) { it },
                    ) {
                        TabBar(current) { tab ->
                            if (tab == current) navigators.getValue(tab).popToRoot()
                            selected = tab.ordinal
                        }
                    }
                }
            }
        }
    }
}

@Composable
private fun TabBar(current: Tab, onSelect: (Tab) -> Unit) {
    val colors = AppTheme.colors
    Column(Modifier.glass(RoundedCornerShape(topStart = 24.dp, topEnd = 24.dp))) {
        NavigationBar(
            containerColor = Color.Transparent,
            tonalElevation = 0.dp,
            windowInsets = WindowInsets(0, 0, 0, 0),
        ) {
            Tab.entries.forEach { tab ->
                val isSelected = tab == current
                NavigationBarItem(
                    selected = isSelected,
                    onClick = { onSelect(tab) },
                    icon = { KitIcon(if (isSelected) tab.selectedIcon else tab.icon, size = 24.dp) },
                    label = { Text(tab.title, style = AppTheme.type.xsMedium) },
                    colors = NavigationBarItemDefaults.colors(
                        selectedIconColor = colors.foreground,
                        selectedTextColor = colors.foreground,
                        indicatorColor = colors.foreground(0.10f),
                        unselectedIconColor = colors.foreground(0.5f),
                        unselectedTextColor = colors.foreground(0.5f),
                    ),
                )
            }
        }
        Spacer(Modifier.windowInsetsBottomHeight(WindowInsets.navigationBars))
    }
}

/** Shows the most recently listened book in the mini player (mock). */
private fun restoreLastBook() {
    val player = AppServices.player
    val repo = AppServices.repository
    if (player.book != null) return
    val id = repo.user.progress.keys.sorted().firstOrNull() ?: return
    repo.book(id)?.let(player::prepare)
}

/**
 * Hosts [content] with the app-wide overlays: full-screen presentations
 * (paywall, Wrapped, write review, ...) and the full-screen player.
 */
@Composable
fun AppChrome(content: @Composable () -> Unit) {
    val presenter = remember { Presenter() }
    val player = AppServices.player
    CompositionLocalProvider(LocalPresenter provides presenter) {
        Box(Modifier.fillMaxSize()) {
            content()

            presenter.stack.forEachIndexed { index, screen ->
                key(index, screen) {
                    // Each presentation gets its own stack so it can push screens.
                    PresentedLayer { PresentedStack(screen) }
                }
            }

            AnimatedVisibility(
                visible = player.isExpanded,
                enter = fadeIn(tween(250)) + slideInVertically(tween(350)) { it / 3 },
                exit = fadeOut(tween(250)) + slideOutVertically(tween(300)) { it / 3 },
            ) {
                // Back at the player's root collapses it; screens pushed inside pop first.
                ScreenStack(rememberNavigator(PlayerRoute, onExit = { player.isExpanded = false }))
            }
        }
    }
}

@Composable
private fun PresentedLayer(content: @Composable () -> Unit) {
    val visible = remember { MutableTransitionState(false).apply { targetState = true } }
    AnimatedVisibility(
        visibleState = visible,
        enter = fadeIn(tween(250)) + slideInVertically(tween(350)) { it / 4 },
        exit = fadeOut(tween(200)),
    ) {
        Box(Modifier.fillMaxSize().background(AppTheme.colors.background)) {
            content()
        }
    }
}

/** The full-screen player as a presentation root. */
data object PlayerRoute : Screen {
    @Composable
    override fun Content() = PlayerScreen(onClose = { AppServices.player.isExpanded = false })
}
