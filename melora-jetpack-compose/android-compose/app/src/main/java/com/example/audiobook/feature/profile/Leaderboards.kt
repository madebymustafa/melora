package com.example.audiobook.feature.profile

import androidx.compose.animation.AnimatedContent
import androidx.compose.animation.core.Animatable
import androidx.compose.animation.core.Spring
import androidx.compose.animation.core.spring
import androidx.compose.animation.fadeIn
import androidx.compose.animation.fadeOut
import androidx.compose.animation.togetherWith
import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.PaddingValues
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.offset
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.itemsIndexed
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.material3.DropdownMenu
import androidx.compose.material3.DropdownMenuItem
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.saveable.rememberSaveable
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.graphicsLayer
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.unit.Dp
import androidx.compose.ui.unit.dp
import com.example.audiobook.core.AppServices
import com.example.audiobook.core.UserProfile
import com.example.audiobook.designsystem.AppTheme
import com.example.audiobook.designsystem.KitIcon
import com.example.audiobook.designsystem.Motion
import com.example.audiobook.designsystem.Spacing
import com.example.audiobook.designsystem.appear
import com.example.audiobook.designsystem.components.AppScreen
import com.example.audiobook.designsystem.components.TitleStyle
import com.example.audiobook.designsystem.components.ToolbarIcon
import com.example.audiobook.designsystem.hexColor
import com.example.audiobook.designsystem.p3
import kotlinx.coroutines.delay
import kotlinx.coroutines.launch
import kotlin.math.abs

/** Listening-time ranking with a period switcher, a top-3 podium and a ranked list. */
@Composable
fun LeaderboardsScreen() {
    val context = LocalContext.current
    val user = AppServices.repository.user
    var period by rememberSaveable { mutableStateOf(LeaderboardPeriod.Week) }
    var menu by remember { mutableStateOf(false) }
    val entries = remember(period) { LeaderboardMock.entries(period, user) }

    AppScreen(
        title = "Leaderboards 🏆",
        titleStyle = TitleStyle.Inline,
        actions = {
            Box {
                ToolbarIcon("icon-ellipsis-vertical") { menu = true }
                DropdownMenu(expanded = menu, onDismissRequest = { menu = false }, containerColor = AppTheme.colors.elevated) {
                    DropdownMenuItem(
                        text = { Text("Share My Rank", style = AppTheme.type.base) },
                        leadingIcon = { KitIcon("square.and.arrow.up", size = 18.dp) },
                        onClick = {
                            menu = false
                            val rank = entries.indexOfFirst { it.isCurrentUser } + 1
                            val hours = entries.first { it.isCurrentUser }.hours
                            shareText(context, "I'm #$rank on the leaderboard ${period.title.lowercase()} with $hours hours of listening!")
                        },
                    )
                }
            }
        },
    ) { padding ->
        LazyColumn(
            Modifier.fillMaxSize(),
            contentPadding = PaddingValues(
                top = padding.calculateTopPadding(),
                bottom = padding.calculateBottomPadding() + Spacing.xl,
                start = Spacing.md,
                end = Spacing.md,
            ),
        ) {
            item {
                SegmentedPicker(
                    options = LeaderboardPeriod.entries.map { it.title },
                    selectedIndex = period.ordinal,
                    onSelect = { period = LeaderboardPeriod.entries[it] },
                    modifier = Modifier
                        .fillMaxWidth()
                        .appear(),
                )
            }
            item {
                Box(Modifier.padding(top = Spacing.lg)) {
                    LeaderboardPodium(entries[0], entries[1], entries[2], period)
                }
            }
            item { Box(Modifier.height(Spacing.lg)) }
            itemsIndexed(entries.drop(3), key = { _, e -> e.id }) { index, entry ->
                LeaderboardRow(
                    rank = index + 4,
                    entry = entry,
                    modifier = Modifier
                        .padding(bottom = Spacing.xxs)
                        .appear(Motion.STAGGER * minOf(index, 6), offset = 20.dp),
                )
            }
        }
    }
}

// region Podium

