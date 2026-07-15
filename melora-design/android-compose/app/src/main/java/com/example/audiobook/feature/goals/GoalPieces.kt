package com.example.audiobook.feature.goals

import com.example.audiobook.designsystem.components.AppSlider
import androidx.compose.animation.AnimatedContent
import androidx.compose.animation.core.Animatable
import androidx.compose.animation.core.spring
import androidx.compose.animation.fadeIn
import androidx.compose.animation.fadeOut
import androidx.compose.animation.togetherWith
import androidx.compose.foundation.Canvas
import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.BoxWithConstraints
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.offset
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.requiredSize
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material3.SliderDefaults
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableFloatStateOf
import androidx.compose.runtime.mutableIntStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.draw.rotate
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.geometry.Size
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.StrokeCap
import androidx.compose.ui.graphics.drawscope.DrawScope
import androidx.compose.ui.graphics.drawscope.Stroke
import androidx.compose.ui.hapticfeedback.HapticFeedbackType
import androidx.compose.ui.layout.onSizeChanged
import androidx.compose.ui.platform.LocalDensity
import androidx.compose.ui.platform.LocalHapticFeedback
import androidx.compose.ui.text.TextStyle
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import com.example.audiobook.designsystem.AppTheme
import com.example.audiobook.designsystem.KitIcon
import com.example.audiobook.designsystem.Radius
import com.example.audiobook.designsystem.Spacing
import com.example.audiobook.designsystem.components.Format
import com.example.audiobook.designsystem.components.KitImage
import com.example.audiobook.designsystem.hexColor
import com.example.audiobook.designsystem.pressable
import com.example.audiobook.feature.profile.KitSheet
import com.example.audiobook.feature.profile.SegmentedPicker
import com.example.audiobook.feature.profile.SheetHeader
import kotlinx.coroutines.delay

// region Progress hero

private class HeroCover(val name: String, val w: Float, val h: Float, val angle: Float, val x: Float, val y: Float)

private val heroCovers = listOf(
    HeroCover("cover-1984", 84f, 100f, 22f, 321f, 102f),
    HeroCover("cover-dune", 96f, 114f, 12f, 229.5f, 82f),
    HeroCover("cover-the-two-towers", 88f, 112f, -14f, 148.5f, 97.5f),
    HeroCover("cover-ikigai", 80f, 100f, -20f, 92.5f, 138f),
)

/**
 * Half-arc progress hero: translucent glass rings, fanned book covers, emoji
 * and soft glows behind a dark core that shows the completed percentage,
 * wrapped by a white progress arc. The lower half fades into the card.
 */
@Composable
internal fun GoalProgressHero(progress: Float) {
    val colors = AppTheme.colors
    val cardFill = if (colors.isDark) hexColor("#1A1B1F") else Color.White
    val shape = RoundedCornerShape(Radius.lg)
    val shown = remember { Animatable(0f) }
    LaunchedEffect(progress) {
        delay(200)
        shown.animateTo(progress.coerceIn(0f, 1f), spring(dampingRatio = 0.85f, stiffness = 40f))
    }

    Box(
        Modifier
            .fillMaxWidth()
            .height(198.dp)
            .clip(shape)
            .background(cardFill)
            .border(0.5.dp, colors.border, shape),
        contentAlignment = Alignment.TopCenter,
    ) {
        // The artwork is laid out on the 370 dp design canvas and stays centered
        // while the card itself fills the available width.
        Box(Modifier.requiredSize(370.dp, 198.dp)) {
            Canvas(Modifier.fillMaxSize()) {
                glow(hexColor("#F472B6"), 10f, 103f, 146f, 122f)
                glow(hexColor("#38BDF8"), 117f, 9f, 132f, 64f)
                glow(hexColor("#FB923C"), 227f, 83f, 116f, 95f)
                glassRing(435f, 34f)
                glassRing(363f, 28f)
            }
            Emoji("📮", 34, 36f, 131f)
            Emoji("🧠", 28, 84f, 46f)
            Emoji("🔖", 28, 339f, 111f)
            Emoji("📕", 28, 280f, 47f)
            heroCovers.forEach { cover ->
                KitImage(
                    cover.name,
                    Modifier
                        .centeredAt(cover.x, cover.y, cover.w, cover.h)
                        .rotate(cover.angle)
                        .clip(RoundedCornerShape(6.dp)),
                )
            }
            Canvas(Modifier.fillMaxSize()) {
                glassRing(305f, 22f)
                val d = density
                // Dark core.
                drawCircle(Color.Black.copy(alpha = 0.88f), radius = 86.5f * d, center = Offset(189f * d, 169.5f * d))
                // Half-arc track and progress.
                val arcSize = Size(191f * d, 191f * d)
                val topLeft = Offset((189f - 95.5f) * d, (169.5f - 95.5f) * d)
                val stroke = Stroke(width = 6f * d, cap = StrokeCap.Round)
                drawArc(Color.White.copy(alpha = 0.22f), 180f, 180f, false, topLeft, arcSize, style = stroke)
                drawArc(Color.White, 180f, 180f * shown.value, false, topLeft, arcSize, style = stroke)
            }
            Column(
                Modifier.centeredAt(189f, 144f, 120f, 60f),
                horizontalAlignment = Alignment.CenterHorizontally,
                verticalArrangement = Arrangement.spacedBy(Spacing.xxs, Alignment.CenterVertically),
            ) {
                AnimatedContent(
                    targetState = Math.round(progress * 100),
                    transitionSpec = { fadeIn() togetherWith fadeOut() },
                    label = "percent",
                ) { value ->
                    Text("$value%", style = TextStyle(fontSize = 28.sp, fontWeight = FontWeight.SemiBold), color = Color.White)
                }
                Text("Completed", style = AppTheme.type.xs, color = Color.White.copy(alpha = 0.7f))
            }
        }
        Box(
            Modifier
                .align(Alignment.BottomCenter)
                .fillMaxWidth()
                .height(80.dp)
                .background(Brush.verticalGradient(listOf(cardFill.copy(alpha = 0f), cardFill))),
        )
    }
}

