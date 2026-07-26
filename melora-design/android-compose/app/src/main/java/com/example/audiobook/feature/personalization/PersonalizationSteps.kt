package com.example.audiobook.feature.personalization

import com.example.audiobook.designsystem.components.AppSlider
import androidx.compose.animation.AnimatedContent
import androidx.compose.animation.animateColorAsState
import androidx.compose.animation.core.animateFloatAsState
import androidx.compose.animation.core.tween
import androidx.compose.animation.fadeIn
import androidx.compose.animation.fadeOut
import androidx.compose.animation.slideInHorizontally
import androidx.compose.animation.togetherWith
import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.BoxWithConstraints
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.ExperimentalLayoutApi
import androidx.compose.foundation.layout.FlowRow
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material3.HorizontalDivider
import androidx.compose.material3.SegmentedButton
import androidx.compose.material3.SegmentedButtonDefaults
import androidx.compose.material3.SingleChoiceSegmentedButtonRow
import androidx.compose.material3.SliderDefaults
import androidx.compose.material3.Switch
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.alpha
import androidx.compose.ui.draw.clip
import androidx.compose.ui.draw.drawBehind
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.drawscope.Stroke
import androidx.compose.ui.hapticfeedback.HapticFeedbackType
import androidx.compose.ui.layout.layout
import androidx.compose.ui.platform.LocalHapticFeedback
import androidx.compose.ui.text.TextStyle
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.unit.Dp
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import com.example.audiobook.designsystem.AppTheme
import com.example.audiobook.designsystem.KitIcon
import com.example.audiobook.designsystem.Spacing
import com.example.audiobook.designsystem.appear
import com.example.audiobook.designsystem.glass
import com.example.audiobook.designsystem.hexColor
import com.example.audiobook.designsystem.pressable
import kotlin.math.roundToInt

// region Draft

internal enum class DraftFormat(val label: String) { All("All"), Audio("Audio"), Ebook("Ebook") }
internal enum class DraftKind(val label: String) { All("All"), Stories("Stories"), Novels("Novels") }
internal enum class GoalMode(val label: String) { Period("Period"), Daily("Daily") }
internal enum class DraftTheme(val label: String) { Dark("Dark"), Light("Light"), System("System") }

/** The answers collected while the user moves through the personalization steps. */
internal data class PersonalizationDraft(
    val genres: Set<String> = setOf("Sci-Fi", "Mystery", "Non-fiction"),
    val format: DraftFormat = DraftFormat.All,
    val kind: DraftKind = DraftKind.All,
    val goalMode: GoalMode = GoalMode.Period,
    val periodDays: Int = 30,
    val dailyMinutes: Int = 30,
    val booksCount: Float = 80f,
    val chaptersPerDay: Float = 3f,
    val theme: DraftTheme = DraftTheme.Dark,
    val accentEnabled: Boolean = true,
    val accentIndex: Int = 0,
    val autoBrightness: Boolean = true,
    val brightness: Float = 0.42f,
    val textSize: Float = 0.26f,
) {
    /** Picked genres in the order the chips are laid out. */
    val selectedGenres: List<String> get() = allGenres.map { it.name }.filter { it in genres }
}

internal data class Genre(val name: String, val emoji: String)

private val genreRows = listOf(
    listOf(Genre("Classics", "📚"), Genre("Sci-Fi", "🚀"), Genre("Mystery", "🕵️‍♂️")),
    listOf(Genre("Fantasy", "🐉"), Genre("Romance", "💖"), Genre("Historical", "🏰")),
    listOf(Genre("Non-fiction", "📖"), Genre("Thriller", "🔪"), Genre("Horror", "👻")),
    listOf(Genre("Poetry", "✒️"), Genre("Biography", "🧑‍🎤"), Genre("Philosophy", "🧠")),
)

internal val allGenres: List<Genre> = genreRows.flatten()

// endregion

// region Shared controls

@Composable
private fun SectionLabel(text: String, modifier: Modifier = Modifier) {
    Text(
        text,
        style = TextStyle(fontSize = 13.sp, fontWeight = FontWeight.Medium),
        color = AppTheme.colors.foreground(0.7f),
        modifier = modifier,
    )
}

@Composable
private fun Divider() {
    HorizontalDivider(thickness = 0.5.dp, color = AppTheme.colors.border)
}

