package com.example.audiobook.feature.narrators

import androidx.compose.animation.AnimatedContent
import androidx.compose.animation.core.LinearEasing
import androidx.compose.animation.core.animateFloat
import androidx.compose.animation.core.animateFloatAsState
import androidx.compose.animation.core.infiniteRepeatable
import androidx.compose.animation.core.rememberInfiniteTransition
import androidx.compose.animation.core.tween
import androidx.compose.animation.fadeIn
import androidx.compose.animation.fadeOut
import androidx.compose.animation.togetherWith
import androidx.compose.foundation.Canvas
import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.PaddingValues
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.items
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.material3.CircularProgressIndicator
import androidx.compose.material3.HorizontalDivider
import androidx.compose.material3.SegmentedButton
import androidx.compose.material3.SegmentedButtonDefaults
import androidx.compose.material3.SingleChoiceSegmentedButtonRow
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
import androidx.compose.ui.geometry.CornerRadius
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.geometry.Size
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.StrokeCap
import androidx.compose.ui.hapticfeedback.HapticFeedbackType
import androidx.compose.ui.platform.LocalHapticFeedback
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.unit.dp
import com.example.audiobook.app.Screen
import com.example.audiobook.core.AppServices
import com.example.audiobook.core.Narrator
import com.example.audiobook.designsystem.AppTheme
import com.example.audiobook.designsystem.KitIcon
import com.example.audiobook.designsystem.Spacing
import com.example.audiobook.designsystem.appear
import com.example.audiobook.designsystem.components.AppScreen
import com.example.audiobook.designsystem.components.Avatar
import com.example.audiobook.designsystem.components.TitleStyle
import com.example.audiobook.designsystem.hexColor
import com.example.audiobook.designsystem.pressable
import com.example.audiobook.designsystem.reduceMotion
import com.example.audiobook.feature.reviews.PersonVerifiedBadge
import com.example.audiobook.feature.reviews.compactCount
import kotlin.math.sin
import kotlinx.coroutines.delay

/** Opens "Choose Your Narrator" for a book. */
data class ChooseNarratorRoute(val bookId: String) : Screen {
    @Composable override fun Content() = ChooseNarratorScreen(bookId)
}

private enum class VoiceFilter(val label: String) { All("All"), AI("Ai Voice"), Narrators("Narrators") }

private const val SAMPLE_MILLIS = 6000

/** Mock AI voice offered next to the human narrators. */
private val aiVoice = Narrator(
    id = "ai-aurora",
    name = "Aurora",
    bio = "AI generated voice",
    avatarSymbol = "waveform.circle.fill",
    avatarImage = "voice-aurora",
    followers = 9_000,
)

private fun Narrator.isAI() = id.startsWith("ai-")

/**
 * "Choose Your Narrator": filter, narrator list and sample playback.
 * Sample playback is simulated (animated waveform and progress ring); no audio is played.
 */
