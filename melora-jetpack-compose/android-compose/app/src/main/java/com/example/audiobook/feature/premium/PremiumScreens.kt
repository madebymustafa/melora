package com.example.audiobook.feature.premium

import com.example.audiobook.designsystem.components.LightSystemBarIcons
import androidx.compose.animation.AnimatedContent
import androidx.compose.animation.animateColorAsState
import androidx.compose.animation.core.Animatable
import androidx.compose.animation.core.animateFloatAsState
import androidx.compose.animation.core.spring
import androidx.compose.animation.core.tween
import androidx.compose.animation.fadeIn
import androidx.compose.animation.fadeOut
import androidx.compose.animation.togetherWith
import androidx.compose.foundation.Image
import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.WindowInsets
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.navigationBars
import androidx.compose.foundation.layout.offset
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.statusBars
import androidx.compose.foundation.layout.windowInsetsPadding
import androidx.compose.foundation.layout.wrapContentSize
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.verticalScroll
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.saveable.rememberSaveable
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.drawWithContent
import androidx.compose.ui.draw.rotate
import androidx.compose.ui.geometry.CornerRadius
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.geometry.Size
import androidx.compose.ui.graphics.BlendMode
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.CompositingStrategy
import androidx.compose.ui.graphics.graphicsLayer
import androidx.compose.ui.hapticfeedback.HapticFeedbackType
import androidx.compose.ui.layout.ContentScale
import androidx.compose.ui.layout.layout
import androidx.compose.ui.platform.LocalDensity
import androidx.compose.ui.platform.LocalHapticFeedback
import androidx.compose.ui.text.TextStyle
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.unit.Constraints
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import com.example.audiobook.core.AppServices
import com.example.audiobook.designsystem.AppTheme
import com.example.audiobook.designsystem.AudiobookTheme
import com.example.audiobook.designsystem.KitIcon
import com.example.audiobook.designsystem.Spacing
import com.example.audiobook.designsystem.appear
import com.example.audiobook.designsystem.components.kitPainter
import com.example.audiobook.designsystem.hexColor
import com.example.audiobook.designsystem.pressable
import kotlinx.coroutines.delay

// region Plan

/** Subscription options shown on the Get Premium screen. Mock data only. */
private enum class PremiumPlan(
    val title: String,
    val details: List<String>,
    val price: String,
    val originalPrice: String? = null,
) {
    Yearly("Yearly", listOf("Share with friends & family"), "$29.99 / year", "$59.99 / year"),
    Monthly("Monthly", listOf("Individual plan only"), "$4.99 / month"),
    Lifetime("Lifetime", listOf("One-time payment", "Share with friends & family", "Pay once, use forever"), "$199"),
}

// endregion

// region Palette

/**
 * The design shows the premium screens on a fixed dark surface in both
 * appearances; they use the dark theme tokens plus these extras.
 */
private object PremiumPalette {
    val background = hexColor("#0C0C0C")
    val discountFill = hexColor("#FECDD3")
    val discountText = hexColor("#BE123C")
}

// endregion

/**
 * Plan picker. The pay button marks the account as premium (mock purchase)
 * and shows the confirmation, whose button calls [onPurchase]. Connect the
 * pay action to Google Play Billing in your own app.
 */
@Composable
fun GetPremiumScreen(onPurchase: () -> Unit, onClose: () -> Unit) {
    var purchased by rememberSaveable { mutableStateOf(false) }
    AudiobookTheme(darkTheme = true) {
        LightSystemBarIcons()
        AnimatedContent(
            targetState = purchased,
            transitionSpec = { fadeIn(tween(380)) togetherWith fadeOut(tween(240)) },
            modifier = Modifier.fillMaxSize().background(PremiumPalette.background),
            label = "premium",
        ) { done ->
            if (done) {
                PurchaseSuccessContent(onContinue = onPurchase)
            } else {
                PlanPicker(
                    onPay = {
                        AppServices.settings.isPremium = true
                        purchased = true
                    },
                    onClose = onClose,
                )
            }
        }
    }
}

/** "All Set!" confirmation shown after a successful premium purchase. */
@Composable
fun PurchaseSuccessScreen(onContinue: () -> Unit) {
    AudiobookTheme(darkTheme = true) {
        LightSystemBarIcons()
        PurchaseSuccessContent(onContinue)
    }
}

