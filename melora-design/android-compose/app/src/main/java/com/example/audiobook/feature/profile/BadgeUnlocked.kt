package com.example.audiobook.feature.profile

import androidx.compose.animation.core.Animatable
import androidx.compose.animation.core.Spring
import androidx.compose.animation.core.spring
import androidx.compose.animation.core.tween
import androidx.compose.foundation.Canvas
import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.WindowInsets
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.offset
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.systemBars
import androidx.compose.foundation.layout.windowInsetsPadding
import androidx.compose.foundation.layout.imePadding
import androidx.compose.material3.TextButton
import com.example.audiobook.app.LocalNavigator
import com.example.audiobook.designsystem.components.AppScreen
import com.example.audiobook.designsystem.components.TitleStyle
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableFloatStateOf
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.runtime.withFrameNanos
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.geometry.CornerRadius
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.geometry.Size
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.graphicsLayer
import androidx.compose.ui.graphics.drawscope.rotateRad
import androidx.compose.ui.graphics.drawscope.translate
import androidx.compose.ui.hapticfeedback.HapticFeedbackType
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.platform.LocalDensity
import androidx.compose.ui.platform.LocalHapticFeedback
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.unit.dp
import com.example.audiobook.designsystem.AppTheme
import com.example.audiobook.designsystem.KitIcon
import com.example.audiobook.designsystem.Spacing
import com.example.audiobook.designsystem.pressable
import com.example.audiobook.designsystem.reduceMotion
import kotlinx.coroutines.delay
import kotlinx.coroutines.launch
import kotlin.math.cos
import kotlin.math.exp
import kotlin.math.max
import kotlin.math.sin

/** Celebration for a newly earned badge, shown on its own (full screen). */
@Composable
fun BadgeUnlockedScreen(onClose: () -> Unit) {
    BadgeUnlockedContent(
        badge = ProfileBadge.sciFiVoyager,
        onClose = onClose,
        modifier = Modifier
            .fillMaxSize()
            .background(AppTheme.colors.elevated)
            .windowInsetsPadding(WindowInsets.systemBars),
    )
}

/** Badge celebration in a bottom sheet (from the goals screen). */
@Composable
internal fun BadgeUnlockedSheet(badge: ProfileBadge, onDismiss: () -> Unit) {
    KitSheet(onDismiss = onDismiss) { dismiss ->
        BadgeUnlockedContent(badge, onClose = dismiss, modifier = Modifier.fillMaxWidth().height(640.dp))
    }
}

/**
 * The badge pops in with a glow, a confetti burst and a success haptic;
 * Share opens the share sheet.
 */
@Composable
internal fun BadgeUnlockedContent(badge: ProfileBadge, onClose: () -> Unit, modifier: Modifier = Modifier) {
    val context = LocalContext.current
    val haptics = LocalHapticFeedback.current
    val reduce = reduceMotion()
    val reveal = remember { Animatable(0f) }
    var burst by remember { mutableStateOf(false) }
    LaunchedEffect(Unit) {
        delay(300)
        haptics.performHapticFeedback(HapticFeedbackType.Confirm)
        burst = true
        launch {
            if (reduce) reveal.animateTo(1f, tween(300))
            else reveal.animateTo(1f, spring(dampingRatio = 0.6f, stiffness = Spring.StiffnessLow))
        }
    }
    val r = reveal.value
    val shown = r.coerceIn(0f, 1f)
    val colors = AppTheme.colors

    Column(modifier.padding(Spacing.md), horizontalAlignment = Alignment.CenterHorizontally) {
        SheetHeader("Badge Unlocked!", onClose)
        Spacer(Modifier.weight(1f))
        Box(
            Modifier
                .fillMaxWidth()
                .height(280.dp),
            contentAlignment = Alignment.Center,
        ) {
            if (burst && !reduce) ConfettiBurst(Modifier.fillMaxSize())
            BadgeArt(
                badge, size = 220.dp,
                modifier = Modifier.graphicsLayer {
                    val s = 0.2f + 0.8f * r
                    scaleX = s; scaleY = s
                    rotationZ = if (reduce) 0f else -25f * (1f - r)
                    alpha = shown
                },
            )
            BadgeLabel(
                badge.name,
                style = AppTheme.type.lg,
                modifier = Modifier
                    .offset(y = 92.dp)
                    .graphicsLayer {
                        val s = 0.6f + 0.4f * r
                        scaleX = s; scaleY = s
                        alpha = shown
                    },
            )
        }
        Spacer(Modifier.height(Spacing.lg))
        Text(
            "You've just earned the ${badge.name} badge. ${badge.message}",
            style = AppTheme.type.base,
            color = colors.foreground(0.8f),
            textAlign = TextAlign.Center,
            modifier = Modifier.graphicsLayer {
                alpha = shown
                translationY = (1f - shown) * 12.dp.toPx()
            },
        )
        Spacer(Modifier.weight(2f))
        Column(
            Modifier.graphicsLayer {
                alpha = shown
                translationY = (1f - shown) * 20.dp.toPx()
            },
            verticalArrangement = Arrangement.spacedBy(Spacing.sm),
        ) {
            Row(
                Modifier
                    .fillMaxWidth()
                    .height(48.dp)
                    .pressable { shareText(context, "I just unlocked the ${badge.name} badge!") }
                    .background(colors.primary, CircleShape),
                horizontalArrangement = Arrangement.spacedBy(Spacing.xs, Alignment.CenterHorizontally),
                verticalAlignment = Alignment.CenterVertically,
            ) {
                KitIcon("lucide-upload", size = 16.dp, tint = colors.primaryForeground)
                Text("Share", style = AppTheme.type.smMedium, color = colors.primaryForeground)
            }
            Box(
                Modifier
                    .fillMaxWidth()
                    .height(48.dp)
                    .pressable(onClick = onClose)
                    .border(1.dp, colors.border, CircleShape),
                contentAlignment = Alignment.Center,
            ) {
                Text("Continue", style = AppTheme.type.smMedium, color = colors.foreground(0.8f))
            }
        }
    }
}

