package com.example.audiobook.feature.personalization

import androidx.activity.compose.BackHandler
import androidx.compose.animation.AnimatedContent
import androidx.compose.animation.AnimatedVisibility
import androidx.compose.animation.animateColorAsState
import androidx.compose.animation.core.animateDpAsState
import androidx.compose.animation.core.spring
import androidx.compose.animation.core.tween
import androidx.compose.animation.fadeIn
import androidx.compose.animation.fadeOut
import androidx.compose.animation.scaleIn
import androidx.compose.animation.scaleOut
import androidx.compose.animation.slideInHorizontally
import androidx.compose.animation.togetherWith
import androidx.compose.foundation.background
import androidx.compose.foundation.gestures.detectHorizontalDragGestures
import androidx.compose.foundation.isSystemInDarkTheme
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.WindowInsets
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.navigationBars
import androidx.compose.foundation.layout.offset
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.statusBars
import androidx.compose.foundation.layout.windowInsetsPadding
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableIntStateOf
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.saveable.rememberSaveable
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.hapticfeedback.HapticFeedbackType
import androidx.compose.ui.input.pointer.pointerInput
import androidx.compose.ui.platform.LocalDensity
import androidx.compose.ui.platform.LocalHapticFeedback
import androidx.compose.ui.text.TextStyle
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import com.example.audiobook.core.AppServices
import com.example.audiobook.designsystem.AppTheme
import com.example.audiobook.designsystem.Appearance
import com.example.audiobook.designsystem.AudiobookTheme
import com.example.audiobook.designsystem.Spacing
import com.example.audiobook.designsystem.appear
import com.example.audiobook.designsystem.floating
import com.example.audiobook.designsystem.glass
import com.example.audiobook.designsystem.hexColor
import com.example.audiobook.designsystem.pressable

private const val STEP_COUNT = 4

private val titles = listOf(
    "Pick your favorite genres", "How do you enjoy your books?", "Set Your Goal", "Make it yours",
)
private val subtitles = listOf(
    "Tell us what you like so we can recommend the perfect stories for you.",
    "We'll tailor your experience to match your habits.",
    "Select your theme and reading style.",
    "Select your theme and reading style.",
)

/**
 * Four-step personalization flow (genres, habits, goal, appearance) with a
 * shared title, four-segment stepper and primary button, anchored to the
 * bottom edge. Picked genres float above the panel in glass bubbles.
 *
 * Answers live in a local [PersonalizationDraft]; the chosen theme is applied
 * to the app when the flow finishes. Swipe from the left edge or press back
 * to return to the previous step.
 */
@Composable
fun PersonalizationFlowScreen(onFinish: () -> Unit) {
    val systemDark = isSystemInDarkTheme()
    val appDark = AppTheme.colors.isDark
    var draft by remember {
        mutableStateOf(PersonalizationDraft(theme = if (appDark) DraftTheme.Dark else DraftTheme.Light))
    }
    var themeChosen by rememberSaveable { mutableStateOf(false) }
    var step by rememberSaveable { mutableIntStateOf(0) }
    var forward by remember { mutableStateOf(true) }
    val haptics = LocalHapticFeedback.current

    fun next() {
        if (step >= STEP_COUNT - 1) {
            if (themeChosen) {
                AppServices.settings.updateAppearance(
                    when (draft.theme) {
                        DraftTheme.Dark -> Appearance.Dark
                        DraftTheme.Light -> Appearance.Light
                        DraftTheme.System -> Appearance.System
                    }
                )
            }
            onFinish()
            return
        }
        forward = true
        step += 1
        haptics.performHapticFeedback(HapticFeedbackType.SegmentTick)
    }

    fun back() {
        if (step == 0) return
        forward = false
        step -= 1
        haptics.performHapticFeedback(HapticFeedbackType.SegmentTick)
    }

    BackHandler(enabled = step > 0) { back() }

    val dark = if (!themeChosen) appDark else when (draft.theme) {
        DraftTheme.Dark -> true
        DraftTheme.Light -> false
        DraftTheme.System -> systemDark
    }

    AudiobookTheme(darkTheme = dark) {
        val colors = AppTheme.colors
        val background by animateColorAsState(colors.background, tween(320), label = "bg")
        val edge = with(LocalDensity.current) { 28.dp.toPx() }
        val swipe = with(LocalDensity.current) { 80.dp.toPx() }
        val slidePx = with(LocalDensity.current) { 24.dp.toPx() }
        Column(
            Modifier
                .fillMaxSize()
                .background(background)
                .pointerInput(Unit) {
                    var startX = 0f
                    var total = 0f
                    detectHorizontalDragGestures(
                        onDragStart = { startX = it.x; total = 0f },
                        onDragEnd = { if (startX < edge && total > swipe) back() },
                    ) { _, amount -> total += amount }
                },
        ) {
            GenreBubbles(
                genres = if (step == 0) draft.selectedGenres else emptyList(),
                modifier = Modifier
                    .weight(1f)
                    .fillMaxWidth()
                    .windowInsetsPadding(WindowInsets.statusBars),
            )
            Column(
                Modifier
                    .fillMaxWidth()
                    .windowInsetsPadding(WindowInsets.navigationBars)
                    .padding(horizontal = Spacing.md)
                    .padding(top = 24.dp, bottom = Spacing.md)
                    .appear(50, offset = 24.dp),
            ) {
                Header(step)
                val gap = if (step == 0) 40.dp else 32.dp
                AnimatedContent(
                    targetState = step,
                    transitionSpec = {
                        val dir = if (forward) 1 else -1
                        (fadeIn(tween(380)) + slideInHorizontally(tween(380)) { (slidePx * dir).toInt() }) togetherWith
                            fadeOut(tween(200))
                    },
                    label = "personalization-step",
                    modifier = Modifier.padding(top = gap),
                ) { current ->
                    when (current) {
                        0 -> GenresStep(draft) { draft = it }
                        1 -> HabitsStep(draft) { draft = it }
                        2 -> GoalStep(draft) { draft = it }
                        else -> AppearanceStep(draft) {
                            if (it.theme != draft.theme) themeChosen = true
                            draft = it
                        }
                    }
                }
                PrimaryAction(
                    title = if (step == 2) "Set Goal" else "Next",
                    modifier = Modifier.padding(top = gap),
                    onClick = ::next,
                )
            }
        }
    }
}

