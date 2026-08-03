package com.example.audiobook.feature.reviews

import androidx.compose.animation.core.Animatable
import androidx.compose.animation.core.Spring
import androidx.compose.animation.core.spring
import androidx.compose.foundation.gestures.awaitEachGesture
import androidx.compose.foundation.gestures.awaitFirstDown
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.size
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.mutableStateListOf
import androidx.compose.runtime.mutableStateMapOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.rememberCoroutineScope
import androidx.compose.runtime.snapshots.SnapshotStateList
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clipToBounds
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.graphicsLayer
import androidx.compose.ui.hapticfeedback.HapticFeedbackType
import androidx.compose.ui.input.pointer.pointerInput
import androidx.compose.ui.layout.layout
import androidx.compose.ui.platform.LocalDensity
import androidx.compose.ui.platform.LocalHapticFeedback
import androidx.compose.ui.unit.Dp
import androidx.compose.ui.unit.dp
import com.example.audiobook.core.Review
import com.example.audiobook.designsystem.AppTheme
import com.example.audiobook.designsystem.KitIcon
import com.example.audiobook.designsystem.components.Avatar
import java.util.Locale
import kotlin.math.roundToInt
import kotlinx.coroutines.delay
import kotlinx.coroutines.launch

/** Reviews written in this session, newest first, per book (mock: kept in memory only). */
object SubmittedReviews {
    private val byBook = mutableStateMapOf<String, SnapshotStateList<Review>>()

    fun forBook(bookId: String): List<Review> = byBook[bookId] ?: emptyList()

    fun add(review: Review) {
        byBook.getOrPut(review.bookId) { mutableStateListOf() }.add(0, review)
    }
}

/** Compact count with a lowercase suffix: 24_100 → "24.1k". */
fun compactCount(value: Int): String {
    if (value < 1000) return value.toString()
    val thousands = Math.round(value / 100.0) / 10.0
    val text = if (thousands % 1.0 == 0.0) thousands.toInt().toString() else String.format(Locale.US, "%.1f", thousands)
    return text + "k"
}

/** One decimal: 4.6. */
fun oneDecimal(value: Double): String = String.format(Locale.US, "%.1f", value)

/**
 * Interactive 1–5 star input. Tap or drag across the stars to set a score;
 * each newly selected star pops. Touches are observed without taking focus,
 * so an open keyboard stays up while rating.
 */
@Composable
fun StarRatingInput(
    rating: Int,
    onRatingChange: (Int) -> Unit,
    modifier: Modifier = Modifier,
    size: Dp = 40.dp,
    spacing: Dp = 12.dp,
    filledColor: Color = AppTheme.colors.warning,
    emptyColor: Color = AppTheme.colors.foreground(0.25f),
) {
    val haptics = LocalHapticFeedback.current
    val scope = rememberCoroutineScope()
    val pops = remember { List(5) { Animatable(0f) } }
    val entrance = remember { List(5) { Animatable(0.4f) } }
    LaunchedEffect(Unit) {
        entrance.forEachIndexed { i, a ->
            launch {
                delay(60L * (i + 1))
                a.animateTo(1f, spring(dampingRatio = 0.55f, stiffness = Spring.StiffnessMediumLow))
            }
        }
    }
    val pitchPx = with(LocalDensity.current) { (size + spacing).toPx() }
    val currentRating = androidx.compose.runtime.rememberUpdatedState(rating)
    val currentChange = androidx.compose.runtime.rememberUpdatedState(onRatingChange)

    fun select(x: Float) {
        val index = ((x / pitchPx).toInt() + 1).coerceIn(1, 5)
        if (index == currentRating.value) return
        currentChange.value(index)
        haptics.performHapticFeedback(HapticFeedbackType.SegmentTick)
        scope.launch {
            pops[index - 1].snapTo(0f)
            pops[index - 1].animateTo(1f, spring(dampingRatio = 0.5f, stiffness = Spring.StiffnessMedium))
            delay(180)
            pops[index - 1].animateTo(0f, spring(dampingRatio = 0.7f, stiffness = Spring.StiffnessMediumLow))
        }
    }

    Row(
        modifier.pointerInput(pitchPx) {
            awaitEachGesture {
                val down = awaitFirstDown(requireUnconsumed = false)
                select(down.position.x)
                while (true) {
                    val event = awaitPointerEvent()
                    val change = event.changes.firstOrNull { it.id == down.id } ?: break
                    if (!change.pressed) break
                    select(change.position.x)
                    change.consume()
                }
            }
        },
        horizontalArrangement = Arrangement.spacedBy(spacing),
    ) {
        for (index in 1..5) {
            val filled = index <= rating
            Box(
                Modifier
                    .size(size)
                    .graphicsLayer {
                        val pop = pops[index - 1].value
                        val s = entrance[index - 1].value * (1f + 0.4f * pop)
                        scaleX = s; scaleY = s
                        rotationZ = -14f * pop
                        alpha = ((entrance[index - 1].value - 0.4f) / 0.6f).coerceIn(0f, 1f)
                    },
                contentAlignment = Alignment.Center,
            ) {
                KitIcon(if (filled) "icon-star-filled" else "icon-star", size = size * 0.6f, tint = if (filled) filledColor else emptyColor)
            }
        }
    }
}

/** Read-only row of stars; supports a trailing half star. Empty positions are left out. */
@Composable
fun StarRatingDisplay(
    rating: Double,
    modifier: Modifier = Modifier,
    size: Dp = 14.dp,
    spacing: Dp = 2.dp,
    color: Color = AppTheme.colors.foreground,
) {
    Row(modifier, horizontalArrangement = Arrangement.spacedBy(spacing)) {
        for (index in 1..5) {
            val value = rating - (index - 1)
            if (value >= 0.75) {
                KitIcon("icon-star-filled", size = size, tint = color)
            } else if (value >= 0.25) {
                Box(Modifier.size(size)) {
                    KitIcon("icon-star", size = size, tint = color)
                    Box(
                        Modifier
                            .clipToBounds()
                            .layout { measurable, constraints ->
                                val placeable = measurable.measure(constraints)
                                layout((placeable.width / 2f).roundToInt(), placeable.height) { placeable.place(0, 0) }
                            },
                    ) {
                        KitIcon("icon-star-filled", size = size, tint = color)
                    }
                }
            }
        }
    }
}

private val reviewerImages = (1..5).map { "avatar-person-0$it" }

/** Circular reviewer avatar with a photo picked from the name, so each user keeps a stable look. */
@Composable
fun ReviewAvatar(name: String, size: Dp = 44.dp) {
    val seed = name.sumOf { it.code }
    Avatar(image = reviewerImages[seed % reviewerImages.size], size = size)
}

/** Verified seal: badge in the text color with a check in the background color. */
@Composable
fun PersonVerifiedBadge(size: Dp = 18.dp) {
    Box(Modifier.size(size), contentAlignment = Alignment.Center) {
        KitIcon("icon-badge-check", size = size, tint = AppTheme.colors.foreground)
        KitIcon("icon-check", size = size * 0.5f, tint = AppTheme.colors.background)
    }
}
