package com.example.audiobook.designsystem

import androidx.compose.foundation.isSystemInDarkTheme
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.darkColorScheme
import androidx.compose.material3.lightColorScheme
import androidx.compose.runtime.Composable
import androidx.compose.runtime.CompositionLocalProvider
import androidx.compose.runtime.Immutable
import androidx.compose.runtime.ReadOnlyComposable
import androidx.compose.runtime.staticCompositionLocalOf
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.colorspace.ColorSpaces
import androidx.compose.ui.text.TextStyle
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp

// region Colors
//
// Semantic color tokens mirrored from the Figma variables (see `shared/tokens.json`).
// Every token has a dark and a light value. Screens only use these tokens
// (`AppTheme.colors.foreground`), never raw hex values, so rebranding means
// editing this file only.

@Immutable
data class AppColors(
    val isDark: Boolean,
    // Backgrounds
    val background: Color,
    val elevated: Color,
    val card: Color,
    val cardInner: Color,
    val muted: Color,
    val mask: Color,
    val playerBackground: Color,
    // Content
    val foreground: Color,
    val foregroundMuted: Color,
    // Actions
    val primary: Color,
    val primaryForeground: Color,
    // Lines
    val border: Color,
    // Status (Display P3 for vivid color on wide-gamut screens)
    val success: Color,
    val successBright: Color,
    val warning: Color,
    val info: Color,
    val destructive: Color,
    /** Rating stars and highlights. */
    val star: Color,
) {
    /** The foreground color at the given opacity, e.g. `foreground(0.6f)`. */
    fun foreground(alpha: Float): Color = foreground.copy(alpha = alpha)
}

/** A Display P3 color (components 0…1). More saturated than sRGB on modern screens. */
fun p3(r: Float, g: Float, b: Float, a: Float = 1f): Color = Color(r, g, b, a, ColorSpaces.DisplayP3)

/** A hex color string ("#RRGGBB") interpreted in Display P3. */
fun p3Hex(hex: String): Color {
    val v = hex.removePrefix("#").toLong(16)
    return p3(((v shr 16) and 0xFF) / 255f, ((v shr 8) and 0xFF) / 255f, (v and 0xFF) / 255f)
}

/** A hex color string ("#RRGGBB") in sRGB. Falls back to [fallback] when invalid. */
fun hexColor(hex: String, fallback: Color = Color.Black): Color =
    hex.removePrefix("#").toLongOrNull(16)?.let { Color(0xFF000000 or it) } ?: fallback

val DarkColors = AppColors(
    isDark = true,
    background = Color(0xFF121316),
    elevated = Color(0xFF1C1D20),
    card = Color(0x4D2B2E35),
    cardInner = Color(0x4D0C0C10),
    muted = Color(0xFF26292D),
    mask = Color(0xCC121316),
    playerBackground = Color(0x66121316),
    foreground = Color(0xFFFAFAFA),
    foregroundMuted = Color(0xFF96989E),
    primary = Color(0xFFF3F3F3),
    primaryForeground = Color(0xFF000000),
    border = Color(0xFF373942),
    success = p3(0.00f, 0.62f, 0.42f),
    successBright = p3(0.10f, 0.82f, 0.48f),
    warning = p3(1.00f, 0.72f, 0.00f),
    info = p3(0.18f, 0.42f, 1.00f),
    destructive = p3(1.00f, 0.27f, 0.25f),
    star = p3(1.00f, 0.78f, 0.05f),
)

val LightColors = AppColors(
    isDark = false,
    background = Color(0xFFF8FAFC),
    elevated = Color(0xFFFFFFFF),
    card = Color(0xFFFFFFFF),
    cardInner = Color(0x0A0A0A0A),
    muted = Color(0xFFE6E6E6),
    mask = Color(0xCCFFFFFF),
    playerBackground = Color(0x33FFFFFF),
    foreground = Color(0xFF0A0A0A),
    foregroundMuted = Color(0xFF6B6E75),
    primary = Color(0xFF000000),
    primaryForeground = Color(0xFFFAFAFA),
    border = Color(0xFFE5E5E5),
    success = p3(0.00f, 0.55f, 0.37f),
    successBright = p3(0.00f, 0.68f, 0.40f),
    warning = p3(0.93f, 0.58f, 0.00f),
    info = p3(0.10f, 0.32f, 0.92f),
    destructive = p3(0.90f, 0.16f, 0.16f),
    star = p3(0.98f, 0.64f, 0.00f),
)

// endregion

// region Typography
//
// Type scale from the Figma style guide. Names follow the `size/weight`
// convention used in the design file. Uses the platform sans-serif font.

