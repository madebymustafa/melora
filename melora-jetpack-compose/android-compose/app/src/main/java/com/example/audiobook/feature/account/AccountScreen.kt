package com.example.audiobook.feature.account

import androidx.compose.foundation.background
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.BoxWithConstraints
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.PaddingValues
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.offset
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material3.AlertDialog
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.blur
import androidx.compose.ui.draw.clip
import androidx.compose.ui.draw.drawWithContent
import androidx.compose.ui.draw.rotate
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.drawscope.clipRect
import androidx.compose.ui.hapticfeedback.HapticFeedbackType
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.platform.LocalHapticFeedback
import androidx.compose.ui.unit.dp
import com.example.audiobook.app.GiftRoute
import com.example.audiobook.app.ListeningGoalsRoute
import com.example.audiobook.app.LocalNavigator
import com.example.audiobook.app.MessagesRoute
import com.example.audiobook.app.PremiumRoute
import com.example.audiobook.app.Screen
import com.example.audiobook.core.AppServices
import com.example.audiobook.designsystem.AppTheme
import com.example.audiobook.designsystem.KitIcon
import com.example.audiobook.designsystem.Motion
import com.example.audiobook.designsystem.Radius
import com.example.audiobook.designsystem.Spacing
import com.example.audiobook.designsystem.appear
import com.example.audiobook.designsystem.components.AppScreen
import com.example.audiobook.designsystem.components.Avatar
import com.example.audiobook.designsystem.components.KitImage
import com.example.audiobook.designsystem.components.VerifiedBadge
import com.example.audiobook.designsystem.p3
import com.example.audiobook.designsystem.pressable
import com.example.audiobook.feature.kids.KidsModeScreen
import com.example.audiobook.feature.profile.KitSheet
import com.example.audiobook.feature.profile.LeaderboardsScreen
import com.example.audiobook.feature.profile.ProfileReviewsScreen
import com.example.audiobook.feature.profile.ProfileScreen

// Destinations opened from the Account tab.

data object ProfileRoute : Screen {
    @Composable override fun Content() = ProfileScreen()
}

data object AccountDetailRoute : Screen {
    @Composable override fun Content() = AccountDetailScreen()
}

data object LeaderboardsRoute : Screen {
    @Composable override fun Content() = LeaderboardsScreen()
}

data object MyReviewsRoute : Screen {
    @Composable override fun Content() = ProfileReviewsScreen()
}

data object KidsModeRoute : Screen {
    @Composable override fun Content() = KidsModeScreen()
}

data object PreferencesRoute : Screen {
    @Composable override fun Content() = PreferencesScreen()
}

data object NotificationSettingsRoute : Screen {
    @Composable override fun Content() = NotificationSettingsScreen()
}

