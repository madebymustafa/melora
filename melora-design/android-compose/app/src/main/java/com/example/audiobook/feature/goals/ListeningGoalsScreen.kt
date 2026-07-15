package com.example.audiobook.feature.goals

import androidx.compose.animation.AnimatedContent
import androidx.compose.animation.core.Animatable
import androidx.compose.animation.core.Spring
import androidx.compose.animation.core.spring
import androidx.compose.animation.core.tween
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
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.heightIn
import androidx.compose.foundation.layout.offset
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material3.CircularProgressIndicator
import androidx.compose.material3.LinearProgressIndicator
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableIntStateOf
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.saveable.rememberSaveable
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.layout.ContentScale
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.text.SpanStyle
import androidx.compose.ui.text.buildAnnotatedString
import androidx.compose.ui.text.withStyle
import androidx.compose.ui.unit.dp
import com.example.audiobook.core.AppServices
import com.example.audiobook.core.Book
import com.example.audiobook.designsystem.AppTheme
import com.example.audiobook.designsystem.KitIcon
import com.example.audiobook.designsystem.Motion
import com.example.audiobook.designsystem.Radius
import com.example.audiobook.designsystem.Spacing
import com.example.audiobook.designsystem.appear
import com.example.audiobook.designsystem.components.AppScreen
import com.example.audiobook.designsystem.components.KitImage
import com.example.audiobook.designsystem.components.TitleStyle
import com.example.audiobook.designsystem.p3
import com.example.audiobook.designsystem.pressable
import com.example.audiobook.feature.profile.BadgeArt
import com.example.audiobook.feature.profile.BadgeLabel
import com.example.audiobook.feature.profile.BadgeUnlockedSheet
import com.example.audiobook.feature.profile.ProfileBadge
import com.example.audiobook.feature.profile.SegmentedPicker
import com.example.audiobook.feature.profile.shareText
import kotlinx.coroutines.delay
import java.time.LocalDate
import java.time.format.TextStyle
import java.util.Locale

private const val BOOKS_FINISHED = 56
private const val DAYS_REMAINING = 138

/** Overall period progress shown in the hero and the progress bar. */
private const val PERIOD_PROGRESS = 0.74f

/**
 * Listening goals with Period and Daily tabs. Period shows long-term progress
 * toward a book target, a half-arc hero and the achievement badges; Daily
 * shows a scrolling calendar of listening days.
 */
@Composable
fun ListeningGoalsScreen() {
    val user = AppServices.repository.user
    var tab by rememberSaveable { mutableIntStateOf(0) } // 0 = Period, 1 = Daily
    var dailyMinutes by rememberSaveable { mutableIntStateOf(user.dailyGoalMinutes) }
    var periodBooks by rememberSaveable { mutableIntStateOf(90) }
    var periodDays by rememberSaveable { mutableIntStateOf(365) }
    var showSheet by remember { mutableStateOf(false) }
    var presentedBadge by remember { mutableStateOf<ProfileBadge?>(null) }
    val todayMinutes = user.minutesListenedThisWeek / 5

    AppScreen(title = "Listening Goals", titleStyle = TitleStyle.Inline) { padding ->
        AnimatedContent(
            targetState = tab,
            transitionSpec = { fadeIn(tween(Motion.SMOOTH)) togetherWith fadeOut(tween(Motion.SMOOTH / 2)) },
            label = "goals-tab",
        ) { current ->
            LazyColumn(
                Modifier.fillMaxSize(),
                contentPadding = PaddingValues(
                    top = padding.calculateTopPadding(),
                    bottom = padding.calculateBottomPadding() + Spacing.xl,
                    start = Spacing.md,
                    end = Spacing.md,
                ),
                verticalArrangement = Arrangement.spacedBy(Spacing.md),
            ) {
                if (current == 1) {
                    item {
                        Column(Modifier.goalCard(), verticalArrangement = Arrangement.spacedBy(Spacing.lg)) {
                            Row(verticalAlignment = Alignment.CenterVertically) {
                                GoalTabs(tab, { tab = it }, Modifier.width(180.dp))
                                Spacer(Modifier.weight(1f))
                                EditGoalButton(fullWidth = false) { showSheet = true }
                            }
                            GoalCalendar(dailyMinutes, todayMinutes, AppServices.repository.books)
                        }
                    }
                } else {
                    item {
                        PeriodCard(
                            tab = tab,
                            onTab = { tab = it },
                            periodBooks = periodBooks,
                            periodDays = periodDays,
                            onEdit = { showSheet = true },
                        )
                    }
                    item { GoalProgressHero(PERIOD_PROGRESS) }
                    item { Achievements(onSelect = { presentedBadge = it }) }
                }
            }
        }
    }

    if (showSheet) {
        SetGoalSheet(
            books = periodBooks,
            days = periodDays,
            minutes = dailyMinutes,
            initialTab = tab,
            onConfirm = { books, days, minutes ->
                periodBooks = books
                periodDays = days
                dailyMinutes = minutes
            },
            onDismiss = { showSheet = false },
        )
    }
    presentedBadge?.let { badge ->
        BadgeUnlockedSheet(badge, onDismiss = { presentedBadge = null })
    }
}

