package com.example.audiobook.feature.onboarding

import androidx.compose.animation.core.Animatable
import androidx.compose.animation.core.FastOutSlowInEasing
import androidx.compose.animation.core.Spring
import androidx.compose.animation.core.SpringSpec
import androidx.compose.animation.core.spring
import androidx.compose.animation.core.tween
import androidx.compose.foundation.Image
import androidx.compose.foundation.background
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.BoxScope
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.CompositionLocalProvider
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.remember
import androidx.compose.runtime.rememberUpdatedState
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.BlurredEdgeTreatment
import androidx.compose.ui.draw.alpha
import androidx.compose.ui.draw.blur
import androidx.compose.ui.draw.clip
import androidx.compose.ui.draw.rotate
import androidx.compose.ui.draw.shadow
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.graphicsLayer
import androidx.compose.ui.layout.ContentScale
import androidx.compose.ui.layout.layout
import androidx.compose.ui.platform.LocalDensity
import androidx.compose.ui.text.TextStyle
import androidx.compose.ui.text.font.FontStyle
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.Constraints
import androidx.compose.ui.unit.TextUnit
import androidx.compose.ui.unit.dp
import com.example.audiobook.designsystem.AppTheme
import com.example.audiobook.designsystem.GlassBackdrop
import com.example.audiobook.designsystem.LocalGlassBackdrop
import com.example.audiobook.designsystem.components.KitImage
import com.example.audiobook.designsystem.components.kitPainter
import com.example.audiobook.designsystem.floating
import com.example.audiobook.designsystem.glass
import com.example.audiobook.designsystem.glassSource
import com.example.audiobook.designsystem.p3
import kotlinx.coroutines.delay
import kotlin.math.PI
import kotlin.math.pow

/**
 * Launch screen. Plays the brand animation and calls [onFinish] when it ends.
 */
@Composable
fun SplashScreen(onFinish: () -> Unit) {
    val finish by rememberUpdatedState(onFinish)
    LaunchedEffect(Unit) {
        delay(SPLASH_DURATION_MILLIS)
        finish()
    }
    SplashArtwork(Modifier.fillMaxSize())
}

/**
 * The splash artwork on its own (no timer), laid out on the design's
 * 370 × 353 canvas and centered in [modifier].
 *
 * Back to front: soft color glows and emojis, three faint outer capsules,
 * book covers, a frosted inner capsule that blurs the covers behind it, the
 * core capsule with the logo, and a bottom fade into the background.
 */
@Composable
fun SplashArtwork(modifier: Modifier = Modifier) {
    Box(modifier.background(AppTheme.colors.background), contentAlignment = Alignment.Center) {
        GlassBackdrop {
            Box(Modifier.size(CANVAS_WIDTH.dp, CANVAS_HEIGHT.dp)) {
                // Everything behind the inner glass is its backdrop.
                Box(Modifier.matchParentSize().glassSource()) {
                    CompositionLocalProvider(LocalGlassBackdrop provides null) {
                        Glows()
                        Emojis(backEmojis)
                        OuterCapsule(434f, 540f, -32f, -93.5f, delayMillis = 420, strength = 0.35f, softness = 10f)
                        Emojis(midEmojis)
                        OuterCapsule(362f, 460f, 4f, -53.5f, delayMillis = 300, strength = 0.6f, softness = 2f)
                        OuterCapsule(304f, 384f, 33f, -15.5f, delayMillis = 180, strength = 0.85f, softness = 0f)
                        Emojis(frontEmojis)
                        Covers()
                    }
                }
                InnerGlass()
                BottomFade()
            }
        }
    }
}

private const val SPLASH_DURATION_MILLIS = 2600L
private const val CANVAS_WIDTH = 370f
private const val CANVAS_HEIGHT = 353f

// region Design data (canvas coordinates)

private data class SplashCover(val id: Int, val image: String, val cx: Float, val cy: Float, val size: Float, val rotation: Float)

private val covers = listOf(
    SplashCover(0, "cover-ikigai", 92f, 80f, 78f, -16f),
    SplashCover(1, "cover-the-lord-of-the-rings", 237f, 56f, 84f, 12f),
    SplashCover(2, "cover-1984", 318f, 205f, 80f, 14f),
    SplashCover(3, "cover-the-burning-island", 70f, 232f, 78f, -38f),
    SplashCover(4, "cover-dune", 226f, 286f, 88f, 8f),
)

