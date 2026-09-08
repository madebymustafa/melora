package com.example.audiobook.feature.player

import androidx.compose.animation.AnimatedContent
import androidx.compose.animation.core.tween
import androidx.compose.animation.fadeIn
import androidx.compose.animation.fadeOut
import androidx.compose.animation.togetherWith
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material3.LinearProgressIndicator
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.StrokeCap
import androidx.compose.ui.hapticfeedback.HapticFeedbackType
import androidx.compose.ui.platform.LocalHapticFeedback
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.unit.dp
import com.example.audiobook.core.AppServices
import com.example.audiobook.designsystem.AppTheme
import com.example.audiobook.designsystem.KitIcon
import com.example.audiobook.designsystem.Spacing
import com.example.audiobook.designsystem.components.BookCover
import com.example.audiobook.designsystem.components.Format
import com.example.audiobook.designsystem.glass
import com.example.audiobook.designsystem.pressable

/** Compact glass player floating above the tab bar. Tap to open the full player. */
@Composable
fun MiniPlayer(modifier: Modifier = Modifier, onOpen: () -> Unit) {
    val player = AppServices.player
    val book = player.book ?: return
    val colors = AppTheme.colors
    val haptics = LocalHapticFeedback.current
    val shape = RoundedCornerShape(20.dp)

    Box(
        modifier
            .fillMaxWidth()
            .height(64.dp)
            .pressable(onClick = onOpen)
            .glass(shape, strong = true),
    ) {
        Row(
            Modifier.fillMaxWidth().padding(horizontal = Spacing.sm).align(Alignment.Center),
            verticalAlignment = Alignment.CenterVertically,
            horizontalArrangement = Arrangement.spacedBy(Spacing.sm),
        ) {
            BookCover(book, width = 40.dp, cornerRadius = 6.dp)
            Column(Modifier.weight(1f)) {
                Text(book.title, style = AppTheme.type.smMedium, color = colors.foreground, maxLines = 1, overflow = TextOverflow.Ellipsis)
                Text(
                    "${Format.clock(player.duration - player.currentTime)} left",
                    style = AppTheme.type.xs,
                    color = colors.foreground(0.6f),
                )
            }
            Box(
                Modifier.size(40.dp).pressable {
                    haptics.performHapticFeedback(HapticFeedbackType.LongPress)
                    player.togglePlayPause()
                },
                contentAlignment = Alignment.Center,
            ) {
                AnimatedContent(player.isPlaying, transitionSpec = { fadeIn(tween(150)) togetherWith fadeOut(tween(150)) }, label = "play") { playing ->
                    KitIcon(if (playing) "pause.fill" else "play.fill", size = 22.dp, tint = colors.foreground)
                }
            }
            Box(Modifier.size(40.dp).pressable { player.skip(15.0) }, contentAlignment = Alignment.Center) {
                KitIcon("goforward.15", size = 22.dp, tint = colors.foreground)
            }
        }
        LinearProgressIndicator(
            progress = { player.progress },
            modifier = Modifier.align(Alignment.BottomCenter).fillMaxWidth().padding(horizontal = 20.dp).padding(bottom = 4.dp).height(2.dp),
            color = colors.foreground(0.8f),
            trackColor = colors.foreground(0.12f),
            strokeCap = StrokeCap.Round,
            gapSize = 0.dp,
            drawStopIndicator = {},
        )
    }
}
