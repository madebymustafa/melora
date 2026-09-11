package com.example.audiobook.feature.profile

import android.content.Context
import android.content.Intent
import androidx.compose.animation.core.Animatable
import androidx.compose.animation.core.FastOutSlowInEasing
import androidx.compose.animation.core.tween
import androidx.compose.foundation.Image
import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.offset
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.GenericShape
import androidx.compose.material3.Icon
import androidx.compose.material3.SegmentedButton
import androidx.compose.material3.SegmentedButtonDefaults
import androidx.compose.material3.SingleChoiceSegmentedButtonRow
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableIntStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.drawWithContent
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.ColorFilter
import androidx.compose.ui.graphics.ColorMatrix
import androidx.compose.ui.graphics.drawscope.clipRect
import androidx.compose.ui.graphics.graphicsLayer
import androidx.compose.ui.hapticfeedback.HapticFeedbackType
import androidx.compose.ui.layout.ContentScale
import androidx.compose.ui.platform.LocalHapticFeedback
import androidx.compose.ui.res.painterResource
import androidx.compose.ui.text.TextStyle
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.unit.Dp
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import com.example.audiobook.R
import com.example.audiobook.designsystem.AppTheme
import com.example.audiobook.designsystem.Spacing
import com.example.audiobook.designsystem.components.Avatar
import com.example.audiobook.designsystem.components.GlassIconButton
import com.example.audiobook.designsystem.components.kitPainter
import com.example.audiobook.designsystem.glass
import com.example.audiobook.designsystem.hexColor
import com.example.audiobook.designsystem.p3
import com.example.audiobook.designsystem.reduceMotion
import kotlinx.coroutines.delay
import kotlinx.coroutines.launch
import java.time.LocalDate
import kotlin.math.cos
import kotlin.math.min
import kotlin.math.sin

// Shared building blocks and mock data for the profile, notes, reviews,
// leaderboard, goals and badge screens.

// region Avatar

/** Avatar with an optional green "online" dot. */
@Composable
internal fun ProfileAvatar(
    symbol: String,
    image: String?,
    size: Dp = 96.dp,
    showsOnlineDot: Boolean = false,
    modifier: Modifier = Modifier,
) {
    Box(modifier) {
        Avatar(image = image, symbol = symbol, size = size)
        if (showsOnlineDot) {
            Box(
                Modifier
                    .align(Alignment.BottomEnd)
                    .offset(x = -size * 0.06f, y = -size * 0.06f)
                    .size(size * 0.16f)
                    .background(AppTheme.colors.successBright, CircleShape)
                    .border(2.dp, AppTheme.colors.background, CircleShape),
            )
        }
    }
}

// endregion

// region Count-up text

/** Integer that counts up from zero when it appears. */
@Composable
internal fun ProfileCountText(value: Int, style: TextStyle, color: Color) {
    var shown by remember { mutableIntStateOf(0) }
    LaunchedEffect(value) {
        delay(250)
        val steps = 24
        for (step in 1..steps) {
            shown = value * step / steps
            delay(26)
        }
    }
    Text("$shown", style = style, color = color)
}

// endregion

// region Segmented control

/** Native Material 3 segmented control. */
@Composable
internal fun SegmentedPicker(
    options: List<String>,
    selectedIndex: Int,
    onSelect: (Int) -> Unit,
    modifier: Modifier = Modifier,
) {
    val haptics = LocalHapticFeedback.current
    val colors = AppTheme.colors
    SingleChoiceSegmentedButtonRow(modifier) {
        options.forEachIndexed { index, title ->
            SegmentedButton(
                selected = index == selectedIndex,
                onClick = {
                    if (index != selectedIndex) haptics.performHapticFeedback(HapticFeedbackType.SegmentTick)
                    onSelect(index)
                },
                shape = SegmentedButtonDefaults.itemShape(index, options.size),
                icon = {},
                colors = SegmentedButtonDefaults.colors(
                    activeContainerColor = colors.foreground(0.14f),
                    activeContentColor = colors.foreground,
                    activeBorderColor = colors.border,
                    inactiveContainerColor = Color.Transparent,
                    inactiveContentColor = colors.foreground(0.7f),
                    inactiveBorderColor = colors.border,
                ),
                label = {
                    Text(title, style = AppTheme.type.smMedium, maxLines = 1, overflow = TextOverflow.Ellipsis)
                },
            )
        }
    }
}

// endregion

// region Medal shape

/** A rounded, scalloped medal outline. */
internal fun medalShape(lobes: Int = 12) = GenericShape { size, _ ->
    val cx = size.width / 2f
    val cy = size.height / 2f
    val radius = min(size.width, size.height) / 2.0
    val amplitude = radius * 0.05
    val steps = 240
    for (step in 0..steps) {
        val angle = step.toDouble() / steps * 2 * Math.PI
        val r = radius - amplitude + amplitude * cos(lobes * angle)
        val x = cx + (cos(angle) * r).toFloat()
        val y = cy + (sin(angle) * r).toFloat()
        if (step == 0) moveTo(x, y) else lineTo(x, y)
    }
    close()
}

