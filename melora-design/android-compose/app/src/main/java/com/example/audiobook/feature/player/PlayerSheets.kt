package com.example.audiobook.feature.player

import androidx.compose.animation.AnimatedContent
import androidx.compose.animation.core.tween
import androidx.compose.animation.fadeIn
import androidx.compose.animation.fadeOut
import androidx.compose.animation.togetherWith
import androidx.compose.foundation.background
import androidx.compose.foundation.gestures.snapping.SnapPosition
import androidx.compose.foundation.gestures.snapping.rememberSnapFlingBehavior
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.BoxWithConstraints
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.PaddingValues
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.heightIn
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.lazy.LazyRow
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.itemsIndexed
import androidx.compose.foundation.lazy.rememberLazyListState
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.material3.HorizontalDivider
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.derivedStateOf
import androidx.compose.runtime.getValue
import androidx.compose.runtime.remember
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.hapticfeedback.HapticFeedbackType
import androidx.compose.ui.platform.LocalHapticFeedback
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import com.example.audiobook.core.AppServices
import com.example.audiobook.designsystem.AppTheme
import com.example.audiobook.designsystem.KitIcon
import com.example.audiobook.designsystem.Spacing
import com.example.audiobook.designsystem.components.Format
import com.example.audiobook.designsystem.pressable
import com.example.audiobook.feature.playerextras.ExtrasSheet
import com.example.audiobook.feature.playerextras.SheetCapsuleButton
import kotlin.math.abs

/** Chapter list; the current chapter shows a pause/play badge. */
@Composable
internal fun ChaptersSheet(onDismiss: () -> Unit) {
    val player = AppServices.player
    val colors = AppTheme.colors
    val chapters = player.book?.chapters.orEmpty()

    ExtrasSheet(title = player.book?.title.orEmpty(), onDismiss = onDismiss) { dismiss ->
        LazyColumn(
            Modifier.fillMaxWidth().height(500.dp),
            contentPadding = PaddingValues(horizontal = Spacing.md),
        ) {
            itemsIndexed(chapters, key = { _, chapter -> chapter.id }) { index, chapter ->
                Row(
                    Modifier
                        .fillMaxWidth()
                        .heightIn(min = 76.dp)
                        .pressable {
                            player.selectChapter(index)
                            dismiss()
                        },
                    verticalAlignment = Alignment.CenterVertically,
                ) {
                    Column(Modifier.weight(1f), verticalArrangement = Arrangement.spacedBy(Spacing.xs)) {
                        Text(chapter.title, style = AppTheme.type.baseMedium, color = colors.foreground)
                        Text(
                            Format.duration(chapter.durationSeconds),
                            style = AppTheme.type.xs,
                            color = colors.foreground(0.6f),
                        )
                    }
                    if (index == player.chapterIndex) {
                        Box(
                            Modifier.size(44.dp).background(colors.primary, CircleShape),
                            contentAlignment = Alignment.Center,
                        ) {
                            KitIcon(
                                if (player.isPlaying) "icon-pause-solid" else "icon-play-solid",
                                size = 16.dp,
                                tint = colors.primaryForeground,
                            )
                        }
                    }
                }
                if (index < chapters.lastIndex) HorizontalDivider(thickness = 0.5.dp, color = colors.border)
            }
        }
    }
}

private val sleepSteps = (1..24).map { it * 5 }
private val tickWidth = 24.dp

/** Sleep timer: a snapping ruler to pick the minutes, then "Start". */
@Composable
internal fun SleepTimerSheet(onDismiss: () -> Unit) {
    val player = AppServices.player
    val colors = AppTheme.colors
    val haptics = LocalHapticFeedback.current
    val listState = rememberLazyListState()
    val selected by remember {
        derivedStateOf {
            val info = listState.layoutInfo
            val center = (info.viewportStartOffset + info.viewportEndOffset) / 2
            info.visibleItemsInfo.minByOrNull { abs(it.offset + it.size / 2 - center) }?.index ?: 3
        }
    }
    val minutes = sleepSteps[selected.coerceIn(sleepSteps.indices)]

    LaunchedEffect(Unit) { listState.scrollToItem(sleepSteps.indexOf(20)) }
    LaunchedEffect(minutes) { haptics.performHapticFeedback(HapticFeedbackType.SegmentTick) }

    ExtrasSheet(title = "Sleep timer", onDismiss = onDismiss) { dismiss ->
        Column(Modifier.fillMaxWidth(), horizontalAlignment = Alignment.CenterHorizontally) {
            AnimatedContent(
                minutes,
                transitionSpec = { fadeIn(tween(150)) togetherWith fadeOut(tween(150)) },
                label = "minutes",
                modifier = Modifier.padding(top = Spacing.xs),
            ) { value ->
                Text("$value min", style = AppTheme.type.title2.copy(fontWeight = FontWeight.Medium), color = colors.foreground)
            }
            BoxWithConstraints(Modifier.fillMaxWidth().padding(top = Spacing.md).height(96.dp)) {
                val side = (maxWidth - tickWidth) / 2
                LazyRow(
                    state = listState,
                    flingBehavior = rememberSnapFlingBehavior(listState, SnapPosition.Center),
                    contentPadding = PaddingValues(horizontal = side),
                    modifier = Modifier.fillMaxWidth(),
                ) {
                    itemsIndexed(sleepSteps) { index, _ ->
                        val isSelected = index == selected
                        Box(Modifier.width(tickWidth).height(96.dp), contentAlignment = Alignment.Center) {
                            Box(
                                Modifier
                                    .width(1.dp)
                                    .height(if (isSelected) 90.dp else 48.dp)
                                    .background(colors.foreground(if (isSelected) 0.9f else 0.25f), CircleShape),
                            )
                        }
                    }
                }
            }
            Box(Modifier.padding(Spacing.md)) {
                SheetCapsuleButton(if (player.sleepDeadline != null) "Turn off" else "Start", filled = true) {
                    player.setSleepTimer(if (player.sleepDeadline != null) null else minutes)
                    dismiss()
                }
            }
        }
    }
}
