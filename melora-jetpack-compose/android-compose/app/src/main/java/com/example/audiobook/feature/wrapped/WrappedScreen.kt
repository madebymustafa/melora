package com.example.audiobook.feature.wrapped

import com.example.audiobook.designsystem.components.ImmersiveSystemBars
import android.app.Activity
import android.content.Context
import android.content.ContextWrapper
import androidx.compose.animation.animateColorAsState
import androidx.compose.animation.core.Animatable
import androidx.compose.animation.core.LinearEasing
import androidx.compose.animation.core.animate
import androidx.compose.animation.core.animateFloatAsState
import androidx.compose.animation.core.tween
import androidx.compose.foundation.background
import androidx.compose.foundation.gestures.awaitEachGesture
import androidx.compose.foundation.gestures.awaitFirstDown
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.WindowInsets
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.displayCutout
import androidx.compose.foundation.layout.windowInsetsPadding
import androidx.compose.foundation.pager.HorizontalPager
import androidx.compose.foundation.pager.rememberPagerState
import androidx.compose.material3.LinearProgressIndicator
import androidx.compose.runtime.Composable
import androidx.compose.runtime.DisposableEffect
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableFloatStateOf
import androidx.compose.runtime.mutableIntStateOf
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.rememberCoroutineScope
import androidx.compose.runtime.rememberUpdatedState
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.drawWithContent
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.StrokeCap
import androidx.compose.ui.graphics.TransformOrigin
import androidx.compose.ui.graphics.graphicsLayer
import androidx.compose.ui.hapticfeedback.HapticFeedbackType
import androidx.compose.ui.input.pointer.pointerInput
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.platform.LocalHapticFeedback
import androidx.compose.ui.platform.LocalView
import androidx.compose.ui.semantics.contentDescription
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.unit.dp
import androidx.core.view.WindowCompat
import androidx.lifecycle.Lifecycle
import androidx.lifecycle.LifecycleEventObserver
import androidx.lifecycle.compose.LocalLifecycleOwner
import com.example.audiobook.core.AppServices
import com.example.audiobook.designsystem.AudiobookTheme
import com.example.audiobook.designsystem.KitIcon
import com.example.audiobook.designsystem.Spacing
import com.example.audiobook.designsystem.components.Avatar
import com.example.audiobook.designsystem.hexColor
import com.example.audiobook.designsystem.pressable
import com.example.audiobook.designsystem.reduceMotion
import kotlinx.coroutines.delay
import kotlinx.coroutines.launch
import kotlin.math.abs

private const val SLIDE_MILLIS = 6000
private const val HOLD_DELAY_MILLIS = 220L

/**
 * "Year in listening" story.
 *
 * Tap the right or left side to move between slides, press and hold to pause,
 * swipe sideways to turn the cube, and swipe down (or tap close) to dismiss.
 */
@Composable
fun WrappedScreen(onClose: () -> Unit) {
    // The story palettes are always dark, so keep the system bars and glass in dark style.
    AudiobookTheme(darkTheme = true) {
        ImmersiveSystemBars()
        WrappedStory(onClose)
    }
}