/** Ring / badge color per rank (P3): gold, green, purple. */
@Composable
private fun rankColor(rank: Int): Color {
    val dark = AppTheme.colors.isDark
    return when (rank) {
        1 -> if (dark) p3(1.0f, 0.65f, 0.05f) else p3(0.96f, 0.6f, 0.02f)
        2 -> if (dark) p3(0.1f, 0.78f, 0.55f) else p3(0.05f, 0.7f, 0.48f)
        else -> if (dark) p3(0.6f, 0.38f, 1.0f) else p3(0.52f, 0.3f, 0.95f)
    }
}

@Composable
private fun LeaderboardPodium(first: LeaderboardEntry, second: LeaderboardEntry, third: LeaderboardEntry, period: LeaderboardPeriod) {
    Row(
        Modifier
            .fillMaxWidth()
            .padding(top = Spacing.md),
        verticalAlignment = Alignment.Bottom,
    ) {
        PodiumColumn(second, 2, 70.dp, period, Modifier.weight(1f))
        PodiumColumn(first, 1, 84.dp, period, Modifier.weight(1f).offset(y = (-14).dp))
        PodiumColumn(third, 3, 70.dp, period, Modifier.weight(1f))
    }
}

@Composable
private fun PodiumColumn(entry: LeaderboardEntry, rank: Int, avatar: Dp, period: LeaderboardPeriod, modifier: Modifier) {
    val color = rankColor(rank)
    val colors = AppTheme.colors
    val rise = remember { Animatable(0f) }
    LaunchedEffect(period) {
        rise.snapTo(0f)
        delay(120L + rank * 80L)
        launch { rise.animateTo(1f, spring(dampingRatio = 0.7f, stiffness = Spring.StiffnessMediumLow)) }
    }
    Column(modifier, horizontalAlignment = Alignment.CenterHorizontally) {
        Box(Modifier.height(avatar + 6.dp).fillMaxWidth(), contentAlignment = Alignment.Center) {
            if (rank == 1) {
                Row(
                    Modifier.offset(y = avatar * 0.12f),
                    horizontalArrangement = Arrangement.spacedBy(avatar * 0.62f),
                ) {
                    AnimatedLaurel(leading = true, color = color, height = avatar * 0.62f, delayMillis = 300)
                    AnimatedLaurel(leading = false, color = color, height = avatar * 0.62f, delayMillis = 300)
                }
            }
            Box(
                Modifier
                    .graphicsLayer {
                        val s = 0.6f + 0.4f * rise.value
                        scaleX = s; scaleY = s
                        alpha = rise.value.coerceIn(0f, 1f)
                    }
                    .border(2.5.dp, color, CircleShape)
                    .padding(3.dp),
            ) {
                ProfileAvatar(symbol = entry.symbol, image = entry.image, size = avatar)
            }
            // Rank seal, top-right.
            val seal = if (rank == 1) 40.dp else 34.dp
            Box(
                Modifier
                    .offset(x = avatar * 0.42f, y = -avatar * 0.4f)
                    .size(seal)
                    .background(color, medalShape(8)),
                contentAlignment = Alignment.Center,
            ) {
                Text("#$rank", style = boldNumberStyle(if (rank == 1) 17 else 14), color = Color.White)
            }
            // Hours pill overlapping the bottom edge.
            AnimatedContent(
                targetState = entry.hours,
                transitionSpec = { fadeIn() togetherWith fadeOut() },
                label = "hours",
                modifier = Modifier.offset(y = avatar / 2 + 4.dp),
            ) { hours ->
                Text(
                    "$hours hours",
                    style = AppTheme.type.xsMedium,
                    color = colors.foreground(0.8f),
                    modifier = Modifier
                        .background(colors.elevated, CircleShape)
                        .border(0.5.dp, colors.border, CircleShape)
                        .padding(horizontal = Spacing.xs, vertical = 4.dp),
                )
            }
        }
        Text(
            entry.name,
            style = AppTheme.type.baseMedium,
            color = colors.foreground,
            maxLines = 1,
            overflow = TextOverflow.Ellipsis,
            modifier = Modifier.padding(top = Spacing.sm + 6.dp),
        )
    }
}

// endregion

// region Row

