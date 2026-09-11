package com.example.audiobook.feature.reviews

import androidx.compose.animation.AnimatedContent
import androidx.compose.animation.core.tween
import androidx.compose.animation.fadeIn
import androidx.compose.animation.fadeOut
import androidx.compose.animation.togetherWith
import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.clickable
import androidx.compose.foundation.interaction.MutableInteractionSource
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableIntStateOf
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.graphicsLayer
import androidx.compose.ui.hapticfeedback.HapticFeedbackType
import androidx.compose.ui.platform.LocalHapticFeedback
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import com.example.audiobook.designsystem.AppTheme
import com.example.audiobook.designsystem.Radius
import com.example.audiobook.designsystem.Spacing
import com.example.audiobook.designsystem.hexColor
import com.example.audiobook.designsystem.pressable
import kotlinx.coroutines.delay

/** "Enjoying your listening journey?" store rating prompt, shown as a centered dialog over a dimmed screen. */
@Composable
fun AppRatingScreen(onClose: () -> Unit) {
    val colors = AppTheme.colors
    val haptics = LocalHapticFeedback.current
    var rating by remember { mutableIntStateOf(5) }
    var thanked by remember { mutableStateOf(false) }

    LaunchedEffect(thanked) {
        if (thanked) {
            haptics.performHapticFeedback(HapticFeedbackType.Confirm)
            delay(1100)
            onClose()
        }
    }

    Box(
        Modifier
            .fillMaxSize()
            .background(Color.Black.copy(alpha = 0.6f))
            .clickable(interactionSource = remember { MutableInteractionSource() }, indication = null) {},
        contentAlignment = Alignment.Center,
    ) {
        val shape = RoundedCornerShape(Radius.xl)
        Column(
            Modifier
                .padding(horizontal = Spacing.xl)
                .fillMaxWidth()
                .background(colors.elevated, shape)
                .border(0.5.dp, colors.border, shape)
                .padding(Spacing.lg),
            horizontalAlignment = Alignment.CenterHorizontally,
            verticalArrangement = Arrangement.spacedBy(Spacing.lg),
        ) {
            AnimatedContent(thanked, transitionSpec = { fadeIn(tween(250)) togetherWith fadeOut(tween(150)) }, label = "title") { done ->
                Text(
                    if (done) "Thank you!" else "Enjoying your\nlistening journey?",
                    fontSize = 28.sp,
                    lineHeight = 34.sp,
                    fontWeight = FontWeight.Medium,
                    color = colors.foreground,
                    textAlign = TextAlign.Center,
                    modifier = Modifier.fillMaxWidth(),
                )
            }

            StarRatingInput(rating = rating, onRatingChange = { rating = it }, size = 34.dp, spacing = 4.dp, filledColor = hexColor("#F48B3E"))

            AnimatedContent(thanked, transitionSpec = { fadeIn(tween(250)) togetherWith fadeOut(tween(150)) }, label = "body") { done ->
                Text(
                    if (done) "Your feedback means a lot to us."
                    else "If you're having a good experience, would you mind rating us on Google Play? It only takes a few seconds and helps us a lot.",
                    style = AppTheme.type.base,
                    color = colors.foreground(0.8f),
                    textAlign = TextAlign.Center,
                    modifier = Modifier.fillMaxWidth(),
                )
            }

            Column(
                Modifier.graphicsLayer { alpha = if (thanked) 0.4f else 1f },
                horizontalAlignment = Alignment.CenterHorizontally,
                verticalArrangement = Arrangement.spacedBy(Spacing.sm),
            ) {
                Box(
                    Modifier
                        .fillMaxWidth()
                        .height(48.dp)
                        .pressable(enabled = !thanked) { thanked = true }
                        .background(colors.primary, CircleShape),
                    contentAlignment = Alignment.Center,
                ) {
                    Text("Rate Now", style = AppTheme.type.baseMedium, color = colors.primaryForeground)
                }
                Box(
                    Modifier
                        .fillMaxWidth()
                        .height(48.dp)
                        .pressable(enabled = !thanked, onClick = onClose)
                        .border(1.dp, colors.border, CircleShape),
                    contentAlignment = Alignment.Center,
                ) {
                    Text("Maybe later", style = AppTheme.type.baseMedium, color = colors.foreground(0.7f))
                }
                Box(
                    Modifier
                        .height(40.dp)
                        .pressable(enabled = !thanked, onClick = onClose),
                    contentAlignment = Alignment.Center,
                ) {
                    Text("No, Thanks", style = AppTheme.type.baseMedium, color = colors.foreground)
                }
            }
        }
    }
}