/** Native segmented control. */
@Composable
private fun <T> Segmented(
    options: List<T>,
    selected: T,
    label: (T) -> String,
    modifier: Modifier = Modifier,
    onSelect: (T) -> Unit,
) {
    val haptics = LocalHapticFeedback.current
    SingleChoiceSegmentedButtonRow(modifier.fillMaxWidth()) {
        options.forEachIndexed { index, option ->
            SegmentedButton(
                selected = option == selected,
                onClick = {
                    if (option != selected) haptics.performHapticFeedback(HapticFeedbackType.SegmentTick)
                    onSelect(option)
                },
                shape = SegmentedButtonDefaults.itemShape(index, options.size),
                icon = {},
                label = { Text(label(option), maxLines = 1, overflow = TextOverflow.Ellipsis, style = AppTheme.type.smMedium) },
            )
        }
    }
}

/** Elevated container used by steps two to four. */
@Composable
private fun StepCard(bottomPadding: Dp = Spacing.md, content: @Composable () -> Unit) {
    val colors = AppTheme.colors
    val shape = RoundedCornerShape(28.dp)
    Box(
        Modifier
            .fillMaxWidth()
            .clip(shape)
            .background(colors.elevated, shape)
            .border(0.5.dp, colors.border, shape)
            .padding(start = Spacing.md, end = Spacing.md, top = Spacing.md, bottom = bottomPadding),
    ) { content() }
}

@Composable
private fun StepSlider(
    value: Float,
    onValueChange: (Float) -> Unit,
    modifier: Modifier = Modifier,
    range: ClosedFloatingPointRange<Float> = 0f..1f,
    snap: Boolean = false,
) {
    val colors = AppTheme.colors
    val haptics = LocalHapticFeedback.current
    AppSlider(
        value = value,
        onValueChange = {
            val v = if (snap) it.roundToInt().toFloat() else it
            if (snap && v != value) haptics.performHapticFeedback(HapticFeedbackType.SegmentTick)
            onValueChange(v)
        },
        valueRange = range,
        modifier = modifier,
        color = colors.foreground(0.8f),
            trackColor = colors.muted,
    )
}

// endregion

// region Step 1: Genres

/** Multi-select genre chips, three per row. */
@OptIn(ExperimentalLayoutApi::class)
@Composable
internal fun GenresStep(draft: PersonalizationDraft, onChange: (PersonalizationDraft) -> Unit) {
    val haptics = LocalHapticFeedback.current
    Column(Modifier.fillMaxWidth(), verticalArrangement = Arrangement.spacedBy(Spacing.sm)) {
        genreRows.forEachIndexed { rowIndex, row ->
            FlowRow(
                Modifier.appear(rowIndex * 40, offset = 6.dp),
                horizontalArrangement = Arrangement.spacedBy(Spacing.sm),
                verticalArrangement = Arrangement.spacedBy(Spacing.sm),
            ) {
                row.forEach { genre ->
                    val selected = genre.name in draft.genres
                    GenreChip(genre, selected) {
                        haptics.performHapticFeedback(HapticFeedbackType.SegmentTick)
                        onChange(draft.copy(genres = if (selected) draft.genres - genre.name else draft.genres + genre.name))
                    }
                }
            }
        }
    }
}

@Composable
private fun GenreChip(genre: Genre, selected: Boolean, onClick: () -> Unit) {
    val colors = AppTheme.colors
    val text by animateColorAsState(if (selected) colors.foreground else colors.foreground(0.7f), label = "chip-text")
    val stroke by animateColorAsState(if (selected) colors.foreground(0.6f) else colors.border, label = "chip-border")
    Box(
        Modifier
            .height(44.dp)
            .pressable(onClick = onClick)
            .background(colors.elevated, CircleShape)
            .border(if (selected) 1.dp else 0.5.dp, stroke, CircleShape)
            .padding(horizontal = Spacing.md),
        contentAlignment = Alignment.Center,
    ) {
        Text("${genre.name} ${genre.emoji}", style = TextStyle(fontSize = 14.sp), color = text, maxLines = 1)
    }
}

// endregion

// region Step 2: Habits

/** Format and content-type preferences. */
@Composable
internal fun HabitsStep(draft: PersonalizationDraft, onChange: (PersonalizationDraft) -> Unit) {
    Box(Modifier.appear(20)) {
        StepCard {
            Column(verticalArrangement = Arrangement.spacedBy(36.dp)) {
                Segmented(DraftFormat.entries, draft.format, { it.label }) { onChange(draft.copy(format = it)) }
                Segmented(DraftKind.entries, draft.kind, { it.label }) { onChange(draft.copy(kind = it)) }
            }
        }
    }
}

// endregion

// region Step 3: Goal

