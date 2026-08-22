package com.example.audiobook.designsystem.components

import androidx.compose.foundation.Image
import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.aspectRatio
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material3.Icon
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.painter.Painter
import androidx.compose.ui.layout.ContentScale
import androidx.compose.ui.res.painterResource
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.unit.Dp
import androidx.compose.ui.unit.dp
import com.example.audiobook.R
import com.example.audiobook.SharedDrawables
import com.example.audiobook.core.Book
import com.example.audiobook.designsystem.AppTheme
import com.example.audiobook.designsystem.KitIcon
import com.example.audiobook.designsystem.KitIcons
import com.example.audiobook.designsystem.Radius
import com.example.audiobook.designsystem.Spacing
import com.example.audiobook.designsystem.glass
import com.example.audiobook.designsystem.p3
import com.example.audiobook.designsystem.pressable
import java.util.Locale
import kotlin.math.abs

/** Painter for a kit image by name ("cover-dune", "avatar-person-01", "badge-reviewer"). */
@Composable
fun kitPainter(name: String): Painter =
    painterResource(SharedDrawables.byName[name] ?: R.drawable.cover_oblomov)

/** True when the kit has an image with this name. */
fun hasKitImage(name: String?): Boolean = name != null && SharedDrawables.byName.containsKey(name)

/** A kit image (art, illustrations, photos) by name, cropped to fill. */
@Composable
fun KitImage(
    name: String,
    modifier: Modifier = Modifier,
    contentScale: ContentScale = ContentScale.Crop,
) {
    Image(kitPainter(name), contentDescription = null, modifier = modifier, contentScale = contentScale)
}

/**
 * A book cover with consistent corner radius and a subtle border.
 * Pass [width] for a fixed size, or leave it `null` to fill the available width.
 */
@Composable
fun BookCover(
    imageName: String,
    modifier: Modifier = Modifier,
    width: Dp? = null,
    aspectRatio: Float = 1f,
    cornerRadius: Dp = Radius.sm,
) {
    val shape = RoundedCornerShape(cornerRadius)
    val sized = if (width != null) modifier.width(width) else modifier.fillMaxWidth()
    Image(
        painter = kitPainter(imageName),
        contentDescription = null,
        contentScale = ContentScale.Crop,
        modifier = sized
            .aspectRatio(aspectRatio)
            .clip(shape)
            .border(0.5.dp, AppTheme.colors.foreground(0.08f), shape),
    )
}

@Composable
fun BookCover(
    book: Book,
    modifier: Modifier = Modifier,
    width: Dp? = null,
    aspectRatio: Float = 1f,
    cornerRadius: Dp = Radius.sm,
) = BookCover(book.coverImage, modifier, width, aspectRatio, cornerRadius)

/**
 * A circular avatar: a photo from the kit, or a symbol in a vivid color on a
 * soft tint of the same color (picked from [seed]) when no photo is set.
 */
@Composable
fun Avatar(
    image: String?,
    modifier: Modifier = Modifier,
    symbol: String = "person.fill",
    size: Dp = 40.dp,
    seed: String? = null,
) {
    if (hasKitImage(image)) {
        Image(
            painter = kitPainter(image!!),
            contentDescription = null,
            contentScale = ContentScale.Crop,
            modifier = modifier
                .size(size)
                .clip(CircleShape)
                .border(0.5.dp, AppTheme.colors.border, CircleShape),
        )
    } else {
        val tint = avatarTint(seed ?: symbol, AppTheme.colors.isDark)
        Box(
            modifier
                .size(size)
                .background(tint.copy(alpha = 0.16f), CircleShape)
                .border(0.5.dp, tint.copy(alpha = 0.3f), CircleShape),
            contentAlignment = Alignment.Center,
        ) {
            Icon(KitIcons.vector(symbol), null, tint = tint, modifier = Modifier.size(size * 0.46f))
        }
    }
}

/** Stable vivid avatar color for a seed string. */
fun avatarTint(seed: String, dark: Boolean): Color {
    val palette = listOf(
        p3(1.0f, 0.45f, 0.35f) to p3(0.95f, 0.38f, 0.28f),
        p3(0.35f, 0.55f, 1.0f) to p3(0.25f, 0.45f, 0.95f),
        p3(0.1f, 0.8f, 0.65f) to p3(0.05f, 0.7f, 0.55f),
        p3(1.0f, 0.75f, 0.15f) to p3(0.97f, 0.66f, 0.05f),
        p3(0.75f, 0.4f, 1.0f) to p3(0.66f, 0.32f, 0.95f),
    )
    val hash = seed.fold(0) { acc, c -> (acc * 31 + c.code) and 0x7FFFFFFF }
    val pair = palette[abs(hash) % palette.size]
    return if (dark) pair.first else pair.second
}