@Composable
private fun WrappedStory(onClose: () -> Unit) {
    val context = LocalContext.current
    val repo = AppServices.repository
    val player = AppServices.player
    val stats = remember { WrappedStats(repo) }
    val slides = WrappedSlide.entries
    val pager = rememberPagerState { slides.size }
    val scope = rememberCoroutineScope()
    val haptics = LocalHapticFeedback.current
    val reduce = reduceMotion()
    val close by rememberUpdatedState(onClose)

    var holding by remember { mutableStateOf(false) }
    var showShare by remember { mutableStateOf(false) }
    var dragY by remember { mutableFloatStateOf(0f) }
    val progress = remember { Animatable(0f) }
    var progressPage by remember { mutableIntStateOf(-1) }
    var restart by remember { mutableIntStateOf(0) }
    val page = pager.currentPage

    // Music: starts with the story, pauses while held or in the background, stops on close.
    val music = remember { WrappedMusic(context.applicationContext) }
    DisposableEffect(Unit) {
        if (player.isPlaying) player.pause()
        music.start()
        onDispose { music.stop() }
    }
    LaunchedEffect(holding) { music.setPaused(holding) }
    val lifecycle = LocalLifecycleOwner.current.lifecycle
    DisposableEffect(lifecycle) {
        val observer = LifecycleEventObserver { _, event ->
            when (event) {
                Lifecycle.Event.ON_STOP -> music.setPaused(true)
                Lifecycle.Event.ON_START -> music.setPaused(holding)
                else -> Unit
            }
        }
        lifecycle.addObserver(observer)
        onDispose { lifecycle.removeObserver(observer) }
    }

    fun go(target: Int) {
        val current = pager.currentPage
        when {
            // Past the last slide: the story is over, offer to share it.
            target >= slides.size -> showShare = true
            target.coerceAtLeast(0) == current -> {
                progressPage = -1
                restart++
            }
            else -> scope.launch {
                val clamped = target.coerceIn(0, slides.lastIndex)
                if (abs(clamped - current) > 1) pager.scrollToPage(clamped)
                else pager.animateScrollToPage(clamped, animationSpec = tween(if (reduce) 250 else 500))
            }
        }
    }

    // Story clock: fills the current bar, then turns to the next slide.
    LaunchedEffect(page, holding, showShare, pager.isScrollInProgress, restart) {
        if (progressPage != page) {
            progress.snapTo(0f)
            progressPage = page
        }
        if (holding || showShare || pager.isScrollInProgress) return@LaunchedEffect
        val remaining = ((1f - progress.value) * SLIDE_MILLIS).toInt()
        progress.animateTo(1f, tween(remaining, easing = LinearEasing))
        go(page + 1)
    }

    var lastPage by remember { mutableIntStateOf(page) }
    LaunchedEffect(page) {
        if (page != lastPage) haptics.performHapticFeedback(HapticFeedbackType.SegmentTick)
        lastPage = page
    }

    Box(
        Modifier
            .fillMaxSize()
            .background(hexColor("#0A0A0A"))
            .graphicsLayer { translationY = dragY }
            .pointerInput(Unit) {
                val slop = viewConfiguration.touchSlop
                awaitEachGesture {
                    val down = awaitFirstDown(requireUnconsumed = false)
                    val holdJob = scope.launch {
                        delay(HOLD_DELAY_MILLIS)
                        holding = true
                    }
                    var moved = false
                    var dragging = false
                    var tapped = false
                    while (true) {
                        val event = awaitPointerEvent()
                        val change = event.changes.firstOrNull { it.id == down.id } ?: break
                        val delta = change.position - down.position
                        if (!moved && delta.getDistance() > slop) {
                            moved = true
                            if (!holding) holdJob.cancel()
                        }
                        if (!dragging && moved && !change.isConsumed && delta.y > abs(delta.x)) dragging = true
                        if (dragging) {
                            dragY = delta.y.coerceAtLeast(0f)
                            change.consume()
                        }
                        if (!change.pressed) {
                            tapped = !moved && !change.isConsumed
                            break
                        }
                    }
                    holdJob.cancel()
                    val wasHolding = holding
                    holding = false
                    if (dragging && dragY > 120.dp.toPx()) {
                        close()
                    } else if (tapped && !wasHolding) {
                        go(if (down.position.x < size.width * 0.33f) pager.currentPage - 1 else pager.currentPage + 1)
                    }
                    if (dragY != 0f) scope.launch { animate(dragY, 0f) { value, _ -> dragY = value } }
                }
            },
    ) {
        HorizontalPager(
            state = pager,
            modifier = Modifier.fillMaxSize(),
            beyondViewportPageCount = 1,
        ) { index ->
            WrappedSlideView(
                slides[index],
                stats,
                Modifier.cubeFace(
                    position = { (index - pager.currentPage) - pager.currentPageOffsetFraction },
                    rotate = !reduce,
                ),
            )
        }
        StoryChrome(
            slideCount = slides.size,
            page = page,
            progress = { progress.value },
            ink = slides[page].palette.ink,
            holding = holding,
            isMuted = music.isMuted,
            onToggleMute = music::toggleMute,
            onClose = onClose,
        )
    }

    if (showShare) {
        WrappedShareSheet(
            stats = stats,
            onReplay = {
                showShare = false
                go(0)
            },
            onClose = onClose,
        )
    }
}