@Composable
private fun Header(step: Int) {
    val colors = AppTheme.colors
    Column(verticalArrangement = Arrangement.spacedBy(20.dp)) {
        AnimatedContent(
            targetState = step,
            transitionSpec = { fadeIn(tween(320)) togetherWith fadeOut(tween(200)) },
            label = "personalization-title",
        ) { current ->
            Column(Modifier.fillMaxWidth(), verticalArrangement = Arrangement.spacedBy(Spacing.sm)) {
                Text(titles[current], style = TextStyle(fontSize = 20.sp, fontWeight = FontWeight.Medium), color = colors.foreground)
                Text(subtitles[current], style = TextStyle(fontSize = 14.sp, lineHeight = 19.5.sp), color = colors.foreground(0.7f))
            }
        }
        Row(horizontalArrangement = Arrangement.spacedBy(Spacing.sm)) {
            repeat(STEP_COUNT) { index ->
                val fill by animateColorAsState(
                    colors.foreground(if (index <= step) 0.9f else 0.2f),
                    tween(380),
                    label = "stepper",
                )
                Box(Modifier.weight(1f).height(4.dp).background(fill, CircleShape))
            }
        }
    }
}

/** 48 dp capsule button used by every step. */
@Composable
private fun PrimaryAction(title: String, modifier: Modifier = Modifier, onClick: () -> Unit) {
    val colors = AppTheme.colors
    Box(
        modifier
            .fillMaxWidth()
            .height(48.dp)
            .pressable(onClick = onClick)
            .background(colors.primary, CircleShape),
        contentAlignment = Alignment.Center,
    ) {
        Text(title, style = TextStyle(fontSize = 14.sp, fontWeight = FontWeight.Medium), color = colors.primaryForeground)
    }
}

// region Genre bubbles

private data class BubbleSlot(val x: Float, val y: Float, val size: Float)

private val bubbleSlots = listOf(
    BubbleSlot(0f, 8f, 104f), BubbleSlot(-104f, -40f, 72f), BubbleSlot(100f, -52f, 76f), BubbleSlot(-118f, 70f, 60f),
    BubbleSlot(112f, 62f, 64f), BubbleSlot(-30f, -96f, 58f), BubbleSlot(46f, 104f, 56f),
)

private val bubbleTints = listOf("#8B5CF6", "#0EA5E9", "#F59E0B", "#EC4899", "#10B981", "#EF4444", "#6366F1")
    .map { hexColor(it) }

private val popSpring = spring<Float>(dampingRatio = 0.55f, stiffness = 195f)

/**
 * Floating glass bubbles for the genres picked on the first step. A bubble
 * pops in when a chip is selected and out when it is deselected.
 */
@Composable
private fun GenreBubbles(genres: List<String>, modifier: Modifier = Modifier) {
    val shown = genres.take(bubbleSlots.size)
    val density = LocalDensity.current
    Box(modifier, contentAlignment = Alignment.Center) {
        allGenres.forEach { genre ->
            val index = shown.indexOf(genre.name)
            var lastIndex by remember { mutableIntStateOf(0) }
            if (index >= 0) lastIndex = index
            val slot = bubbleSlots[lastIndex]
            val x by animateDpAsState(slot.x.dp, spring(0.78f, 130f), label = "bubble-x")
            val y by animateDpAsState(slot.y.dp, spring(0.78f, 130f), label = "bubble-y")
            val size by animateDpAsState(slot.size.dp, spring(0.78f, 130f), label = "bubble-size")
            val isOverflow = lastIndex == bubbleSlots.lastIndex && genres.size > bubbleSlots.size
            AnimatedVisibility(
                visible = index >= 0,
                enter = scaleIn(popSpring, initialScale = 0.3f) + fadeIn(),
                exit = scaleOut(targetScale = 0.3f) + fadeOut(),
                modifier = Modifier.offset(x, y),
            ) {
                Box(
                    Modifier
                        .floating(6.dp, 3f, periodMillis = 4000 + lastIndex * 600, phase = lastIndex * 0.37f)
                        .size(size)
                        .glass(CircleShape, tint = bubbleTints[lastIndex % bubbleTints.size]),
                    contentAlignment = Alignment.Center,
                ) {
                    if (isOverflow) {
                        Text(
                            "+${genres.size - lastIndex}",
                            style = TextStyle(
                                fontSize = with(density) { (size * 0.3f).toSp() },
                                fontWeight = FontWeight.SemiBold,
                            ),
                            color = AppTheme.colors.foreground,
                        )
                    } else {
                        Text(genre.emoji, style = TextStyle(fontSize = with(density) { (size * 0.44f).toSp() }))
                    }
                }
            }
        }
    }
}

// endregion