/** Account tab root: profile header, premium banner and grouped navigation rows. */
@Composable
fun AccountScreen() {
    val nav = LocalNavigator.current
    val context = LocalContext.current
    val haptics = LocalHapticFeedback.current
    var confirmSignOut by remember { mutableStateOf(false) }
    var showFeedback by remember { mutableStateOf(false) }

    AppScreen(
        title = "Account",
        actions = {
            Box(Modifier.padding(end = Spacing.md)) {
                PremiumBadge("Get 35%") { nav.push(GiftRoute(null)) }
            }
        },
    ) { padding ->
        LazyColumn(
            Modifier.fillMaxSize(),
            contentPadding = PaddingValues(
                top = padding.calculateTopPadding() + Spacing.sm,
                bottom = padding.calculateBottomPadding() + Spacing.sm,
                start = Spacing.md,
                end = Spacing.md,
            ),
            verticalArrangement = Arrangement.spacedBy(Spacing.md),
        ) {
            item {
                AccountCard {
                    Column(Modifier.padding(Spacing.md), verticalArrangement = Arrangement.spacedBy(Spacing.lg)) {
                        AccountHeader(Modifier.appear())
                        PremiumBanner(Modifier.appear(Motion.STAGGER)) { nav.present(PremiumRoute) }
                        Column(verticalArrangement = Arrangement.spacedBy(Spacing.xxs)) {
                            Column(Modifier.appear(Motion.STAGGER * 2), verticalArrangement = Arrangement.spacedBy(Spacing.xxs)) {
                                AccountRow("Profile", "user-round") { nav.push(ProfileRoute) }
                                AccountRow("Account", "settings") { nav.push(AccountDetailRoute) }
                                AccountRow("Listening Goals", "goal") { nav.push(ListeningGoalsRoute) }
                                AccountRow("Leaderboards", "trophy") { nav.push(LeaderboardsRoute) }
                                AccountRow("My Reviews", "star") { nav.push(MyReviewsRoute) }
                                AccountRow("Kids Mode", "baby") { nav.push(KidsModeRoute) }
                                AccountRow("Messages", "mail", badge = 3) { nav.push(MessagesRoute) }
                                AccountRow("Preferences", "settings-2") { nav.push(PreferencesRoute) }
                                AccountRow("Notifications", "bell-ring") { nav.push(NotificationSettingsRoute) }
                            }
                            Column(Modifier.appear(Motion.STAGGER * 3), verticalArrangement = Arrangement.spacedBy(Spacing.xxs)) {
                                Box(
                                    Modifier
                                        .padding(start = 36.dp, top = Spacing.sm, bottom = Spacing.sm)
                                        .fillMaxWidth()
                                        .height(0.5.dp)
                                        .background(AppTheme.colors.border),
                                )
                                AccountRow("Privacy", "shield") { openUrl(context, "https://example.com/privacy") }
                                AccountRow("Support", "life-buoy") { mailSupport(context) }
                                AccountRow("Send Feedback", "message-square-quote", showsChevron = false) { showFeedback = true }
                                AccountRow("Terms of Use", "scroll-text") { openUrl(context, "https://example.com/terms") }
                            }
                        }
                    }
                }
            }
            item {
                Box(Modifier.fillMaxWidth(), contentAlignment = Alignment.Center) {
                    Row(
                        Modifier
                            .appear(Motion.STAGGER * 4)
                            .pressable { confirmSignOut = true }
                            .height(40.dp)
                            .padding(horizontal = Spacing.lg),
                        verticalAlignment = Alignment.CenterVertically,
                        horizontalArrangement = Arrangement.spacedBy(Spacing.xs),
                    ) {
                        val tint = AppTheme.colors.foreground(0.45f)
                        KitIcon("lucide-log-out", size = 14.dp, tint = tint)
                        Text("Log out", style = AppTheme.type.smMedium, color = tint)
                    }
                }
            }
        }
    }

    if (confirmSignOut) {
        AlertDialog(
            onDismissRequest = { confirmSignOut = false },
            containerColor = AppTheme.colors.elevated,
            title = { Text("Sign out of your account?", style = AppTheme.type.xlSemibold) },
            text = {
                Text(
                    "You’ll be asked to sign in again the next time you open the app.",
                    style = AppTheme.type.base,
                    color = AppTheme.colors.foregroundMuted,
                )
            },
            confirmButton = {
                TextButton(onClick = {
                    confirmSignOut = false
                    haptics.performHapticFeedback(HapticFeedbackType.Reject)
                    AppServices.settings.isSignedIn = false
                }) { Text("Sign Out", style = AppTheme.type.baseMedium, color = AppTheme.colors.destructive) }
            },
            dismissButton = {
                TextButton(onClick = { confirmSignOut = false }) {
                    Text("Cancel", style = AppTheme.type.baseMedium, color = AppTheme.colors.foreground)
                }
            },
        )
    }

    if (showFeedback) {
        KitSheet(onDismiss = { showFeedback = false }) { dismiss ->
            FeedbackSheetContent(onClose = dismiss)
        }
    }
}

// region Header

@Composable
private fun AccountHeader(modifier: Modifier = Modifier) {
    val user = AppServices.repository.user
    Column(
        modifier.fillMaxWidth(),
        horizontalAlignment = Alignment.CenterHorizontally,
        verticalArrangement = Arrangement.spacedBy(Spacing.xs),
    ) {
        Avatar(image = user.avatarImage, symbol = user.avatarSymbol, size = 44.dp)
        Column(horizontalAlignment = Alignment.CenterHorizontally, verticalArrangement = Arrangement.spacedBy(Spacing.xxs)) {
            Row(verticalAlignment = Alignment.CenterVertically, horizontalArrangement = Arrangement.spacedBy(Spacing.xxs)) {
                Text(user.name, style = AppTheme.type.lgMedium, color = AppTheme.colors.foreground)
                VerifiedBadge()
            }
            Text("Dostoevsky for depth, Gogol for grin.", style = AppTheme.type.xs, color = AppTheme.colors.foreground(0.9f))
        }
    }
}

