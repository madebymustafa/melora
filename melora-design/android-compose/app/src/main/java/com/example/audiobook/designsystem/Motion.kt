package com.example.audiobook.designsystem

import android.provider.Settings
import androidx.compose.animation.core.Animatable
import androidx.compose.animation.core.FastOutSlowInEasing
import androidx.compose.animation.core.RepeatMode
import androidx.compose.animation.core.Spring
import androidx.compose.animation.core.animateFloat
import androidx.compose.animation.core.animateFloatAsState
import androidx.compose.animation.core.infiniteRepeatable
import androidx.compose.animation.core.rememberInfiniteTransition
import androidx.compose.animation.core.spring
import androidx.compose.animation.core.tween
import androidx.compose.foundation.clickable
import androidx.compose.foundation.interaction.MutableInteractionSource
import androidx.compose.foundation.interaction.collectIsPressedAsState
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.remember
import androidx.compose.ui.Modifier
import androidx.compose.ui.composed
import androidx.compose.ui.graphics.graphicsLayer
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.platform.LocalDensity
import androidx.compose.ui.semantics.Role
import androidx.compose.ui.unit.Dp
import androidx.compose.ui.unit.dp
import kotlinx.coroutines.delay
import kotlinx.coroutines.launch

// Motion presets
//
// All animation goes through these presets so timing feels consistent and can
// be tuned in one place. Entrances are calm (short fade + small rise). Every
// preset respects the system "Remove animations" setting.

object Motion {
    /** Delay between staggered elements, in milliseconds. */
    const val STAGGER = 60
    /** Calm duration for fades and page changes. */
    const val SMOOTH = 320
}

/** True when the user turned off animations (Settings → Accessibility → Remove animations). */
@Composable
fun reduceMotion(): Boolean {
    val context = LocalContext.current
    return remember {
        Settings.Global.getFloat(context.contentResolver, Settings.Global.ANIMATOR_DURATION_SCALE, 1f) == 0f
    }
}

/**
 * Entrance animation: the element fades in and rises a few points into place.
 * Stagger elements with increasing [delayMillis].
 */
fun Modifier.appear(delayMillis: Int = 0, offset: Dp = 10.dp): Modifier = composed {
    val reduce = reduceMotion()
    val alpha = remember { Animatable(0f) }
    val rise = remember { Animatable(if (reduce) 0f else 1f) }
    val offsetPx = with(LocalDensity.current) { offset.toPx() }
    LaunchedEffect(Unit) {
        delay(delayMillis.toLong())
        launch { alpha.animateTo(1f, tween(Motion.SMOOTH, easing = FastOutSlowInEasing)) }
        rise.animateTo(0f, tween(Motion.SMOOTH + 80, easing = FastOutSlowInEasing))
    }
    graphicsLayer {
        this.alpha = alpha.value
        translationY = rise.value * offsetPx
    }
}

/** Gentle continuous bobbing for decorative elements. */
fun Modifier.floating(amplitude: Dp = 6.dp, rotation: Float = 4f, periodMillis: Int = 4000, phase: Float = 0f): Modifier = composed {
    if (reduceMotion()) return@composed this
    val transition = rememberInfiniteTransition(label = "floating")
    val t by transition.animateFloat(
        initialValue = -1f, targetValue = 1f,
        animationSpec = infiniteRepeatable(
            tween(periodMillis / 2, delayMillis = ((phase % 1f) * periodMillis / 2).toInt(), easing = FastOutSlowInEasing),
            RepeatMode.Reverse,
        ),
        label = "t",
    )
    val px = with(LocalDensity.current) { amplitude.toPx() }
    graphicsLayer {
        translationX = t * px * 0.4f
        translationY = -t * px
        rotationZ = t * rotation
    }
}

/** Slow, barely noticeable scale pulse that keeps a hero element alive. */
fun Modifier.breathing(amount: Float = 0.02f, periodMillis: Int = 4000): Modifier = composed {
    if (reduceMotion()) return@composed this
    val transition = rememberInfiniteTransition(label = "breathing")
    val s by transition.animateFloat(
        1f, 1f + amount,
        infiniteRepeatable(tween(periodMillis / 2, easing = FastOutSlowInEasing), RepeatMode.Reverse),
        label = "s",
    )
    graphicsLayer { scaleX = s; scaleY = s }
}

/**
 * Clickable that shrinks and dims slightly while pressed (no ripple), the
 * kit's standard feedback for cards and custom buttons.
 */
fun Modifier.pressable(
    enabled: Boolean = true,
    role: Role? = Role.Button,
    onClick: () -> Unit,
): Modifier = composed {
    val source = remember { MutableInteractionSource() }
    val pressed by source.collectIsPressedAsState()
    val scale by animateFloatAsState(
        if (pressed) 0.96f else 1f,
        spring(dampingRatio = 0.7f, stiffness = Spring.StiffnessMedium),
        label = "press",
    )
    graphicsLayer {
        scaleX = scale; scaleY = scale
        alpha = if (pressed) 0.85f else 1f
    }.clickable(interactionSource = source, indication = null, enabled = enabled, role = role, onClick = onClick)
}