private data class SplashEmoji(val id: Int, val glyph: String, val cx: Float, val cy: Float, val size: Float)

private val backEmojis = listOf(
    SplashEmoji(0, "📮", 36f, 131.5f, 34f),
    SplashEmoji(1, "🧠", 84f, 46.5f, 30f),
)
private val midEmojis = listOf(
    SplashEmoji(2, "🔖", 339f, 111f, 30f),
    SplashEmoji(3, "📕", 280f, 47.5f, 30f),
)
private val frontEmojis = listOf(
    SplashEmoji(4, "🎧", 137f, 288.6f, 30f),
)

// endregion

// region Layers

@Composable
private fun BoxScope.Glows() {
    val progress = remember { Animatable(0f) }
    LaunchedEffect(Unit) { progress.animateTo(1f, tween(1000, easing = FastOutSlowInEasing)) }
    Box(
        Modifier
            .matchParentSize()
            .graphicsLayer { alpha = progress.value * 0.75f }
            .blur(30.dp, BlurredEdgeTreatment.Unbounded)
    ) {
        Glow(p3(0.69f, 0.32f, 0.87f), 10f, 103f, 146f, 122f)
        Glow(p3(1f, 0.18f, 0.33f), 227f, 83f, 116f, 95f)
        Glow(p3(0.55f, 0.6f, 1f), 117f, 9f, 132f, 64f)
        Glow(p3(0.39f, 0.82f, 1f), 237f, 11f, 71f, 59f)
    }
}

@Composable
private fun Glow(color: Color, x: Float, y: Float, w: Float, h: Float) {
    Box(Modifier.canvasFrame(x, y, w, h).background(color, RoundedCornerShape(50)))
}

@Composable
private fun BoxScope.Emojis(items: List<SplashEmoji>) {
    items.forEach { item ->
        val p = entrance(300 + item.id * 50, response = 0.7f, damping = 0.6f)
        CanvasLayer(scale = 0.3f + 0.7f * p, alpha = p) {
            Box(
                Modifier
                    .canvasFrame(item.cx - item.size, item.cy - item.size, item.size * 2, item.size * 2)
                    .floating(4.dp, 5f, periodMillis = 4000 + (item.id % 3) * 1000, phase = item.id * 0.23f),
                contentAlignment = Alignment.Center,
            ) {
                Text(item.glyph, style = TextStyle(fontSize = fixedSp(item.size)))
            }
        }
    }
}

/** Outer glass capsule; outer rings get fainter ([strength]) and softer-edged ([softness]). */
@Composable
private fun BoxScope.OuterCapsule(
    width: Float, height: Float, x: Float, y: Float,
    delayMillis: Int, strength: Float, softness: Float,
) {
    val p = entrance(delayMillis, response = 0.65f, damping = 0.78f)
    CanvasLayer(scale = 0.25f + 0.75f * p, alpha = p) {
        Box(
            Modifier
                .canvasFrame(x, y, width, height)
                .alpha(strength)
                .then(if (softness > 0) Modifier.blur(softness.dp, BlurredEdgeTreatment.Unbounded) else Modifier)
                .glass(CircleShape)
        )
    }
}

@Composable
private fun BoxScope.Covers() {
    covers.forEach { cover ->
        val p = entrance(150 + cover.id * 50, response = 0.9f, damping = 0.75f)
        CanvasLayer(scale = 0.6f + 0.4f * p, alpha = p) {
            val half = cover.size / 2
            KitImage(
                cover.image,
                Modifier
                    .canvasFrame(cover.cx - half, cover.cy - half, cover.size, cover.size)
                    .floating(3.dp, 1.5f, periodMillis = 5000 + (cover.id % 3) * 1000, phase = cover.id * 0.31f)
                    .rotate(cover.rotation)
                    .shadow(10.dp, RoundedCornerShape(8.dp), ambientColor = Color.Black.copy(alpha = 0.2f), spotColor = Color.Black.copy(alpha = 0.2f))
                    .clip(RoundedCornerShape(8.dp)),
            )
        }
    }
}