private val periods = listOf(30, 90, 180, 365)
private val minutes = listOf(15, 30, 45, 60)

/** Reading goal: period or daily target with a slider. */
@Composable
internal fun GoalStep(draft: PersonalizationDraft, onChange: (PersonalizationDraft) -> Unit) {
    Box(Modifier.appear(20)) {
        StepCard(bottomPadding = Spacing.lg) {
            Column(verticalArrangement = Arrangement.spacedBy(Spacing.lg)) {
                Segmented(GoalMode.entries, draft.goalMode, { it.label }) { onChange(draft.copy(goalMode = it)) }
                AnimatedContent(
                    targetState = draft.goalMode,
                    transitionSpec = {
                        val dir = if (targetState == GoalMode.Daily) 1 else -1
                        (fadeIn(tween(320)) + slideInHorizontally(tween(320)) { it / 6 * dir }) togetherWith fadeOut(tween(160))
                    },
                    label = "goal-mode",
                ) { mode ->
                    Column(verticalArrangement = Arrangement.spacedBy(Spacing.lg)) {
                        if (mode == GoalMode.Period) {
                            Column(verticalArrangement = Arrangement.spacedBy(10.dp)) {
                                SectionLabel("Choose Duration")
                                Segmented(periods, draft.periodDays, { "$it Days" }) { onChange(draft.copy(periodDays = it)) }
                            }
                            GoalRange("Number of Books", draft.booksCount, 1f..190f) { onChange(draft.copy(booksCount = it)) }
                        } else {
                            Column(verticalArrangement = Arrangement.spacedBy(10.dp)) {
                                SectionLabel("Minutes per Day")
                                Segmented(minutes, draft.dailyMinutes, { "$it min" }) { onChange(draft.copy(dailyMinutes = it)) }
                            }
                            GoalRange("Chapters per Day", draft.chaptersPerDay, 1f..10f) { onChange(draft.copy(chaptersPerDay = it)) }
                        }
                    }
                }
            }
        }
    }
}

/** Labelled native slider with a glass value bubble above the thumb and 🐌 / 🧠 end markers. */
@Composable
private fun GoalRange(
    title: String,
    value: Float,
    range: ClosedFloatingPointRange<Float>,
    onChange: (Float) -> Unit,
) {
    val fraction = (value - range.start) / (range.endInclusive - range.start)
    Column(verticalArrangement = Arrangement.spacedBy(Spacing.sm)) {
        SectionLabel(title)
        BoxWithConstraints(Modifier.fillMaxWidth()) {
            val thumb = 4.dp
            val center = thumb / 2 + (maxWidth - thumb) * fraction
            StepSlider(value, onChange, Modifier.fillMaxWidth().padding(top = 36.dp), range, snap = true)
            Box(
                Modifier
                    .layout { measurable, constraints ->
                        val p = measurable.measure(constraints.copy(minWidth = 0))
                        val x = (center.toPx() - p.width / 2f).roundToInt()
                            .coerceIn(0, (constraints.maxWidth - p.width).coerceAtLeast(0))
                        layout(constraints.maxWidth, p.height) { p.place(x, 0) }
                    }
                    .height(32.dp)
                    .glass(CircleShape)
                    .padding(horizontal = 14.dp),
                contentAlignment = Alignment.Center,
            ) {
                Text(
                    value.roundToInt().toString(),
                    style = TextStyle(fontSize = 16.sp, fontWeight = FontWeight.SemiBold, fontFeatureSettings = "tnum"),
                    color = AppTheme.colors.foreground,
                )
            }
        }
        Row(Modifier.fillMaxWidth().height(32.dp), verticalAlignment = Alignment.CenterVertically) {
            Text("🐌", style = TextStyle(fontSize = 24.sp))
            Spacer(Modifier.weight(1f))
            Text("🧠", style = TextStyle(fontSize = 24.sp))
        }
    }
}

// endregion

// region Step 4: Appearance

/** Tailwind 500 accents in the order the design lays them out (two rows of eight). */
private val accents = listOf(
    "#EF4444", "#F97316", "#F59E0B", "#EAB308", "#84CC16", "#22C55E", "#10B981", "#14B8A6",
    "#06B6D4", "#0EA5E9", "#3B82F6", "#8B5CF6", "#A855F7", "#D946EF", "#EC4899", "#F43F5E",
).map { hexColor(it) }

