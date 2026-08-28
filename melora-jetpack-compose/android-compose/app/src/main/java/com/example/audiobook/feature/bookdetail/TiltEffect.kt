package com.example.audiobook.feature.bookdetail

import androidx.compose.animation.core.Animatable
import androidx.compose.animation.core.FastOutSlowInEasing
import androidx.compose.animation.core.Spring
import androidx.compose.animation.core.spring
import androidx.compose.animation.core.tween
import androidx.compose.foundation.gestures.awaitEachGesture
import androidx.compose.foundation.gestures.awaitFirstDown
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.remember
import androidx.compose.runtime.rememberCoroutineScope
import androidx.compose.ui.Modifier
import androidx.compose.ui.composed
import androidx.compose.ui.draw.clip
import androidx.compose.ui.draw.drawWithContent
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.graphics.BlendMode
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.graphicsLayer
import androidx.compose.ui.input.pointer.PointerEventPass
import androidx.compose.ui.input.pointer.pointerInput
import androidx.compose.ui.unit.Dp
import com.example.audiobook.designsystem.reduceMotion
import kotlinx.coroutines.delay
import kotlinx.coroutines.launch

/**
 * Gentle 3D "holo card" feel: on appear the view rises in, sways once while a
 * glossy glare sweeps across it, then settles. While touched, the touched
 * point lifts toward the viewer and the glare follows the finger. Touches are
 * observed without being consumed, so a surrounding scroll keeps working.
 */
internal fun Modifier.tiltEffect(maxAngle: Float = 12f, cornerRadius: Dp): Modifier = composed {
    if (reduceMotion()) return@composed this
    val scope = rememberCoroutineScope()
    val x = remember { Animatable(0.7f) }
    val y = remember { Animatable(-0.5f) }
    val lift = remember { Animatable(0f) }
    val appear = remember { Animatable(0f) }

    LaunchedEffect(Unit) {
        launch { delay(50); appear.animateTo(1f, spring(dampingRatio = 0.7f, stiffness = Spring.StiffnessLow)) }
        delay(200)
        launch { x.animateTo(-0.45f, tween(1200, easing = FastOutSlowInEasing)) }
        y.animateTo(0.3f, tween(1200, easing = FastOutSlowInEasing))
        launch { x.animateTo(0f, spring(dampingRatio = 0.65f, stiffness = Spring.StiffnessVeryLow)) }
        y.animateTo(0f, spring(dampingRatio = 0.65f, stiffness = Spring.StiffnessVeryLow))
    }

    val follow = spring<Float>(dampingRatio = 0.7f, stiffness = Spring.StiffnessMedium)
    val release = spring<Float>(dampingRatio = 0.6f, stiffness = Spring.StiffnessLow)

    this
        .graphicsLayer {
            val a = appear.value
            val s = (0.86f + 0.14f * a) * (1f + 0.04f * lift.value)
            scaleX = s; scaleY = s
            alpha = a.coerceIn(0f, 1f)
            rotationX = -y.value * maxAngle + 18f * (1f - a)
            rotationY = x.value * maxAngle
            cameraDistance = 6f * density * 72f
        }
        .pointerInput(Unit) {
            awaitEachGesture {
                val down = awaitFirstDown(requireUnconsumed = false)
                fun track(p: Offset) {
                    val nx = (p.x / size.width * 2 - 1).coerceIn(-1f, 1f)
                    val ny = (p.y / size.height * 2 - 1).coerceIn(-1f, 1f)
                    scope.launch { x.animateTo(nx, follow) }
                    scope.launch { y.animateTo(ny, follow) }
                }
                scope.launch { lift.animateTo(1f, follow) }
                track(down.position)
                while (true) {
                    // Final pass: stop following once the surrounding scroll takes the gesture.
                    val event = awaitPointerEvent(PointerEventPass.Final)
                    val change = event.changes.firstOrNull { it.id == down.id } ?: break
                    if (!change.pressed || change.isConsumed) break
                    track(change.position)
                }
                scope.launch { x.animateTo(0f, release) }
                scope.launch { y.animateTo(0f, release) }
                scope.launch { lift.animateTo(0f, release) }
            }
        }
        .clip(RoundedCornerShape(cornerRadius))
        .drawWithContent {
            drawContent()
            // Specular highlight that sits opposite the tilt, like light on glass.
            val px = x.value
            val py = y.value
            val start = Offset((0.5f - px * 0.6f - 0.4f) * size.width, (0.5f - py * 0.6f - 0.4f) * size.height)
            val end = Offset((0.5f - px * 0.6f + 0.6f) * size.width, (0.5f - py * 0.6f + 0.6f) * size.height)
            drawRect(
                Brush.linearGradient(
                    0f to Color.White.copy(alpha = 0f),
                    0.45f to Color.White.copy(alpha = 0.28f),
                    0.6f to Color.White.copy(alpha = 0.05f),
                    1f to Color.White.copy(alpha = 0f),
                    start = start,
                    end = end,
                ),
                blendMode = BlendMode.Plus,
            )
        }
}
