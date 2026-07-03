package com.example.audiobook.designsystem.components

import android.app.Activity
import androidx.compose.foundation.background
import androidx.compose.foundation.text.BasicText
import androidx.compose.foundation.text.TextAutoSize
import androidx.compose.material3.LocalContentColor
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.sp
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.material3.ExperimentalMaterial3Api
import androidx.compose.material3.RangeSlider
import androidx.compose.material3.RangeSliderState
import androidx.compose.material3.Slider
import androidx.compose.material3.SliderDefaults
import androidx.compose.runtime.Composable
import androidx.compose.runtime.DisposableEffect
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.shadow
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.platform.LocalView
import androidx.compose.ui.unit.Dp
import androidx.compose.ui.unit.dp
import androidx.core.view.WindowCompat
import androidx.core.view.WindowInsetsCompat
import androidx.core.view.WindowInsetsControllerCompat
import com.example.audiobook.designsystem.AppTheme

/**
 * The kit's slider: the native Material 3 [Slider] (accessibility, keyboard,
 * haptics) styled like the design — a thin rounded track and a round thumb.
 */
@OptIn(ExperimentalMaterial3Api::class)
@Composable
fun AppSlider(
    value: Float,
    onValueChange: (Float) -> Unit,
    modifier: Modifier = Modifier,
    valueRange: ClosedFloatingPointRange<Float> = 0f..1f,
    steps: Int = 0,
    onValueChangeFinished: (() -> Unit)? = null,
    enabled: Boolean = true,
    color: Color = AppTheme.colors.foreground,
    trackColor: Color = color.copy(alpha = 0.25f),
    trackHeight: Dp = 4.dp,
    thumbSize: Dp = 16.dp,
) {
    val colors = SliderDefaults.colors(
        thumbColor = color,
        activeTrackColor = color,
        inactiveTrackColor = trackColor,
        activeTickColor = Color.Transparent,
        inactiveTickColor = Color.Transparent,
        disabledThumbColor = color,
        disabledActiveTrackColor = color,
        disabledInactiveTrackColor = trackColor,
    )
    Slider(
        value = value,
        onValueChange = onValueChange,
        modifier = modifier,
        valueRange = valueRange,
        steps = steps,
        onValueChangeFinished = onValueChangeFinished,
        enabled = enabled,
        colors = colors,
        thumb = {
            Box(Modifier.size(thumbSize).shadow(2.dp, CircleShape).background(color, CircleShape))
        },
        track = { state ->
            SliderDefaults.Track(
                sliderState = state,
                modifier = Modifier.height(trackHeight),
                colors = colors,
                thumbTrackGapSize = 0.dp,
                drawStopIndicator = null,
                drawTick = { _, _ -> },
                trackInsideCornerSize = trackHeight / 2,
            )
        },
    )
}

/** Two-thumb version of [AppSlider] (native Material 3 [RangeSlider]). */
@OptIn(ExperimentalMaterial3Api::class)
@Composable
fun AppRangeSlider(
    value: ClosedFloatingPointRange<Float>,
    onValueChange: (ClosedFloatingPointRange<Float>) -> Unit,
    modifier: Modifier = Modifier,
    valueRange: ClosedFloatingPointRange<Float> = 0f..1f,
    steps: Int = 0,
    color: Color = AppTheme.colors.foreground,
    trackColor: Color = color.copy(alpha = 0.25f),
    trackHeight: Dp = 4.dp,
    thumbSize: Dp = 16.dp,
) {
    val colors = SliderDefaults.colors(
        thumbColor = color,
        activeTrackColor = color,
        inactiveTrackColor = trackColor,
        activeTickColor = Color.Transparent,
        inactiveTickColor = Color.Transparent,
    )
    val thumb: @Composable (RangeSliderState) -> Unit = {
        Box(Modifier.size(thumbSize).shadow(2.dp, CircleShape).background(color, CircleShape))
    }
    RangeSlider(
        value = value,
        onValueChange = onValueChange,
        modifier = modifier,
        valueRange = valueRange,
        steps = steps,
        colors = colors,
        startThumb = thumb,
        endThumb = thumb,
        track = { state ->
            SliderDefaults.Track(
                rangeSliderState = state,
                modifier = Modifier.height(trackHeight),
                colors = colors,
                thumbTrackGapSize = 0.dp,
                drawStopIndicator = null,
                drawTick = { _, _ -> },
                trackInsideCornerSize = trackHeight / 2,
            )
        },
    )
}

/**
 * Keeps the status and navigation bar icons light while a screen with a
 * forced-dark design (player, paywall, Wrapped) is visible, in both themes.
 */
@Composable
fun LightSystemBarIcons() {
    val view = LocalView.current
    if (view.isInEditMode) return
    DisposableEffect(view) {
        val window = (view.context as? Activity)?.window ?: return@DisposableEffect onDispose {}
        val controller = WindowCompat.getInsetsController(window, view)
        val status = controller.isAppearanceLightStatusBars
        val nav = controller.isAppearanceLightNavigationBars
        controller.isAppearanceLightStatusBars = false
        controller.isAppearanceLightNavigationBars = false
        onDispose {
            controller.isAppearanceLightStatusBars = status
            controller.isAppearanceLightNavigationBars = nav
        }
    }
}

/**
 * Label for segmented buttons: one line that shrinks slightly (down to 10 sp)
 * instead of clipping when many segments share a narrow phone width.
 */
@Composable
fun SegmentLabel(text: String, selected: Boolean) {
    val base = if (selected) AppTheme.type.xsMedium.copy(fontWeight = FontWeight.SemiBold) else AppTheme.type.xsMedium
    BasicText(
        text,
        style = base.copy(color = LocalContentColor.current),
        maxLines = 1,
        softWrap = false,
        autoSize = TextAutoSize.StepBased(minFontSize = 10.sp, maxFontSize = base.fontSize),
    )
}

/** Hides the status and navigation bars while an immersive screen (Wrapped) is visible. */
@Composable
fun ImmersiveSystemBars() {
    val view = LocalView.current
    if (view.isInEditMode) return
    DisposableEffect(view) {
        val window = (view.context as? Activity)?.window ?: return@DisposableEffect onDispose {}
        val controller = WindowCompat.getInsetsController(window, view)
        controller.systemBarsBehavior = WindowInsetsControllerCompat.BEHAVIOR_SHOW_TRANSIENT_BARS_BY_SWIPE
        controller.hide(WindowInsetsCompat.Type.systemBars())
        onDispose { controller.show(WindowInsetsCompat.Type.systemBars()) }
    }
}