/** Inner glass capsule (236 × 298 at 67, 27.5) with the core capsule and the logo on top. */
@Composable
private fun BoxScope.InnerGlass() {
    val p = entrance(50, response = 0.55f, damping = 0.72f)
    val logo = entrance(270, response = 0.45f, damping = 0.55f)
    val x = 67f
    val y = 27.5f
    CanvasLayer(scale = 0.3f + 0.7f * p, alpha = p) {
        Box(Modifier.canvasFrame(x, y, 236f, 298f).glass(CircleShape))
        Box(
            Modifier
                .canvasFrame(x + 32f, y + 45f, 168f, 208f)
                .shadow(14.dp, CircleShape, ambientColor = Color.Black.copy(alpha = 0.08f), spotColor = Color.Black.copy(alpha = 0.08f))
                .background(AppTheme.colors.background, CircleShape)
        )
        Column(
            Modifier
                .canvasFrame(x + 78.5f + 39.5f - 55f, y + 100.5f + 48.5f - 48.5f, 110f, 97f)
                .graphicsLayer {
                    val s = 0.6f + 0.4f * logo
                    scaleX = s; scaleY = s
                    alpha = logo.coerceIn(0f, 1f)
                }
                .blur((8f * (1f - logo).coerceIn(0f, 1f)).dp, BlurredEdgeTreatment.Unbounded),
            horizontalAlignment = Alignment.CenterHorizontally,
            verticalArrangement = Arrangement.spacedBy(6.dp, Alignment.CenterVertically),
        ) {
            Image(kitPainter("logo-icon"), contentDescription = null, modifier = Modifier.height(60.dp), contentScale = ContentScale.Fit)
            Text(
                "Melora",
                style = TextStyle(
                    fontSize = fixedSp(24f),
                    fontWeight = FontWeight.ExtraBold,
                    fontStyle = FontStyle.Italic,
                    color = AppTheme.colors.foreground,
                ),
            )
        }
    }
}

/** Fades the lower part into the background (402 × 341 at -16, 163.5). */
@Composable
private fun BoxScope.BottomFade() {
    val bg = AppTheme.colors.background
    Box(
        Modifier
            .canvasFrame(-16f, 163.5f, 402f, 341f)
            .background(Brush.verticalGradient(listOf(bg.copy(alpha = 0f), bg)))
    )
}

// endregion

// region Helpers

/** A full-canvas layer scaled around the canvas center, so its children grow out from the middle. */
@Composable
private fun BoxScope.CanvasLayer(scale: Float, alpha: Float, content: @Composable BoxScope.() -> Unit) {
    Box(
        Modifier
            .matchParentSize()
            .graphicsLayer {
                scaleX = scale; scaleY = scale
                this.alpha = alpha.coerceIn(0f, 1f)
            },
        content = content,
    )
}

/** Places the element at canvas position ([x], [y]) with a fixed size; it may overflow the canvas. */
private fun Modifier.canvasFrame(x: Float, y: Float, w: Float, h: Float): Modifier = layout { measurable, _ ->
    val placeable = measurable.measure(Constraints.fixed(w.dp.roundToPx(), h.dp.roundToPx()))
    layout(0, 0) { placeable.place(x.dp.roundToPx(), y.dp.roundToPx()) }
}

/** A 0 → 1 spring that starts after [delayMillis]. */
@Composable
private fun entrance(delayMillis: Int, response: Float, damping: Float): Float {
    val progress = remember { Animatable(0f) }
    LaunchedEffect(Unit) {
        delay(delayMillis.toLong())
        progress.animateTo(1f, responseSpring(response, damping))
    }
    return progress.value
}

private fun responseSpring(response: Float, damping: Float): SpringSpec<Float> =
    spring(dampingRatio = damping, stiffness = (2 * PI / response).pow(2).toFloat().coerceAtLeast(Spring.StiffnessVeryLow))

/** Text size that follows the canvas, ignoring the user's font scale. */
@Composable
private fun fixedSp(size: Float): TextUnit = with(LocalDensity.current) { size.dp.toSp() }

// endregion