// endregion

// region Sharing

/** Opens the Android share sheet for a piece of text. */
internal fun shareText(context: Context, text: String) {
    val send = Intent(Intent.ACTION_SEND).apply {
        type = "text/plain"
        putExtra(Intent.EXTRA_TEXT, text)
    }
    context.startActivity(Intent.createChooser(send, null).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK))
}

// endregion

// region Sheet header

/** Header used by goal, profile and parental sheets: centered title and a close button. */
@Composable
internal fun SheetHeader(title: String, onClose: () -> Unit, modifier: Modifier = Modifier) {
    Box(modifier.fillMaxWidth(), contentAlignment = Alignment.Center) {
        Text(title, style = AppTheme.type.baseMedium, color = AppTheme.colors.foreground)
        GlassIconButton("xmark", Modifier.align(Alignment.CenterEnd), size = 40.dp, onClick = onClose)
    }
}

// endregion

// region Badges

/** An achievement shown on the profile, the goals screen and in the unlock celebration. */
data class ProfileBadge(
    val id: String,
    val name: String,
    val message: String,
    val isUnlocked: Boolean = true,
) {
    /** Kit image of the 3D badge art. */
    val imageName: String get() = "badge-$id"

    companion object {
        val sciFiVoyager = ProfileBadge("sci-fi-voyager", "Sci-Fi Voyager", "Explore the stars, one story at a time.")
        val nightOwl = ProfileBadge("night-owl", "Night Owl", "Late chapters make the best company.")

        /** Achievements in the order they appear on the goals screen. */
        val samples = listOf(
            ProfileBadge("page-turner", "Page Turner", "Finish your first book."),
            ProfileBadge("classics", "Classics", "Listen to five timeless classics."),
            ProfileBadge("golden-ear", "Golden Ear", "Listen for a hundred hours.", isUnlocked = false),
            sciFiVoyager,
            ProfileBadge("100-club", "100 Club", "Finish a hundred titles."),
            nightOwl,
            ProfileBadge("marathoner", "Marathoner", "Listen for ten hours in a week."),
            ProfileBadge("russian-classics", "Russian Classics", "Dive into the great Russian novels."),
            ProfileBadge("the-historian", "The Historian", "Explore history, one era at a time.", isUnlocked = false),
            ProfileBadge("early-bird", "Early Bird", "Start your day with a story."),
            ProfileBadge("recommender", "Recommender", "Share books your friends will love."),
            ProfileBadge("reviewer", "Reviewer", "Share thoughtful reviews.", isUnlocked = false),
        )
    }
}

/** The 3D badge artwork (desaturated while locked). */
@Composable
internal fun BadgeArt(badge: ProfileBadge, size: Dp = 100.dp, modifier: Modifier = Modifier) {
    val filter = remember(badge.isUnlocked) {
        if (badge.isUnlocked) null else ColorFilter.colorMatrix(ColorMatrix().apply { setToSaturation(0.35f) })
    }
    Image(
        painter = kitPainter(badge.imageName),
        contentDescription = null,
        contentScale = ContentScale.Fit,
        colorFilter = filter,
        alpha = if (badge.isUnlocked) 1f else 0.55f,
        modifier = modifier.size(size),
    )
}

/** Label pill under a badge: clear glass tinted with the badge's color. */
@Composable
internal fun BadgeLabel(title: String, modifier: Modifier = Modifier, style: TextStyle = AppTheme.type.xs) {
    Box(
        modifier
            .height(24.dp)
            .glass(CircleShape, tint = badgeTint(title).copy(alpha = 0.55f))
            .padding(horizontal = Spacing.sm),
        contentAlignment = Alignment.Center,
    ) {
        Text(
            title,
            style = style.copy(shadow = androidx.compose.ui.graphics.Shadow(Color.Black.copy(alpha = 0.25f), Offset(0f, 2f), 4f)),
            color = Color.White,
            maxLines = 1,
        )
    }
}

/** Badge accent colors (Display P3), matched to the badge artwork. */
internal fun badgeTint(title: String): Color = when (title.lowercase()) {
    "page turner", "early bird" -> p3(0.93f, 0.52f, 0.36f)
    "classics", "sci-fi voyager" -> p3(0.68f, 0.45f, 0.92f)
    "golden ear", "marathoner" -> p3(0.35f, 0.68f, 0.95f)
    "100 club" -> p3(0.96f, 0.5f, 0.55f)
    "night owl" -> p3(0.5f, 0.46f, 0.82f)
    "russian classics" -> p3(0.72f, 0.32f, 0.32f)
    "the historian", "reviewer" -> p3(0.85f, 0.66f, 0.32f)
    "recommender" -> p3(0.4f, 0.78f, 0.5f)
    else -> p3(0.6f, 0.6f, 0.65f)
}