// region Plan picker

@Composable
private fun PlanPicker(onPay: () -> Unit, onClose: () -> Unit) {
    val colors = AppTheme.colors
    val haptics = LocalHapticFeedback.current
    var selected by rememberSaveable { mutableStateOf(PremiumPlan.Yearly) }

    Box(Modifier.fillMaxSize().background(PremiumPalette.background)) {
        Column(
            Modifier
                .fillMaxSize()
                .verticalScroll(rememberScrollState())
                .windowInsetsPadding(WindowInsets.statusBars)
                .windowInsetsPadding(WindowInsets.navigationBars)
                .padding(top = 56.dp, start = Spacing.md, end = Spacing.md, bottom = 48.dp + Spacing.md * 2),
            horizontalAlignment = Alignment.CenterHorizontally,
            verticalArrangement = Arrangement.spacedBy(28.dp),
        ) {
            // Close
            Box(Modifier.fillMaxWidth().height(40.dp).appear(), contentAlignment = Alignment.CenterEnd) {
                Box(
                    Modifier
                        .size(40.dp)
                        .pressable(onClick = onClose)
                        .background(colors.muted, CircleShape),
                    contentAlignment = Alignment.Center,
                ) {
                    KitIcon("xmark", size = 14.dp, tint = colors.foreground)
                }
            }

            // 100 dp glass logo disc; the bitmap includes its soft drop shadow (24 dp on each side).
            Box(Modifier.size(100.dp, 120.dp).appear(50)) {
                Image(
                    kitPainter("premium-logo"),
                    contentDescription = null,
                    contentScale = ContentScale.FillBounds,
                    modifier = Modifier
                        .align(Alignment.TopCenter)
                        .wrapContentSize(Alignment.TopCenter, unbounded = true)
                        .size(148.dp),
                )
            }

            Column(
                Modifier.fillMaxWidth().appear(120),
                horizontalAlignment = Alignment.CenterHorizontally,
                verticalArrangement = Arrangement.spacedBy(Spacing.xs),
            ) {
                Text(
                    "Choose the plan that fits you best",
                    style = TextStyle(fontSize = 18.sp, fontWeight = FontWeight.SemiBold, textAlign = TextAlign.Center),
                    color = colors.foreground(0.9f),
                )
                Text(
                    "Switch or cancel anytime, no commitment",
                    style = TextStyle(fontSize = 14.sp, textAlign = TextAlign.Center),
                    color = colors.foreground(0.7f),
                )
            }

            Box {
                Column(verticalArrangement = Arrangement.spacedBy(Spacing.md)) {
                    PremiumPlan.entries.forEachIndexed { index, plan ->
                        PlanCard(
                            plan = plan,
                            isSelected = plan == selected,
                            modifier = Modifier.appear(200 + index * 80),
                        ) {
                            if (plan != selected) haptics.performHapticFeedback(HapticFeedbackType.SegmentTick)
                            selected = plan
                        }
                    }
                }
                DiscountTag(
                    Modifier
                        .align(Alignment.TopCenter)
                        .offset(y = (-12).dp)
                        .appear(400)
                )
            }
        }

        // Pay
        Box(
            Modifier
                .align(Alignment.BottomCenter)
                .windowInsetsPadding(WindowInsets.navigationBars)
                .padding(horizontal = Spacing.md)
                .padding(bottom = Spacing.md)
                .fillMaxWidth()
                .height(48.dp)
                .appear(500, offset = 30.dp)
                .pressable(onClick = onPay)
                .background(colors.primary, CircleShape),
            contentAlignment = Alignment.Center,
        ) {
            Text("Pay", style = TextStyle(fontSize = 14.sp, fontWeight = FontWeight.Medium), color = colors.primaryForeground)
        }
    }
}

@Composable
private fun DiscountTag(modifier: Modifier = Modifier) {
    Row(
        modifier
            .background(PremiumPalette.discountFill, CircleShape)
            .padding(horizontal = 10.dp, vertical = 4.dp),
        verticalAlignment = Alignment.CenterVertically,
        horizontalArrangement = Arrangement.spacedBy(4.dp),
    ) {
        KitIcon("gift", size = 14.dp, tint = PremiumPalette.discountText)
        Text("For you 50% OFF", style = TextStyle(fontSize = 12.sp), color = PremiumPalette.discountText)
    }
}