/**
 * One face of a cube turn. [position] is the face's offset from the front
 * (-1 left, +1 right); each face hinges on the edge it shares with its
 * neighbor, so going forward turns to the face on the right.
 */
private fun Modifier.cubeFace(position: () -> Float, rotate: Boolean): Modifier = this
    .graphicsLayer {
        val p = position().coerceIn(-1f, 1f)
        if (rotate) {
            cameraDistance = 12f * density
            transformOrigin = TransformOrigin(if (p < 0f) 1f else 0f, 0.5f)
            rotationY = 90f * p
        } else {
            alpha = 1f - abs(p)
        }
    }
    .drawWithContent {
        drawContent()
        // Faces turning away darken slightly.
        val p = abs(position().coerceIn(-1f, 1f))
        if (rotate && p > 0f) drawRect(Color.Black.copy(alpha = 0.3f * p))
    }

@Composable
private fun StoryChrome(
    slideCount: Int,
    page: Int,
    progress: () -> Float,
    ink: Color,
    holding: Boolean,
    isMuted: Boolean,
    onToggleMute: () -> Unit,
    onClose: () -> Unit,
) {
    val user = AppServices.repository.user
    val tint by animateColorAsState(ink, tween(300), label = "ink")
    val alpha by animateFloatAsState(if (holding) 0.3f else 1f, tween(200), label = "chrome")
    Column(
        Modifier
            .fillMaxWidth()
            .windowInsetsPadding(WindowInsets.displayCutout)
            .padding(horizontal = Spacing.md)
            .padding(top = Spacing.lg + Spacing.xs)
            .graphicsLayer { this.alpha = alpha },
        verticalArrangement = Arrangement.spacedBy(Spacing.xs),
    ) {
        // One story segment per slide, so the bars always match the slide on screen.
        Row(horizontalArrangement = Arrangement.spacedBy(Spacing.xs)) {
            repeat(slideCount) { segment ->
                LinearProgressIndicator(
                    progress = {
                        when {
                            segment < page -> 1f
                            segment > page -> 0f
                            else -> progress()
                        }
                    },
                    modifier = Modifier.weight(1f).height(2.dp),
                    color = tint,
                    trackColor = tint.copy(alpha = 0.3f),
                    strokeCap = StrokeCap.Round,
                    gapSize = 0.dp,
                    drawStopIndicator = {},
                )
            }
        }
        Row(verticalAlignment = Alignment.CenterVertically) {
            Avatar(user.avatarImage ?: "avatar-person-06", symbol = user.avatarSymbol, size = 24.dp)
            Spacer(Modifier.weight(1f))
            Row(horizontalArrangement = Arrangement.spacedBy(Spacing.lg - Spacing.xxs), verticalAlignment = Alignment.CenterVertically) {
                Box(
                    Modifier
                        .size(24.dp)
                        .pressable(onClick = onToggleMute)
                        .semantics { contentDescription = if (isMuted) "Unmute music" else "Mute music" },
                    contentAlignment = Alignment.Center,
                ) {
                    KitIcon(if (isMuted) "speaker.slash" else "speaker.wave.2", size = 20.dp, tint = tint)
                }
                Box(
                    Modifier
                        .size(24.dp)
                        .pressable(onClick = onClose)
                        .semantics { contentDescription = "Close" },
                    contentAlignment = Alignment.Center,
                ) {
                    KitIcon("xmark", size = 20.dp, tint = tint)
                }
            }
        }
    }
}

/** Light status and navigation bar icons while the story is shown. */
@Composable
private fun LightSystemBarIcons() {
    val view = LocalView.current
    DisposableEffect(view) {
        val window = view.context.findActivity()?.window ?: return@DisposableEffect onDispose {}
        val controller = WindowCompat.getInsetsController(window, view)
        val status = controller.isAppearanceLightStatusBars
        val navigation = controller.isAppearanceLightNavigationBars
        controller.isAppearanceLightStatusBars = false
        controller.isAppearanceLightNavigationBars = false
        onDispose {
            controller.isAppearanceLightStatusBars = status
            controller.isAppearanceLightNavigationBars = navigation
        }
    }
}

private tailrec fun Context.findActivity(): Activity? = when (this) {
    is Activity -> this
    is ContextWrapper -> baseContext.findActivity()
    else -> null
}
