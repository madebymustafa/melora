package com.example.audiobook.designsystem

import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.runtime.Composable
import androidx.compose.runtime.CompositionLocalProvider
import androidx.compose.runtime.compositionLocalOf
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.unit.dp
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.runtime.remember
import dev.chrisbanes.haze.HazeInput
import dev.chrisbanes.haze.HazeState
import dev.chrisbanes.haze.blur.HazeBlurStyle
import dev.chrisbanes.haze.blur.HazeColorEffect
import dev.chrisbanes.haze.blur.hazeBlur
import dev.chrisbanes.haze.hazeSource
import dev.chrisbanes.haze.rememberHazeState

// Glass
//
// Translucent "glass" surfaces, the Android counterpart of iOS Liquid Glass.
//
// - Inside a [GlassBackdrop], glass is frosted: it blurs whatever scrolls
//   behind it (Haze, API 31+; older devices get a translucent fallback).
// - Everywhere else it is a translucent tinted fill with a soft specular rim,
//   so it still reads as glass on plain backgrounds.
//
// ```kotlin
// GlassBackdrop {
//     LazyColumn(Modifier.glassSource()) { ... }
//     MiniPlayer(Modifier.glass(CircleShape))
// }
// ```

/** Backdrop the nearest [glass] surfaces blur, if any. */
val LocalGlassBackdrop = compositionLocalOf<HazeState?> { null }

/** Provides a blur backdrop for the [glass] surfaces inside [content]. */
@Composable
fun GlassBackdrop(content: @Composable () -> Unit) {
    val state = rememberHazeState()
    CompositionLocalProvider(LocalGlassBackdrop provides state, content = content)
}

/** Marks this content as the backdrop that glass surfaces above it blur. */
@Composable
fun Modifier.glassSource(): Modifier = LocalGlassBackdrop.current?.let { hazeSource(it) } ?: this

/**
 * The kit's standard glass surface.
 *
 * Inside a [GlassBackdrop] this is frosted glass (backdrop blur with a tint
 * and a specular rim); elsewhere a translucent tinted fill with the same rim.
 *
 * @param shape the glass outline (rounded shapes; [CircleShape] for capsules and circles).
 * @param tint optional color mixed into the glass (pass an alpha to control its strength).
 * @param strong a more opaque variant for small controls over busy art.
 */
@Composable
fun Modifier.glass(
    shape: RoundedCornerShape = CircleShape,
    tint: Color? = null,
    strong: Boolean = false,
): Modifier {
    val colors = AppTheme.colors
    val backdrop = LocalGlassBackdrop.current
    val backdropActive = backdrop != null
    val base = when {
        // A tint with its own alpha is used as given; an opaque tint gets the default strength.
        tint != null -> if (tint.alpha < 1f) tint else tint.copy(alpha = if (colors.isDark) 0.28f else 0.22f)
        // Glass over moving content keeps enough body for the text on it to stay legible.
        backdropActive -> if (colors.isDark) colors.elevated.copy(alpha = if (strong) 0.72f else 0.6f)
        else Color.White.copy(alpha = if (strong) 0.8f else 0.7f)
        colors.isDark -> Color.White.copy(alpha = if (strong) 0.14f else 0.08f)
        else -> Color.White.copy(alpha = if (strong) 0.72f else 0.55f)
    }
    val rim = Brush.verticalGradient(
        if (colors.isDark) listOf(Color.White.copy(alpha = 0.28f), Color.White.copy(alpha = 0.06f), Color.White.copy(alpha = 0.14f))
        else listOf(Color.White.copy(alpha = 0.9f), Color.Black.copy(alpha = 0.06f), Color.Black.copy(alpha = 0.10f))
    )
    return if (backdrop != null) {
        val background = colors.background
        val style = remember(base, background) {
            HazeBlurStyle {
                blurRadius(24.dp)
                backgroundColor(background)
                colorEffects(listOf(HazeColorEffect.tint(base)))
                noiseFactor(0f)
            }
        }
        clip(shape).hazeBlur(input = HazeInput.Sources(backdrop), style = style).border(0.75.dp, rim, shape)
    } else {
        clip(shape).background(base, shape).border(0.75.dp, rim, shape)
    }
}

/** A glass container. */
@Composable
fun GlassSurface(
    modifier: Modifier = Modifier,
    shape: RoundedCornerShape = CircleShape,
    tint: Color? = null,
    content: @Composable () -> Unit,
) {
    Box(modifier.glass(shape, tint), propagateMinConstraints = false) { content() }
}