// endregion

// region Laurel

/** A laurel branch that grows in once (bottom to top) when it appears. Use a leading/trailing pair. */
@Composable
internal fun AnimatedLaurel(leading: Boolean, color: Color, height: Dp, delayMillis: Int = 0) {
    val reduce = reduceMotion()
    val reveal = remember { Animatable(if (reduce) 1f else 0f) }
    LaunchedEffect(Unit) {
        if (!reduce) {
            delay(delayMillis.toLong())
            reveal.animateTo(1f, tween(900, easing = FastOutSlowInEasing))
        }
    }
    Icon(
        painter = painterResource(R.drawable.wrapped_laurel),
        contentDescription = null,
        tint = color,
        modifier = Modifier
            .size(width = height * 0.6f, height = height)
            .graphicsLayer { if (!leading) scaleX = -1f; alpha = reveal.value }
            .drawWithContent {
                val visible = size.height * reveal.value
                clipRect(top = size.height - visible) { this@drawWithContent.drawContent() }
            },
    )
}

// endregion

// region Notes

/** Pastel color options for a note (the same in dark and light, as in the design). */
enum class NoteSwatch(val fill: Color, val ink: Color, val dot: Color) {
    Yellow(hexColor("#FFF1B8"), hexColor("#92400E"), hexColor("#FDE68A")),
    Green(hexColor("#CDF7E1"), hexColor("#065F46"), hexColor("#6EE7B7")),
    Blue(hexColor("#C9E9FB"), hexColor("#075985"), hexColor("#7DD3FC")),
    Indigo(hexColor("#DDE2FF"), hexColor("#3730A3"), hexColor("#A5B4FC")),
    Violet(hexColor("#EAD9FB"), hexColor("#6B21A8"), hexColor("#D8B4FE")),
    Pink(hexColor("#F9D4FA"), hexColor("#86198F"), hexColor("#F0ABFC")),
    Red(hexColor("#FFD5DA"), hexColor("#9F1239"), hexColor("#FDA4AF")),
}

/** A short personal note about a book. */
data class ProfileNote(
    val id: String = java.util.UUID.randomUUID().toString(),
    val text: String,
    val date: LocalDate = LocalDate.now(),
    val swatch: NoteSwatch,
    val isStarred: Boolean = false,
) {
    companion object {
        // Mock data
        fun samples(): List<ProfileNote> = listOf(
            ProfileNote(
                text = "Power is never given freely, it's always taken. The hero's transformation from a boy into a leader is both terrifying and fascinating. What struck me most is how destiny and personal choice blur.",
                date = LocalDate.now().minusDays(2), swatch = NoteSwatch.Yellow, isStarred = true,
            ),
            ProfileNote(
                text = "Even the smallest person can change the course of the future, the journey proves it.",
                date = LocalDate.now().minusDays(9), swatch = NoteSwatch.Indigo,
            ),
            ProfileNote(
                text = "The tragedy of wasted potential. The endless hesitation felt both painful and familiar.",
                date = LocalDate.now().minusDays(16), swatch = NoteSwatch.Green,
            ),
        )
    }
}

// endregion

/** Bold system-number style used on seals and rank badges. */
internal fun boldNumberStyle(size: Int) = TextStyle(fontSize = size.sp, fontWeight = FontWeight.Bold)

// region Sheet

/**
 * Material 3 bottom sheet with a drag handle on the elevated surface. The
 * content receives a `dismiss` callback that animates the sheet away first.
 */
@OptIn(androidx.compose.material3.ExperimentalMaterial3Api::class)
@Composable
internal fun KitSheet(
    onDismiss: () -> Unit,
    skipPartiallyExpanded: Boolean = true,
    content: @Composable androidx.compose.foundation.layout.ColumnScope.(dismiss: () -> Unit) -> Unit,
) {
    val state = androidx.compose.material3.rememberModalBottomSheetState(skipPartiallyExpanded = skipPartiallyExpanded)
    val scope = androidx.compose.runtime.rememberCoroutineScope()
    val dismiss: () -> Unit = {
        scope.launch { state.hide() }.invokeOnCompletion { if (!state.isVisible) onDismiss() }
    }
    androidx.compose.material3.ModalBottomSheet(
        onDismissRequest = onDismiss,
        sheetState = state,
        containerColor = AppTheme.colors.elevated,
        contentColor = AppTheme.colors.foreground,
        dragHandle = { androidx.compose.material3.BottomSheetDefaults.DragHandle(color = AppTheme.colors.foreground(0.3f)) },
    ) {
        content(dismiss)
    }
}

// endregion