@Composable
private fun PlanCard(plan: PremiumPlan, isSelected: Boolean, modifier: Modifier = Modifier, onClick: () -> Unit) {
    val colors = AppTheme.colors
    val shape = RoundedCornerShape(28.dp)
    Row(
        modifier
            .fillMaxWidth()
            .pressable(onClick = onClick)
            .background(colors.elevated, shape)
            .border(0.5.dp, colors.border, shape)
            .padding(start = 20.dp, end = Spacing.md, top = Spacing.md, bottom = Spacing.md),
        horizontalArrangement = Arrangement.spacedBy(Spacing.md),
    ) {
        Column(Modifier.weight(1f), verticalArrangement = Arrangement.spacedBy(Spacing.xs)) {
            Text(
                plan.title,
                style = TextStyle(fontSize = 16.sp, fontWeight = FontWeight.Medium, lineHeight = 24.sp),
                color = colors.foreground,
            )
            plan.details.forEach {
                Text(it, style = TextStyle(fontSize = 13.sp, lineHeight = 16.sp), color = colors.foreground(0.8f))
            }
            Row(horizontalArrangement = Arrangement.spacedBy(Spacing.xs), verticalAlignment = Alignment.CenterVertically) {
                Text(
                    plan.price,
                    style = TextStyle(fontSize = 14.sp, fontWeight = FontWeight.SemiBold, lineHeight = 20.sp),
                    color = colors.foreground(0.9f),
                )
                plan.originalPrice?.let {
                    Text(
                        it,
                        style = TextStyle(fontSize = 13.sp, fontWeight = FontWeight.SemiBold, lineHeight = 20.sp),
                        color = colors.foreground(0.5f),
                    )
                }
            }
        }
        Check(isSelected)
    }
}

/** Selection indicator: filled circle with a check when selected. */
@Composable
private fun Check(selected: Boolean) {
    val colors = AppTheme.colors
    val fill by animateColorAsState(if (selected) colors.primary else colors.background, label = "check-fill")
    val stroke by animateColorAsState(if (selected) colors.primary else colors.border, label = "check-border")
    val mark by animateFloatAsState(if (selected) 1f else 0f, spring(0.78f, 130f), label = "check-mark")
    Box(
        Modifier
            .size(24.dp)
            .background(fill, CircleShape)
            .border(1.dp, stroke, CircleShape),
        contentAlignment = Alignment.Center,
    ) {
        KitIcon(
            "checkmark",
            Modifier.graphicsLayer {
                val s = 0.2f + 0.8f * mark
                scaleX = s; scaleY = s
                alpha = mark.coerceIn(0f, 1f)
            },
            size = 14.dp,
            tint = colors.primaryForeground,
        )
    }
}

// endregion

// region Purchase success

private data class ConfettiPiece(val emoji: String, val cx: Float, val cy: Float, val size: Float, val rotation: Float)

/** Emoji centers measured in the 370 × 353 card coordinate space of the design. */
private val confetti = listOf(
    ConfettiPiece("🚀", 36f, 131.5f, 36f, -30f),
    ConfettiPiece("🎉", 84f, 46.5f, 36f, -15f),
    ConfettiPiece("🔖", 86f, 112f, 36f, 15f),
    ConfettiPiece("🎉", 280f, 47.5f, 36f, -15f),
    ConfettiPiece("🎉", 287f, 288.5f, 36f, -15f),
    ConfettiPiece("🎉", 97.5f, 222f, 72f, -60f),
    ConfettiPiece("🎉", 281f, 182f, 96f, -4.6f),
)

/**
 * "All Set!" — the artwork (glass capsules, glow, confirmation seal) is a
 * bitmap from the design; the party emoji are live text laid over it. The art
 * fades and scales in, then the title, message and button follow.
 */