/** Soft colored glow (a radial gradient ellipse). */
private fun DrawScope.glow(color: Color, x: Float, y: Float, w: Float, h: Float) {
    val d = density
    val pad = 24f * d
    val topLeft = Offset(x * d - pad, y * d - pad)
    val size = Size(w * d + pad * 2, h * d + pad * 2)
    val center = Offset(topLeft.x + size.width / 2, topLeft.y + size.height / 2)
    drawOval(
        brush = Brush.radialGradient(
            listOf(color.copy(alpha = 0.5f), color.copy(alpha = 0.25f), Color.Transparent),
            center = center,
            radius = maxOf(size.width, size.height) / 2,
        ),
        topLeft = topLeft,
        size = size,
    )
}

/** A thin band of clear glass centered at the hero's ring origin. */
private fun DrawScope.glassRing(diameter: Float, width: Float) {
    val d = density
    val center = Offset(189f * d, 176.5f * d)
    val outer = diameter / 2 * d
    val mid = outer - width / 2 * d
    drawCircle(Color.White.copy(alpha = 0.07f), radius = mid, center = center, style = Stroke(width * d))
    drawCircle(Color.White.copy(alpha = 0.28f), radius = outer - 0.5f * d, center = center, style = Stroke(1f * d))
    drawCircle(Color.White.copy(alpha = 0.12f), radius = outer - width * d + 0.5f * d, center = center, style = Stroke(1f * d))
}

@Composable
private fun Emoji(text: String, size: Int, x: Float, y: Float) {
    Box(Modifier.centeredAt(x, y, size * 1.6f, size * 1.6f), contentAlignment = Alignment.Center) {
        Text(text, style = TextStyle(fontSize = size.sp))
    }
}

// endregion

// region Set goal sheet

private val durations = listOf(30, 90, 180, 365)

/**
 * Sheet to set a goal: a Period / Daily switch, then either a duration with a
 * number of books or a number of listening minutes per day.
 */