@Composable
fun ChooseNarratorScreen(bookId: String) {
    val repo = AppServices.repository
    val book = repo.book(bookId) ?: return
    val colors = AppTheme.colors
    val haptics = LocalHapticFeedback.current
    var filter by rememberSaveable { mutableStateOf(VoiceFilter.All) }
    var selectedId by rememberSaveable { mutableStateOf(book.narratorId) }
    var playingId by remember { mutableStateOf<String?>(null) }

    // Stops a sample after its duration; restarting a sample restarts the timer.
    LaunchedEffect(playingId) {
        if (playingId != null) {
            delay(SAMPLE_MILLIS.toLong())
            playingId = null
        }
    }

    val all = repo.narrators + aiVoice
    val voices = when (filter) {
        VoiceFilter.All -> all
        VoiceFilter.AI -> all.filter { it.isAI() }
        VoiceFilter.Narrators -> all.filterNot { it.isAI() }
    }

    AppScreen(title = "Choose Your Narrator", titleStyle = TitleStyle.Inline, background = colors.elevated) { padding ->
        LazyColumn(
            contentPadding = PaddingValues(
                start = Spacing.md,
                end = Spacing.md,
                top = padding.calculateTopPadding() + Spacing.xs,
                bottom = padding.calculateBottomPadding() + Spacing.md,
            ),
        ) {
            item(key = "intro") {
                Column(horizontalAlignment = Alignment.CenterHorizontally, modifier = Modifier.fillMaxWidth()) {
                    Text(
                        "You can change how this book sounds anytime. Pick from professional narrators already available, or let AI generate a voice that matches your style. Once selected, the book will play in that voice.",
                        style = AppTheme.type.xs,
                        color = colors.foreground(0.7f),
                        textAlign = TextAlign.Center,
                    )
                    SingleChoiceSegmentedButtonRow(
                        Modifier
                            .padding(vertical = Spacing.md)
                            .width(280.dp),
                    ) {
                        VoiceFilter.entries.forEachIndexed { index, option ->
                            SegmentedButton(
                                selected = filter == option,
                                onClick = {
                                    if (filter != option) haptics.performHapticFeedback(HapticFeedbackType.SegmentTick)
                                    filter = option
                                },
                                shape = SegmentedButtonDefaults.itemShape(index, VoiceFilter.entries.size),
                                icon = {},
                                colors = SegmentedButtonDefaults.colors(
                                    activeContainerColor = colors.card,
                                    activeContentColor = colors.foreground,
                                    inactiveContainerColor = Color.Transparent,
                                    inactiveContentColor = colors.foreground(0.7f),
                                    activeBorderColor = colors.border,
                                    inactiveBorderColor = colors.border,
                                ),
                            ) { Text(option.label, style = AppTheme.type.smMedium, maxLines = 1) }
                        }
                    }
                }
            }
            items(voices, key = { it.id }) { voice ->
                val titles = if (voice.isAI()) 12 else maxOf(1, repo.booksByNarrator(voice.id).size)
                NarratorRow(
                    narrator = voice,
                    titles = titles,
                    isSelected = selectedId == voice.id,
                    isPlaying = playingId == voice.id,
                    onToggleSample = { playingId = if (playingId == voice.id) null else voice.id },
                    onSelect = {
                        if (selectedId != voice.id) haptics.performHapticFeedback(HapticFeedbackType.SegmentTick)
                        selectedId = voice.id
                    },
                    modifier = Modifier
                        .animateItem()
                        .appear(voices.indexOf(voice) * 50, offset = 8.dp),
                )
            }
        }
    }
}

@Composable
private fun NarratorRow(
    narrator: Narrator,
    titles: Int,
    isSelected: Boolean,
    isPlaying: Boolean,
    onToggleSample: () -> Unit,
    onSelect: () -> Unit,
    modifier: Modifier = Modifier,
) {
    val colors = AppTheme.colors
    val isAI = narrator.isAI()
    Box(modifier) {
        Row(
            Modifier
                .fillMaxWidth()
                .padding(vertical = Spacing.sm),
            verticalAlignment = Alignment.CenterVertically,
            horizontalArrangement = Arrangement.spacedBy(Spacing.md),
        ) {
            SampleAvatar(narrator, isPlaying, Modifier.pressable(onClick = onToggleSample))
            Column(
                Modifier
                    .weight(1f)
                    .pressable(onClick = onSelect),
                verticalArrangement = Arrangement.spacedBy(Spacing.xs),
            ) {
                Row(verticalAlignment = Alignment.CenterVertically, horizontalArrangement = Arrangement.spacedBy(Spacing.md)) {
                    Row(
                        Modifier.weight(1f),
                        verticalAlignment = Alignment.CenterVertically,
                        horizontalArrangement = Arrangement.spacedBy(Spacing.xxs),
                    ) {
                        Text(
                            if (isAI) "${narrator.name} (AI Voice)" else narrator.name,
                            style = AppTheme.type.smMedium,
                            color = colors.foreground(0.9f),
                            maxLines = 1,
                            overflow = TextOverflow.Ellipsis,
                            modifier = Modifier.weight(1f, fill = false),
                        )
                        if (isAI) AIBadge() else PersonVerifiedBadge()
                    }
                    // Selection mark for the voice the book plays in.
                    if (isSelected) {
                        KitIcon("checkmark", size = 16.dp, tint = colors.foreground)
                    }
                }
                AnimatedContent(
                    isPlaying,
                    transitionSpec = { fadeIn(tween(200)) togetherWith fadeOut(tween(150)) },
                    label = "rowDetail",
                ) { playing ->
                    if (playing) {
                        NarratorWaveform(Modifier.height(16.dp).fillMaxWidth())
                    } else {
                        Row(horizontalArrangement = Arrangement.spacedBy(Spacing.xxs)) {
                            Text("${compactCount(narrator.followers)} Followers", style = AppTheme.type.xs, color = colors.foreground(0.6f))
                            Text("•", style = AppTheme.type.xs, color = colors.foreground(0.5f))
                            Text(if (titles == 1) "1 Title" else "$titles Titles", style = AppTheme.type.xs, color = colors.foreground(0.6f))
                        }
                    }
                }
            }
        }
        HorizontalDivider(
            Modifier
                .align(Alignment.BottomStart)
                .padding(start = 80.dp),
            thickness = 0.5.dp,
            color = colors.border,
        )
    }
}