// endregion

// region Premium banner

@Composable
private fun PremiumBanner(modifier: Modifier = Modifier, onOpenPremium: () -> Unit) {
    val repo = AppServices.repository
    val isPremium = AppServices.settings.isPremium || repo.user.isPremium
    val dark = AppTheme.colors.isDark
    // Premium banner gradient (P3): magenta in dark mode, soft pink in light mode.
    val pinkTop = if (dark) p3(0.78f, 0.1f, 0.42f) else p3(0.97f, 0.66f, 0.84f)
    val pinkBottom = if (dark) p3(0.72f, 0.08f, 0.4f) else p3(0.96f, 0.55f, 0.77f)
    val covers = listOf("book-ikigai", "book-dune", "book-the-lord-of-the-rings", "book-1984")
        .mapNotNull { repo.book(it)?.coverImage }
    val shape = RoundedCornerShape(Radius.md)

    BoxWithConstraints(
        modifier
            .fillMaxWidth()
            .height(142.dp)
            .clip(shape)
            .background(Brush.verticalGradient(listOf(pinkTop, pinkBottom))),
    ) {
        // The covers peek in from the top right, 32 dp in from the trailing edge.
        val centerX = maxWidth - 32.dp
        CoverGrid(covers, centerX)

        // Frosted lower band (from y = 74): a blurred copy of the covers under a light wash.
        Box(
            Modifier
                .fillMaxSize()
                .drawWithContent { clipRect(top = 74.dp.toPx()) { this@drawWithContent.drawContent() } },
        ) {
            Box(Modifier.fillMaxSize().background(pinkBottom))
            Box(Modifier.fillMaxSize().blur(9.dp)) { CoverGrid(covers, centerX) }
            Box(Modifier.fillMaxSize().background(Color.White.copy(alpha = 0.1f)))
        }
        Box(
            Modifier
                .offset(y = 74.dp)
                .fillMaxWidth()
                .height(0.5.dp)
                .background(Color.White.copy(alpha = 0.5f)),
        )

        Column(Modifier.padding(Spacing.md), verticalArrangement = Arrangement.spacedBy(Spacing.xxs)) {
            Text(
                if (isPremium) "Premium Active" else "Get Premium Access",
                style = AppTheme.type.base,
                color = AppTheme.colors.foreground,
            )
            Text(
                if (isPremium) "Thanks for supporting us." else "Listen without limits, anytime.",
                style = AppTheme.type.xs,
                color = AppTheme.colors.foreground(0.7f),
            )
        }

        Row(
            Modifier
                .padding(start = Spacing.md, top = 92.dp)
                .height(34.dp)
                .pressable(onClick = onOpenPremium)
                .background(AppTheme.colors.primary, CircleShape)
                .padding(horizontal = Spacing.md),
            verticalAlignment = Alignment.CenterVertically,
            horizontalArrangement = Arrangement.spacedBy(Spacing.xs),
        ) {
            KitIcon(if (isPremium) "lucide-settings" else "lucide-lock-open", size = 14.dp, tint = AppTheme.colors.primaryForeground)
            Text(if (isPremium) "Manage" else "Unlock", style = AppTheme.type.smMedium, color = AppTheme.colors.primaryForeground)
        }
    }
}

/** Four covers in two rows, tilted -30 degrees, centered at ([centerX], 67). */
@Composable
private fun CoverGrid(covers: List<String>, centerX: androidx.compose.ui.unit.Dp) {
    val widths = listOf(54.dp, 60.dp, 54.dp, 60.dp)
    val gridWidth = 123.6.dp
    val gridHeight = 152.dp
    Column(
        Modifier
            .offset(x = centerX - gridWidth / 2, y = 67.dp - gridHeight / 2)
            .size(gridWidth, gridHeight)
            .rotate(-30f),
        verticalArrangement = Arrangement.spacedBy(8.dp),
        horizontalAlignment = Alignment.CenterHorizontally,
    ) {
        for (row in 0 until 2) {
            Row(horizontalArrangement = Arrangement.spacedBy(4.8.dp)) {
                for (col in 0 until 2) {
                    val i = row * 2 + col
                    if (i < covers.size) {
                        KitImage(
                            covers[i],
                            Modifier
                                .width(widths[i])
                                .height(72.dp)
                                .clip(RoundedCornerShape(3.6.dp)),
                        )
                    }
                }
            }
        }
    }
}

// endregion