@Composable
private fun PurchaseSuccessContent(onContinue: () -> Unit) {
    val colors = AppTheme.colors
    val haptics = LocalHapticFeedback.current
    val art = remember { Animatable(0f) }
    LaunchedEffect(Unit) {
        delay(100)
        haptics.performHapticFeedback(HapticFeedbackType.Confirm)
        art.animateTo(1f, spring(dampingRatio = 0.8f, stiffness = 62f))
    }

    Box(Modifier.fillMaxSize().background(PremiumPalette.background)) {
        Column(
            Modifier
                .fillMaxSize()
                .windowInsetsPadding(WindowInsets.statusBars)
                .windowInsetsPadding(WindowInsets.navigationBars)
                .padding(top = 56.dp, bottom = Spacing.md + 48.dp + Spacing.md),
            horizontalAlignment = Alignment.CenterHorizontally,
            verticalArrangement = Arrangement.spacedBy(28.dp, Alignment.CenterVertically),
        ) {
            SuccessArt(
                Modifier.graphicsLayer {
                    val s = 0.92f + 0.08f * art.value
                    scaleX = s; scaleY = s
                    alpha = art.value.coerceIn(0f, 1f)
                }
            )
            Column(
                Modifier.fillMaxWidth().padding(horizontal = Spacing.md),
                horizontalAlignment = Alignment.CenterHorizontally,
                verticalArrangement = Arrangement.spacedBy(Spacing.xs),
            ) {
                Text(
                    "All Set!",
                    style = TextStyle(fontSize = 18.sp, fontWeight = FontWeight.SemiBold, lineHeight = 28.sp),
                    color = colors.foreground(0.9f),
                    modifier = Modifier.appear(550),
                )
                Text(
                    "Your subscription is confirmed.\nHappy listening! 🎧",
                    style = TextStyle(fontSize = 14.sp, lineHeight = 22.sp, textAlign = TextAlign.Center),
                    color = colors.foreground(0.7f),
                    modifier = Modifier.appear(650),
                )
            }
        }

        Box(
            Modifier
                .align(Alignment.BottomCenter)
                .windowInsetsPadding(WindowInsets.navigationBars)
                .padding(horizontal = Spacing.md)
                .padding(bottom = Spacing.md)
                .fillMaxWidth()
                .height(48.dp)
                .appear(900)
                .pressable(onClick = onContinue)
                .background(colors.primary, CircleShape),
            contentAlignment = Alignment.Center,
        ) {
            Text("Start Listening", style = TextStyle(fontSize = 14.sp, fontWeight = FontWeight.Medium), color = colors.primaryForeground)
        }
    }
}

/** 370 × 353 card; the 402 × 698 artwork overflows it exactly as in the design. */
@Composable
private fun SuccessArt(modifier: Modifier = Modifier) {
    val density = LocalDensity.current
    Box(modifier.wrapContentSize(unbounded = true).size(370.dp, 353.dp)) {
        Image(
            kitPainter("purchase-success-art"),
            contentDescription = null,
            contentScale = ContentScale.FillBounds,
            modifier = Modifier.cardFrame(-16f, -53.5f, 402f, 698.33f),
        )
        // Confetti, kept out of the dark core (168 × 228 capsule at 101, 62.5).
        Box(
            Modifier
                .size(370.dp, 353.dp)
                .graphicsLayer { compositingStrategy = CompositingStrategy.Offscreen }
                .drawWithContent {
                    drawContent()
                    val w = 168.dp.toPx()
                    drawRoundRect(
                        color = Color.Black,
                        topLeft = Offset(101.dp.toPx(), 62.5.dp.toPx()),
                        size = Size(w, 228.dp.toPx()),
                        cornerRadius = CornerRadius(w / 2),
                        blendMode = BlendMode.Clear,
                    )
                },
        ) {
            confetti.forEach { piece ->
                Box(
                    Modifier
                        .cardFrame(piece.cx - piece.size, piece.cy - piece.size, piece.size * 2, piece.size * 2)
                        .rotate(piece.rotation),
                    contentAlignment = Alignment.Center,
                ) {
                    Text(piece.emoji, style = TextStyle(fontSize = with(density) { piece.size.dp.toSp() }))
                }
            }
        }
    }
}

/** Places the element at card position ([x], [y]) with a fixed size; it may overflow the card. */
private fun Modifier.cardFrame(x: Float, y: Float, w: Float, h: Float): Modifier = layout { measurable, _ ->
    val placeable = measurable.measure(Constraints.fixed(w.dp.roundToPx(), h.dp.roundToPx()))
    layout(0, 0) { placeable.place(x.dp.roundToPx(), y.dp.roundToPx()) }
}

// endregion