/** Rounded card surface used by goal screens. */
@Composable
internal fun Modifier.goalCard(): Modifier {
    val shape = RoundedCornerShape(Radius.xl)
    return this
        .fillMaxWidth()
        .background(AppTheme.colors.card, shape)
        .border(0.5.dp, AppTheme.colors.border, shape)
        .padding(Spacing.md)
}

@Composable
internal fun GoalTabs(selected: Int, onSelect: (Int) -> Unit, modifier: Modifier = Modifier) {
    SegmentedPicker(listOf("Period", "Daily"), selected, onSelect, modifier)
}

@Composable
private fun EditGoalButton(fullWidth: Boolean, modifier: Modifier = Modifier, onClick: () -> Unit) {
    Box(
        modifier
            .height(34.dp)
            .pressable(onClick = onClick)
            .background(AppTheme.colors.primary, CircleShape)
            .padding(horizontal = Spacing.md),
        contentAlignment = Alignment.Center,
    ) {
        Text("Edit Goal", style = AppTheme.type.smMedium, color = AppTheme.colors.primaryForeground)
    }
}

// region Period

@Composable
private fun PeriodCard(tab: Int, onTab: (Int) -> Unit, periodBooks: Int, periodDays: Int, onEdit: () -> Unit) {
    val context = LocalContext.current
    val colors = AppTheme.colors
    val bar = remember { Animatable(0f) }
    LaunchedEffect(Unit) {
        delay(200)
        bar.animateTo(PERIOD_PROGRESS, spring(dampingRatio = 0.8f, stiffness = Spring.StiffnessVeryLow))
    }
    Column(Modifier.goalCard(), verticalArrangement = Arrangement.spacedBy(Spacing.md)) {
        GoalTabs(tab, onTab, Modifier.width(180.dp))

        Column(verticalArrangement = Arrangement.spacedBy(Spacing.sm)) {
            Row(verticalAlignment = Alignment.CenterVertically) {
                KitIcon("lucide-circle-dashed", size = 16.dp, tint = colors.foreground(0.7f))
                Spacer(Modifier.width(Spacing.xs))
                Text("Progress", style = AppTheme.type.base, color = colors.foreground(0.7f), modifier = Modifier.weight(1f))
                Text("${Math.round(PERIOD_PROGRESS * 100)}%", style = AppTheme.type.lgMedium, color = colors.foreground)
            }
            LinearProgressIndicator(
                progress = { bar.value },
                modifier = Modifier
                    .fillMaxWidth()
                    .height(6.dp),
                color = colors.primary,
                trackColor = colors.foreground(0.12f),
                gapSize = 0.dp,
                drawStopIndicator = {},
            )
            Row(Modifier.padding(top = Spacing.xs), verticalAlignment = Alignment.Top) {
                Stat("Book Finished", "lucide-book-open", BOOKS_FINISHED, periodBooks, Modifier.weight(1f))
                Stat("Days Remaining", "lucide-calendar", DAYS_REMAINING, periodDays, Modifier.weight(1f))
            }
        }

        Row(horizontalArrangement = Arrangement.spacedBy(Spacing.sm), verticalAlignment = Alignment.CenterVertically) {
            Row(
                Modifier
                    .height(34.dp)
                    .pressable { shareText(context, "I've finished $BOOKS_FINISHED of $periodBooks books this year!") }
                    .border(1.dp, colors.border, CircleShape)
                    .padding(horizontal = Spacing.md),
                verticalAlignment = Alignment.CenterVertically,
                horizontalArrangement = Arrangement.spacedBy(Spacing.xs),
            ) {
                KitIcon("lucide-upload", size = 14.dp, tint = colors.foreground)
                Text("Share", style = AppTheme.type.smMedium, color = colors.foreground)
            }
            EditGoalButton(fullWidth = true, Modifier.weight(1f), onClick = onEdit)
        }
    }
}