@Composable
private fun SampleAvatar(narrator: Narrator, isPlaying: Boolean, modifier: Modifier = Modifier) {
    val progress by animateFloatAsState(
        targetValue = if (isPlaying) 1f else 0f,
        animationSpec = if (isPlaying) tween(SAMPLE_MILLIS, easing = LinearEasing) else tween(200),
        label = "sample",
    )
    Box(modifier.size(68.dp), contentAlignment = Alignment.Center) {
        Avatar(image = narrator.avatarImage, symbol = narrator.avatarSymbol, size = 64.dp, seed = narrator.name)
        if (isPlaying) {
            Box(
                Modifier
                    .size(64.dp)
                    .background(Color.Black.copy(alpha = 0.35f), CircleShape),
                contentAlignment = Alignment.Center,
            ) {
                KitIcon("icon-pause", size = 18.dp, tint = Color.White)
            }
        }
        if (progress > 0f) {
            CircularProgressIndicator(
                progress = { progress },
                modifier = Modifier.size(68.dp),
                color = AppTheme.colors.destructive,
                strokeWidth = 3.dp,
                trackColor = Color.Transparent,
                strokeCap = StrokeCap.Round,
                gapSize = 0.dp,
            )
        }
    }
}

/** Small animated bar waveform shown while a sample "plays". */
@Composable
private fun NarratorWaveform(modifier: Modifier = Modifier) {
    val color = AppTheme.colors.foreground(0.8f)
    val reduce = reduceMotion()
    val transition = rememberInfiniteTransition(label = "wave")
    val t by transition.animateFloat(
        initialValue = 0f,
        targetValue = 1000f,
        animationSpec = infiniteRepeatable(tween(1_000_000, easing = LinearEasing)),
        label = "t",
    )
    Canvas(modifier) {
        val barWidth = 3.dp.toPx()
        val gap = 3.dp.toPx()
        for (index in 0 until 24) {
            val wave = if (reduce) 0.5 else (sin(t * 6 + index * 0.7) + sin(t * 3.3 + index * 1.9) + 2) / 4
            val h = (4 + 14 * wave).dp.toPx().coerceAtMost(size.height)
            val x = index * (barWidth + gap)
            drawRoundRect(
                color = color,
                topLeft = Offset(x, (size.height - h) / 2),
                size = Size(barWidth, h),
                cornerRadius = CornerRadius(barWidth / 2),
            )
        }
    }
}

@Composable
private fun AIBadge() {
    Row(
        Modifier
            .height(24.dp)
            .background(hexColor("#4C2A9A"), CircleShape)
            .border(1.dp, hexColor("#7C5CE0").copy(alpha = 0.5f), CircleShape)
            .padding(horizontal = Spacing.xs),
        verticalAlignment = Alignment.CenterVertically,
        horizontalArrangement = Arrangement.spacedBy(Spacing.xxs),
    ) {
        KitIcon("icon-sparkles", size = 14.dp, tint = Color.White)
        Text("AI", style = AppTheme.type.xsMedium, color = Color.White)
    }
}