/** Theme, accent color, brightness and text size. */
@Composable
internal fun AppearanceStep(draft: PersonalizationDraft, onChange: (PersonalizationDraft) -> Unit) {
    val colors = AppTheme.colors
    StepCard(bottomPadding = Spacing.lg) {
        Column(verticalArrangement = Arrangement.spacedBy(Spacing.md)) {
            Row(
                Modifier.appear(40),
                verticalAlignment = Alignment.CenterVertically,
                horizontalArrangement = Arrangement.spacedBy(Spacing.sm),
            ) {
                SectionLabel("Theme", Modifier.weight(1f))
                Segmented(DraftTheme.entries, draft.theme, { it.label }, Modifier.width(228.dp)) {
                    onChange(draft.copy(theme = it))
                }
            }

            Divider()

            Column(Modifier.appear(80), verticalArrangement = Arrangement.spacedBy(Spacing.sm)) {
                Row(verticalAlignment = Alignment.CenterVertically) {
                    SectionLabel("Accent", Modifier.weight(1f))
                    Switch(checked = draft.accentEnabled, onCheckedChange = { onChange(draft.copy(accentEnabled = it)) })
                }
                Swatches(draft, onChange)
            }

            Divider()

            Column(Modifier.appear(120), verticalArrangement = Arrangement.spacedBy(Spacing.sm)) {
                Row(verticalAlignment = Alignment.CenterVertically, horizontalArrangement = Arrangement.spacedBy(Spacing.sm)) {
                    SectionLabel("Brightness", Modifier.weight(1f))
                    Text("Auto", style = TextStyle(fontSize = 12.sp), color = colors.foreground(0.6f))
                    Switch(checked = draft.autoBrightness, onCheckedChange = { onChange(draft.copy(autoBrightness = it)) })
                }
                Adjust(draft.brightness, "onb-sun-dim", 20.dp, "onb-sun", 20.dp) { onChange(draft.copy(brightness = it)) }
            }

            Divider()

            Column(Modifier.appear(160), verticalArrangement = Arrangement.spacedBy(Spacing.sm)) {
                SectionLabel("Text Size", Modifier.padding(bottom = Spacing.xs))
                Adjust(draft.textSize, "onb-text-smaller", 18.dp, "onb-text-larger", 24.dp) { onChange(draft.copy(textSize = it)) }
            }
        }
    }
}

@Composable
private fun Swatches(draft: PersonalizationDraft, onChange: (PersonalizationDraft) -> Unit) {
    val colors = AppTheme.colors
    val haptics = LocalHapticFeedback.current
    val dim by animateFloatAsState(if (draft.accentEnabled) 1f else 0.35f, label = "swatches")
    Column(
        Modifier.fillMaxWidth().height(73.dp).alpha(dim),
        verticalArrangement = Arrangement.spacedBy(Spacing.md),
    ) {
        accents.chunked(8).forEachIndexed { rowIndex, row ->
            Row(Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.SpaceBetween) {
                row.forEachIndexed { column, color ->
                    val index = rowIndex * 8 + column
                    val selected = draft.accentIndex == index
                    val ring by animateFloatAsState(if (selected) 1f else 0f, label = "ring")
                    val ringColor = colors.elevated
                    Box(
                        Modifier
                            .size(28.dp)
                            .pressable(enabled = draft.accentEnabled) {
                                if (!selected) haptics.performHapticFeedback(HapticFeedbackType.SegmentTick)
                                onChange(draft.copy(accentIndex = index))
                            }
                            .drawBehind {
                                val r = size.minDimension / 2
                                drawCircle(color, r)
                                if (ring > 0f) {
                                    drawCircle(ringColor.copy(alpha = ring), r - 1.dp.toPx(), style = Stroke(2.dp.toPx()))
                                    drawCircle(color.copy(alpha = ring), r + 1.5.dp.toPx(), style = Stroke(1.5.dp.toPx()))
                                }
                            },
                        contentAlignment = Alignment.Center,
                    ) {
                        KitIcon("icon-check", Modifier.alpha(ring), size = 16.dp, tint = Color.White)
                    }
                }
            }
        }
    }
}

@Composable
private fun Adjust(
    value: Float,
    leading: String,
    leadingSize: Dp,
    trailing: String,
    trailingSize: Dp,
    onChange: (Float) -> Unit,
) {
    val tint = AppTheme.colors.foregroundMuted
    Row(verticalAlignment = Alignment.CenterVertically, horizontalArrangement = Arrangement.spacedBy(20.dp)) {
        KitIcon(leading, size = leadingSize, tint = tint)
        StepSlider(value, onChange, Modifier.weight(1f))
        KitIcon(trailing, size = trailingSize, tint = tint)
    }
}

// endregion