@Composable
internal fun SetGoalSheet(
    books: Int,
    days: Int,
    minutes: Int,
    initialTab: Int,
    onConfirm: (books: Int, days: Int, minutes: Int) -> Unit,
    onDismiss: () -> Unit,
) {
    KitSheet(onDismiss = onDismiss) { dismiss ->
        val haptics = LocalHapticFeedback.current
        var tab by remember { mutableIntStateOf(initialTab) }
        var draftBooks by remember { mutableFloatStateOf(books.toFloat()) }
        var draftDays by remember { mutableIntStateOf(days) }
        var draftMinutes by remember { mutableFloatStateOf(minutes.toFloat()) }
        val colors = AppTheme.colors

        Column(
            Modifier
                .fillMaxWidth()
                .height(460.dp)
                .padding(Spacing.md),
            verticalArrangement = Arrangement.spacedBy(Spacing.lg),
        ) {
            SheetHeader("Set Your Goal", dismiss)
            GoalTabs(tab, { tab = it }, Modifier.width(180.dp))
            AnimatedContent(
                targetState = tab,
                transitionSpec = { fadeIn() togetherWith fadeOut() },
                label = "goal-form",
            ) { current ->
                if (current == 0) {
                    Column(verticalArrangement = Arrangement.spacedBy(Spacing.lg)) {
                        Column(verticalArrangement = Arrangement.spacedBy(Spacing.sm)) {
                            Text("Choose Duration", style = AppTheme.type.sm, color = colors.foreground(0.7f))
                            SegmentedPicker(
                                options = durations.map { "$it Days" },
                                selectedIndex = durations.indexOf(draftDays).coerceAtLeast(0),
                                onSelect = { draftDays = durations[it] },
                                modifier = Modifier.fillMaxWidth(),
                            )
                        }
                        SliderBlock("Number of Books", draftBooks, 1f..100f, step = 1f, onValue = {
                            if (it.toInt() != draftBooks.toInt()) haptics.performHapticFeedback(HapticFeedbackType.SegmentFrequentTick)
                            draftBooks = it
                        }) {
                            KitIcon("lucide-book-open", size = 16.dp, tint = Color.White)
                            Text("${draftBooks.toInt()} Books", style = AppTheme.type.smMedium, color = Color.White)
                        }
                    }
                } else {
                    SliderBlock("Minutes per Day", draftMinutes, 5f..240f, step = 5f, onValue = {
                        if (it.toInt() != draftMinutes.toInt()) haptics.performHapticFeedback(HapticFeedbackType.SegmentFrequentTick)
                        draftMinutes = it
                    }) {
                        KitIcon("lucide-clock", size = 16.dp, tint = Color.White)
                        Text(Format.duration(draftMinutes.toInt() * 60), style = AppTheme.type.smMedium, color = Color.White)
                    }
                }
            }
            Spacer(Modifier.weight(1f))
            Box(
                Modifier
                    .fillMaxWidth()
                    .height(48.dp)
                    .pressable {
                        onConfirm(draftBooks.toInt(), draftDays, draftMinutes.toInt())
                        dismiss()
                    }
                    .background(colors.primary, CircleShape),
                contentAlignment = Alignment.Center,
            ) {
                Text("Confirm Goal", style = AppTheme.type.smMedium, color = colors.primaryForeground)
            }
        }
    }
}

@Composable
private fun SliderBlock(
    title: String,
    value: Float,
    range: ClosedFloatingPointRange<Float>,
    step: Float,
    onValue: (Float) -> Unit,
    bubble: @Composable () -> Unit,
) {
    val colors = AppTheme.colors
    val fraction = (value - range.start) / (range.endInclusive - range.start)
    Column(verticalArrangement = Arrangement.spacedBy(Spacing.sm)) {
        Text(title, style = AppTheme.type.sm, color = colors.foreground(0.7f))
        BoxWithConstraints(
            Modifier
                .fillMaxWidth()
                .height(40.dp),
        ) {
            val track = maxWidth - 32.dp
            var bubbleWidth by remember { mutableFloatStateOf(0f) }
            val density = LocalDensity.current
            val centerX = 16.dp + track * fraction
            val half = with(density) { (bubbleWidth / 2).toDp() }
            Row(
                Modifier
                    .offset(x = (centerX - half).coerceIn(0.dp, maxWidth - half * 2))
                    .height(40.dp)
                    .onSizeChanged { bubbleWidth = it.width.toFloat() }
                    .background(hexColor("#3B2A7A"), CircleShape)
                    .border(0.5.dp, Color.White.copy(alpha = 0.25f), CircleShape)
                    .padding(horizontal = Spacing.md),
                verticalAlignment = Alignment.CenterVertically,
                horizontalArrangement = Arrangement.spacedBy(Spacing.xs),
            ) { bubble() }
        }
        AppSlider(
            value = value,
            onValueChange = onValue,
            valueRange = range,
            steps = ((range.endInclusive - range.start) / step).toInt() - 1,
            color = colors.foreground,
            trackColor = colors.foreground(0.2f),
        )
        Row {
            Text("🐌", style = TextStyle(fontSize = 16.sp), modifier = Modifier.weight(1f))
            Text("🧠", style = TextStyle(fontSize = 16.sp))
        }
    }
}

// endregion