@Composable
private fun Stat(title: String, icon: String, value: Int, total: Int, modifier: Modifier) {
    val colors = AppTheme.colors
    Row(modifier, horizontalArrangement = Arrangement.spacedBy(Spacing.xs)) {
        KitIcon(icon, size = 16.dp, tint = colors.foreground(0.7f))
        Column(verticalArrangement = Arrangement.spacedBy(Spacing.xxs)) {
            Text(title, style = AppTheme.type.xs, color = colors.foreground(0.7f))
            Text(
                buildAnnotatedString {
                    withStyle(SpanStyle(color = colors.foreground)) { append("$value") }
                    append("/$total")
                },
                style = AppTheme.type.baseMedium,
                color = colors.foregroundMuted,
            )
        }
    }
}

@Composable
private fun Achievements(onSelect: (ProfileBadge) -> Unit) {
    val colors = AppTheme.colors
    Column(Modifier.goalCard(), verticalArrangement = Arrangement.spacedBy(Spacing.lg)) {
        Column(verticalArrangement = Arrangement.spacedBy(Spacing.xxs)) {
            Text("Achievements", style = AppTheme.type.xsMedium, color = colors.foreground)
            Text("Collect badges as you read and listen.", style = AppTheme.type.xs, color = colors.foreground(0.7f))
        }
        Column(verticalArrangement = Arrangement.spacedBy(28.dp)) {
            ProfileBadge.samples.chunked(3).forEachIndexed { row, badges ->
                Row(horizontalArrangement = Arrangement.spacedBy(Spacing.sm)) {
                    badges.forEachIndexed { col, badge ->
                        Box(
                            Modifier
                                .weight(1f)
                                .appear((row * 3 + col) * 30)
                                .pressable { onSelect(badge) },
                            contentAlignment = Alignment.BottomCenter,
                        ) {
                            BadgeArt(badge, size = 100.dp)
                            BadgeLabel(badge.name)
                        }
                    }
                }
            }
        }
    }
}

// endregion

// region Daily calendar