@Composable
private fun LeaderboardRow(rank: Int, entry: LeaderboardEntry, modifier: Modifier = Modifier) {
    val colors = AppTheme.colors
    Row(
        modifier
            .fillMaxWidth()
            .padding(horizontal = Spacing.sm, vertical = Spacing.xs),
        verticalAlignment = Alignment.CenterVertically,
        horizontalArrangement = Arrangement.spacedBy(Spacing.sm),
    ) {
        Box(
            Modifier
                .size(44.dp)
                .background(if (colors.isDark) p3(0.99f, 0.82f, 0.25f) else p3(0.99f, 0.78f, 0.2f), medalShape(8)),
            contentAlignment = Alignment.Center,
        ) {
            Text("#$rank", style = AppTheme.type.smMedium, color = hexColor("#422006"))
        }
        Column(Modifier.weight(1f), verticalArrangement = Arrangement.spacedBy(2.dp)) {
            Text(entry.name, style = AppTheme.type.baseMedium, color = colors.foreground)
            Text("${entry.hours} hours", style = AppTheme.type.sm, color = colors.foregroundMuted)
        }
        if (entry.change == 0) {
            Text("—", style = AppTheme.type.sm, color = colors.foregroundMuted)
        } else {
            Column(horizontalAlignment = Alignment.CenterHorizontally, verticalArrangement = Arrangement.spacedBy(2.dp)) {
                Text("${abs(entry.change)}", style = AppTheme.type.sm, color = colors.foreground)
                KitIcon(
                    if (entry.change > 0) "chevron.up" else "chevron.down",
                    size = 14.dp,
                    tint = if (entry.change > 0) colors.successBright else colors.destructive,
                )
            }
        }
        ProfileAvatar(symbol = entry.symbol, image = entry.image, size = 48.dp)
    }
}

// endregion

// region Mock data

/** Time window of the leaderboard. */
internal enum class LeaderboardPeriod(val title: String) { Week("This Week"), Month("This Month"), AllTime("All Time") }

internal data class LeaderboardEntry(
    val id: String,
    val name: String,
    val symbol: String,
    val image: String?,
    val hours: Int,
    /** Positions gained (positive) or lost (negative) since the previous period. */
    val change: Int,
    val isCurrentUser: Boolean,
)

/** Fictional leaderboard data. Replace with a backend response. */
internal object LeaderboardMock {
    private val roster = listOf(
        Triple("Anna Kovács", "leaf.fill", "avatar-person-13"),
        Triple("Liam Carter", "moon.stars.fill", "avatar-person-14"),
        Triple("Sofia Mendes", "sparkles", "avatar-person-15"),
        Triple("Mateo Rossi", "headphones", "avatar-person-16"),
        Triple("Elena Petrova", "book.fill", "avatar-person-17"),
        Triple("Jonas Müller", "star.fill", "avatar-person-10"),
        Triple("Isabella Chen", "flame.fill", "avatar-person-11"),
        Triple("David Kim", "bolt.fill", "avatar-person-09"),
        Triple("Lucas Silva", "cloud.sun.fill", "avatar-person-08"),
    )

    private class Values(val hours: List<Int>, val changes: List<Int>, val user: Int, val userChange: Int)

    private fun data(period: LeaderboardPeriod) = when (period) {
        LeaderboardPeriod.Week -> Values(listOf(23, 17, 16, 15, 15, 14, 13, 11, 9), listOf(1, 2, -2, 1, -1, 0, 2, 2, 2), 38, 3)
        LeaderboardPeriod.Month -> Values(listOf(96, 88, 81, 74, 70, 66, 61, 55, 49), listOf(0, 1, 2, -1, 1, 2, -2, 0, 1), 79, 2)
        LeaderboardPeriod.AllTime -> Values(listOf(412, 388, 361, 340, 322, 301, 280, 262, 240), listOf(0, 0, 1, -1, 0, 2, -1, 1, 0), 305, 1)
    }

    fun entries(period: LeaderboardPeriod, user: UserProfile): List<LeaderboardEntry> {
        val values = data(period)
        val result = roster.mapIndexed { index, (name, symbol, image) ->
            LeaderboardEntry(name, name, symbol, image, values.hours[index], values.changes[index], false)
        } + LeaderboardEntry("current-user", user.name, user.avatarSymbol, user.avatarImage, values.user, values.userChange, true)
        return result.sortedByDescending { it.hours }
    }
}

// endregion