// region Confetti

private class ConfettiPiece(
    val angle: Double,
    val speed: Double,
    val size: Double,
    val spin: Double,
    val colorIndex: Int,
    val isRound: Boolean,
)

private val confettiPieces: List<ConfettiPiece> = run {
    var seed = 7UL
    fun next(): Double {
        seed = seed * 6_364_136_223_846_793_005UL + 1_442_695_040_888_963_407UL
        return (seed shr 33).toDouble() / (1UL shl 31).toDouble()
    }
    List(70) {
        ConfettiPiece(
            angle = next() * 2 * Math.PI,
            speed = 140 + next() * 220,
            size = 6 + next() * 7,
            spin = (next() - 0.5) * 14,
            colorIndex = (next() * 5).toInt() % 5,
            isRound = next() > 0.7,
        )
    }
}

/** One-shot confetti burst, fading out after about three seconds. */
@Composable
private fun ConfettiBurst(modifier: Modifier) {
    val colors = AppTheme.colors
    val palette = listOf(colors.star, colors.successBright, colors.destructive, colors.foreground, colors.info)
    var t by remember { mutableFloatStateOf(0f) }
    LaunchedEffect(Unit) {
        val start = withFrameNanos { it }
        while (t < 3.2f) {
            t = withFrameNanos { (it - start) / 1_000_000_000f }
        }
    }
    val density = LocalDensity.current.density
    Canvas(modifier) {
        if (t >= 3.2f) return@Canvas
        val fade = (1 - max(0.0, (t - 1.8) / 1.4)).toFloat()
        val drag = 1 - exp(-2.2 * t)
        for (piece in confettiPieces) {
            val x = size.width / 2 + (cos(piece.angle) * piece.speed * drag).toFloat() * density
            val y = size.height / 2 + ((sin(piece.angle) * piece.speed * drag) + 260 * t * t * 0.5).toFloat() * density
            val w = (piece.size * density).toFloat()
            val color: Color = palette[piece.colorIndex].copy(alpha = fade)
            translate(x, y) {
                rotateRad((piece.spin * t).toFloat(), pivot = Offset.Zero) {
                    if (piece.isRound) {
                        drawOval(color, topLeft = Offset(-w / 2, -w / 4), size = Size(w, w / 2))
                    } else {
                        drawRoundRect(color, topLeft = Offset(-w / 2, -w / 4), size = Size(w, w / 2), cornerRadius = CornerRadius(1.5f * density))
                    }
                }
            }
        }
    }
}

// endregion

/** The note editor on its own (debug gallery). */
@Composable
fun AddNoteDemoScreen() {
    val nav = LocalNavigator.current
    var text by remember { mutableStateOf("") }
    var swatch by remember { mutableStateOf(NoteSwatch.Yellow) }
    val canSave = text.isNotBlank()
    AppScreen(
        title = "Add Note",
        titleStyle = TitleStyle.Inline,
        actions = {
            TextButton(enabled = canSave, onClick = { nav.pop() }) {
                Text("Done", style = AppTheme.type.lgMedium, color = AppTheme.colors.foreground(if (canSave) 1f else 0.4f))
            }
        },
    ) { padding ->
        NoteEditor(
            text = text,
            onText = { text = it },
            swatch = swatch,
            onSwatch = { swatch = it },
            modifier = Modifier
                .fillMaxSize()
                .padding(padding)
                .imePadding(),
        )
    }
}