/** Vertically stacked months, each with a weekday header and a day grid. */
@Composable
private fun GoalCalendar(dailyGoal: Int, todayMinutes: Int, books: List<Book>) {
    val today = remember { LocalDate.now() }
    val symbols = listOf("S", "M", "T", "W", "T", "F", "S")
    Column(Modifier.fillMaxWidth(), verticalArrangement = Arrangement.spacedBy(Spacing.lg)) {
        for (offset in 0 until 4) {
            val first = today.withDayOfMonth(1).plusMonths(offset.toLong())
            val days = first.lengthOfMonth()
            val lead = first.dayOfWeek.value % 7
            val todayNumber = if (offset == 0) today.dayOfMonth else null
            Column(verticalArrangement = Arrangement.spacedBy(Spacing.sm)) {
                Text(
                    first.month.getDisplayName(TextStyle.SHORT, Locale.US),
                    style = AppTheme.type.xsMedium,
                    color = AppTheme.colors.foreground(0.9f),
                )
                val cells: List<Int?> = List(lead) { null } + (1..days).toList()
                Column(verticalArrangement = Arrangement.spacedBy(Spacing.xs)) {
                    Row {
                        symbols.forEach {
                            Text(
                                it, style = AppTheme.type.xs, color = AppTheme.colors.foregroundMuted,
                                textAlign = androidx.compose.ui.text.style.TextAlign.Center,
                                modifier = Modifier.weight(1f),
                            )
                        }
                    }
                    cells.chunked(7).forEach { week ->
                        Row {
                            for (i in 0 until 7) {
                                Box(Modifier.weight(1f).heightIn(min = 40.dp), contentAlignment = Alignment.Center) {
                                    val day = week.getOrNull(i)
                                    if (day != null) {
                                        DayCell(
                                            day = day,
                                            progress = dayProgress(day, todayNumber, todayMinutes, dailyGoal),
                                            cover = if (books.isEmpty()) null else books[(day * 5 + offset) % books.size].coverImage,
                                            isToday = day == todayNumber,
                                        )
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}

/** Fraction of the daily goal listened: sample data for past days, real minutes for today. */
private fun dayProgress(day: Int, todayNumber: Int?, todayMinutes: Int, dailyGoal: Int): Float {
    if (todayNumber == null) return 0f
    if (day == todayNumber) return todayMinutes.toFloat() / maxOf(dailyGoal, 1)
    if (day > todayNumber) return 0f
    val bucket = (day * 7 + 3) % 10
    return when (bucket) {
        in 0..2 -> 0f
        in 3..5 -> 0.35f + (bucket - 3) * 0.2f
        else -> 1f
    }
}

/** One calendar day: plain number, or a cover thumbnail with a progress ring. */
@Composable
private fun DayCell(day: Int, progress: Float, cover: String?, isToday: Boolean) {
    val colors = AppTheme.colors
    val gold = if (colors.isDark) p3(0.98f, 0.75f, 0.14f) else p3(0.92f, 0.65f, 0.02f)
    val done = progress >= 1f
    Box(Modifier.size(36.dp), contentAlignment = Alignment.Center) {
        if (isToday) {
            Box(
                Modifier
                    .size(36.dp)
                    .background(gold.copy(alpha = 0.18f), CircleShape)
                    .border(2.dp, gold, CircleShape),
            )
        } else if (progress > 0f && cover != null) {
            KitImage(cover, Modifier.size(34.dp).clip(CircleShape), contentScale = ContentScale.Crop)
            Box(Modifier.size(34.dp).background(Color.Black.copy(alpha = if (done) 0.55f else 0.35f), CircleShape))
            CircularProgressIndicator(
                progress = { if (done) 1f else progress.coerceAtMost(1f) },
                modifier = Modifier.size(36.dp),
                color = if (done) colors.foreground(0.25f) else colors.foreground,
                trackColor = colors.foreground(0.25f),
                strokeWidth = 2.dp,
                gapSize = 0.dp,
            )
        }
        if (done && !isToday) {
            KitIcon("checkmark", size = 13.dp, tint = Color.White)
        } else {
            Text(
                "$day",
                style = AppTheme.type.xs,
                color = if (progress > 0f && !isToday) Color.White else colors.foreground(0.7f),
            )
        }
    }
}

// endregion

/** Pins content to an absolute design position (center point) inside a fixed canvas. */
internal fun Modifier.centeredAt(x: Float, y: Float, width: Float, height: Float): Modifier =
    this
        .offset(x = (x - width / 2).dp, y = (y - height / 2).dp)
        .size(width.dp, height.dp)