@Immutable
data class AppTypography(
    val xs: TextStyle = style(12, FontWeight.Normal, 16),
    val xsMedium: TextStyle = style(12, FontWeight.Medium, 16),
    val sm: TextStyle = style(13, FontWeight.Normal, 17),
    val smMedium: TextStyle = style(13, FontWeight.Medium, 17),
    val base: TextStyle = style(14, FontWeight.Normal, 20),
    val baseMedium: TextStyle = style(14, FontWeight.Medium, 20),
    val baseSemibold: TextStyle = style(14, FontWeight.SemiBold, 20),
    val lg: TextStyle = style(16, FontWeight.Normal, 24),
    val lgMedium: TextStyle = style(16, FontWeight.Medium, 24),
    val xl: TextStyle = style(18, FontWeight.Normal, 26),
    val xlSemibold: TextStyle = style(18, FontWeight.SemiBold, 26),
    val title2: TextStyle = style(20, FontWeight.SemiBold, 28),
    val title: TextStyle = style(24, FontWeight.SemiBold, 30),
    val largeTitle: TextStyle = style(30, FontWeight.SemiBold, 36),
    val display: TextStyle = style(36, FontWeight.Bold, 42),
)

private fun style(size: Int, weight: FontWeight, lineHeight: Int) = TextStyle(
    fontSize = size.sp,
    fontWeight = weight,
    lineHeight = lineHeight.sp,
)

// endregion

// region Spacing & radius (4-point scale from the style guide)

object Spacing {
    val xxs = 4.dp
    val xs = 8.dp
    val sm = 12.dp
    val md = 16.dp
    val lg = 24.dp
    val xl = 32.dp
    val xxl = 48.dp
}

object Radius {
    val sm = 8.dp
    val md = 12.dp
    val lg = 16.dp
    val xl = 24.dp
    val xxl = 32.dp
}

// endregion

// region Theme

/** App-wide appearance setting (Account → Preferences). */
enum class Appearance { System, Dark, Light }

private val LocalAppColors = staticCompositionLocalOf { DarkColors }
private val LocalAppTypography = staticCompositionLocalOf { AppTypography() }

/** Access to the kit's design tokens: `AppTheme.colors`, `AppTheme.type`. */
object AppTheme {
    val colors: AppColors
        @Composable @ReadOnlyComposable get() = LocalAppColors.current
    val type: AppTypography
        @Composable @ReadOnlyComposable get() = LocalAppTypography.current
}

/**
 * Applies the kit's colors and type scale. Material 3 components (switches,
 * sliders, sheets, segmented buttons) get a matching color scheme.
 */
@Composable
fun AudiobookTheme(
    darkTheme: Boolean = isSystemInDarkTheme(),
    content: @Composable () -> Unit,
) {
    val colors = if (darkTheme) DarkColors else LightColors
    val scheme = if (darkTheme) {
        darkColorScheme(
            primary = colors.primary,
            onPrimary = colors.primaryForeground,
            primaryContainer = colors.muted,
            onPrimaryContainer = colors.foreground,
            secondary = colors.foreground,
            onSecondary = colors.background,
            secondaryContainer = colors.muted,
            onSecondaryContainer = colors.foreground,
            tertiary = colors.successBright,
            background = colors.background,
            onBackground = colors.foreground,
            surface = colors.background,
            onSurface = colors.foreground,
            surfaceVariant = colors.muted,
            onSurfaceVariant = colors.foregroundMuted,
            surfaceContainerLowest = colors.background,
            surfaceContainerLow = colors.elevated,
            surfaceContainer = colors.elevated,
            surfaceContainerHigh = colors.elevated,
            surfaceContainerHighest = colors.muted,
            outline = colors.border,
            outlineVariant = colors.border,
            error = colors.destructive,
            scrim = Color.Black.copy(alpha = 0.6f),
        )
    } else {
        lightColorScheme(
            primary = colors.primary,
            onPrimary = colors.primaryForeground,
            primaryContainer = colors.muted,
            onPrimaryContainer = colors.foreground,
            secondary = colors.foreground,
            onSecondary = colors.background,
            secondaryContainer = colors.muted,
            onSecondaryContainer = colors.foreground,
            tertiary = colors.successBright,
            background = colors.background,
            onBackground = colors.foreground,
            surface = colors.background,
            onSurface = colors.foreground,
            surfaceVariant = colors.muted,
            onSurfaceVariant = colors.foregroundMuted,
            surfaceContainerLowest = colors.elevated,
            surfaceContainerLow = colors.elevated,
            surfaceContainer = colors.elevated,
            surfaceContainerHigh = colors.elevated,
            surfaceContainerHighest = colors.muted,
            outline = colors.border,
            outlineVariant = colors.border,
            error = colors.destructive,
            scrim = Color.Black.copy(alpha = 0.4f),
        )
    }
    CompositionLocalProvider(
        LocalAppColors provides colors,
        LocalAppTypography provides AppTypography(),
    ) {
        MaterialTheme(colorScheme = scheme, content = content)
    }
}

// endregion