/** Full-width capsule button for primary actions ("Next", "Start Listening"). */
@Composable
fun PrimaryButton(
    title: String,
    modifier: Modifier = Modifier,
    icon: String? = null,
    enabled: Boolean = true,
    onClick: () -> Unit,
) {
    val colors = AppTheme.colors
    Row(
        modifier
            .fillMaxWidth()
            .height(56.dp)
            .pressable(enabled = enabled, onClick = onClick)
            .background(if (enabled) colors.primary else colors.primary.copy(alpha = 0.4f), CircleShape),
        horizontalArrangement = Arrangement.Center,
        verticalAlignment = Alignment.CenterVertically,
    ) {
        if (icon != null) {
            KitIcon(icon, size = 20.dp, tint = colors.primaryForeground)
            Spacer(Modifier.width(Spacing.xs))
        }
        Text(title, style = AppTheme.type.lgMedium, color = colors.primaryForeground)
    }
}

/** Secondary capsule button with a glass background. */
@Composable
fun GlassButton(
    title: String,
    modifier: Modifier = Modifier,
    icon: String? = null,
    onClick: () -> Unit,
) {
    Row(
        modifier
            .height(52.dp)
            .pressable(onClick = onClick)
            .glass(CircleShape)
            .padding(horizontal = Spacing.lg),
        horizontalArrangement = Arrangement.Center,
        verticalAlignment = Alignment.CenterVertically,
    ) {
        if (icon != null) {
            KitIcon(icon, size = 20.dp, tint = AppTheme.colors.foreground)
            Spacer(Modifier.width(Spacing.xs))
        }
        Text(title, style = AppTheme.type.lgMedium, color = AppTheme.colors.foreground)
    }
}

/** Circular glass icon button for floating actions (back, share, more). */
@Composable
fun GlassIconButton(
    icon: String,
    modifier: Modifier = Modifier,
    size: Dp = 40.dp,
    contentDescription: String? = null,
    onClick: () -> Unit,
) {
    Box(
        modifier
            .size(size)
            .pressable(onClick = onClick)
            .glass(CircleShape, strong = true),
        contentAlignment = Alignment.Center,
    ) {
        KitIcon(icon, size = size * 0.45f, tint = AppTheme.colors.foreground)
    }
}

/** Section header with an optional chevron action: "Keep Listening   ›". */
@Composable
fun SectionHeader(
    title: String,
    modifier: Modifier = Modifier,
    onAction: (() -> Unit)? = null,
) {
    Row(
        modifier
            .fillMaxWidth()
            .then(if (onAction != null) Modifier.pressable(onClick = onAction) else Modifier),
        verticalAlignment = Alignment.CenterVertically,
    ) {
        Text(
            title,
            style = AppTheme.type.xlSemibold,
            color = AppTheme.colors.foreground,
            modifier = Modifier.weight(1f),
            maxLines = 1,
            overflow = TextOverflow.Ellipsis,
        )
        if (onAction != null) {
            KitIcon("chevron.right", size = 18.dp, tint = AppTheme.colors.foreground(0.6f))
        }
    }
}

/** Small rating label: ★ 4.6 (1.2K). */
@Composable
fun RatingLabel(rating: Double, count: Int, modifier: Modifier = Modifier) {
    Row(modifier, horizontalArrangement = Arrangement.spacedBy(4.dp), verticalAlignment = Alignment.CenterVertically) {
        KitIcon("star.fill", size = 12.dp, tint = AppTheme.colors.star)
        Text(String.format(Locale.US, "%.1f", rating), style = AppTheme.type.xs, color = AppTheme.colors.foreground(0.9f))
        Text("(${Format.compact(count)})", style = AppTheme.type.xs, color = AppTheme.colors.foreground(0.5f))
    }
}

/** "Verified" seal in the text color with a check in the background color. */
@Composable
fun VerifiedBadge(size: Dp = 16.dp) {
    Box(contentAlignment = Alignment.Center) {
        KitIcon("checkmark.seal.fill", size = size, tint = AppTheme.colors.foreground)
    }
}

/** Formatting helpers shared by all screens. */
object Format {
    /** "14h 49m" or "21m". */
    fun duration(seconds: Int): String {
        val h = seconds / 3600
        val m = (seconds % 3600) / 60
        return if (h > 0) "${h}h ${m}m" else "${m}m"
    }

    /** "00:06:15". */
    fun clock(seconds: Double): String {
        val s = seconds.toInt().coerceAtLeast(0)
        return String.format(Locale.US, "%02d:%02d:%02d", s / 3600, (s % 3600) / 60, s % 60)
    }

    /** "06:15" (or "1:06:15" above an hour). */
    fun shortClock(seconds: Double): String {
        val s = seconds.toInt().coerceAtLeast(0)
        return if (s >= 3600) String.format(Locale.US, "%d:%02d:%02d", s / 3600, (s % 3600) / 60, s % 60)
        else String.format(Locale.US, "%02d:%02d", s / 60, s % 60)
    }

    /** 1200 → "1.2K", 3_400_000 → "3.4M". */
    fun compact(value: Int): String = when {
        value >= 1_000_000 -> trim(value / 1_000_000.0) + "M"
        value >= 1_000 -> trim(value / 1_000.0) + "K"
        else -> value.toString()
    }

    private fun trim(v: Double): String {
        val s = String.format(Locale.US, "%.1f", v)
        return if (s.endsWith(".0")) s.dropLast(2) else s
    }
}
