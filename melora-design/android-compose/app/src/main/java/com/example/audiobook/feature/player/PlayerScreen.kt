package com.example.audiobook.feature.player

import android.content.Intent
import android.provider.Settings
import androidx.compose.animation.AnimatedContent
import androidx.compose.animation.AnimatedVisibility
import androidx.compose.animation.core.Spring
import androidx.compose.animation.core.animateFloatAsState
import androidx.compose.animation.core.spring
import androidx.compose.animation.core.tween
import androidx.compose.animation.fadeIn
import androidx.compose.animation.fadeOut
import androidx.compose.animation.scaleIn
import androidx.compose.animation.togetherWith
import androidx.compose.foundation.background
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.heightIn
import androidx.compose.foundation.layout.navigationBarsPadding
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.statusBarsPadding
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.layout.widthIn
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.material3.CircularProgressIndicator
import com.example.audiobook.designsystem.components.AppSlider
import com.example.audiobook.designsystem.components.LightSystemBarIcons
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.rememberCoroutineScope
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.drawBehind
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.graphicsLayer
import androidx.compose.ui.hapticfeedback.HapticFeedbackType
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.platform.LocalHapticFeedback
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import com.example.audiobook.app.AuthorRoute
import com.example.audiobook.app.GiftRoute
import com.example.audiobook.app.LocalNavigator
import com.example.audiobook.core.AppServices
import com.example.audiobook.core.Book
import com.example.audiobook.designsystem.AppTheme
import com.example.audiobook.designsystem.AudiobookTheme
import com.example.audiobook.designsystem.KitIcon
import com.example.audiobook.designsystem.Radius
import com.example.audiobook.designsystem.Spacing
import com.example.audiobook.designsystem.appear
import com.example.audiobook.designsystem.components.BookCover
import com.example.audiobook.designsystem.components.Format
import com.example.audiobook.designsystem.glass
import com.example.audiobook.designsystem.hexColor
import com.example.audiobook.designsystem.pressable
import com.example.audiobook.feature.playerextras.BookmarksSheet
import com.example.audiobook.feature.share.ShareBookSheet
import kotlinx.coroutines.Job
import kotlinx.coroutines.delay
import kotlinx.coroutines.launch

private enum class PlayerSheet { Chapters, Sleep, Bookmarks, Share }

private enum class DownloadState { None, Downloading, Done }

/**
 * Full-screen player ("Listening").
 *
 * A radial glow in the cover color sits behind plain light controls: toolbar,
 * cover with title, chapter row, scrubber, transport controls and a footer
 * with the output switcher and sleep timer. Skipping shows a short
 * "+15 sec" confirmation pill.
 */
@Composable
fun PlayerScreen(onClose: () -> Unit) {
    val book = AppServices.player.book ?: return
    // The player is always dark: it sits on a dark, cover-tinted backdrop.
    AudiobookTheme(darkTheme = true) {
        LightSystemBarIcons()
        PlayerContent(book, onClose)
    }
}

@Composable
private fun PlayerContent(book: Book, onClose: () -> Unit) {
    val player = AppServices.player
    val nav = LocalNavigator.current
    val context = LocalContext.current
    val haptics = LocalHapticFeedback.current
    val scope = rememberCoroutineScope()
    val ink = AppTheme.colors.foreground
    val tint = hexColor(book.coverColor)

    var sheet by remember { mutableStateOf<PlayerSheet?>(null) }
    var skipLabel by remember { mutableStateOf<String?>(null) }
    var skipJob by remember { mutableStateOf<Job?>(null) }
    var download by remember(book.id) { mutableStateOf(DownloadState.None) }

    LaunchedEffect(download) {
        if (download == DownloadState.Downloading) {
            delay(1500)
            download = DownloadState.Done
            haptics.performHapticFeedback(HapticFeedbackType.Confirm)
        }
    }

    fun skip(seconds: Int) {
        player.skip(seconds.toDouble())
        skipJob?.cancel()
        skipLabel = if (seconds > 0) "+$seconds sec" else "$seconds sec"
        skipJob = scope.launch {
            delay(1000)
            skipLabel = null
        }
    }

    Box(
        Modifier
            .fillMaxSize()
            .drawBehind {
                drawRect(Color.Black)
                drawRect(
                    Brush.radialGradient(
                        colors = listOf(tint, Color.Black),
                        center = Offset(size.width / 2, size.height * 190f / 874f),
                        radius = size.height * 0.58f,
                    ),
                )
            },
    ) {
        Column(
            Modifier.fillMaxSize().statusBarsPadding().navigationBarsPadding(),
            horizontalAlignment = Alignment.CenterHorizontally,
        ) {
            // Toolbar
            Box(Modifier.fillMaxWidth().height(40.dp).padding(horizontal = Spacing.md)) {
                Row(Modifier.fillMaxSize(), verticalAlignment = Alignment.CenterVertically) {
                    ToolbarButton("chevron.down", 24, ink, onClose)
                    Spacer(Modifier.weight(1f))
                    ToolbarButton("gift", 20, ink) { nav.push(GiftRoute(book.id)) }
                    Spacer(Modifier.width(Spacing.md))
                    ToolbarButton("square.and.arrow.up", 20, ink) { sheet = PlayerSheet.Share }
                }
                Text(
                    book.title,
                    style = AppTheme.type.lgMedium,
                    color = ink,
                    maxLines = 1,
                    overflow = TextOverflow.Ellipsis,
                    modifier = Modifier.align(Alignment.Center).padding(horizontal = 64.dp),
                )
            }

            // Cover, title and author
            Column(
                Modifier.padding(top = Spacing.lg + Spacing.xxl),
                horizontalAlignment = Alignment.CenterHorizontally,
                verticalArrangement = Arrangement.spacedBy(Spacing.lg),
            ) {
                val coverScale by animateFloatAsState(
                    if (player.isPlaying) 1f else 0.92f,
                    spring(dampingRatio = 0.7f, stiffness = Spring.StiffnessLow),
                    label = "cover",
                )
                BookCover(
                    book,
                    width = 256.dp,
                    cornerRadius = Radius.sm,
                    modifier = Modifier.appear(50, offset = 20.dp).graphicsLayer { scaleX = coverScale; scaleY = coverScale },
                )
                val author = AppServices.repository.author(book.authorId)
                Column(
                    Modifier.widthIn(max = 296.dp).appear(100),
                    horizontalAlignment = Alignment.CenterHorizontally,
                    verticalArrangement = Arrangement.spacedBy(Spacing.xs),
                ) {
                    Text(
                        book.title,
                        style = AppTheme.type.title2.copy(fontSize = 22.sp, lineHeight = 28.sp),
                        color = ink,
                        maxLines = 1,
                        overflow = TextOverflow.Ellipsis,
                        textAlign = TextAlign.Center,
                    )
                    Text(
                        author?.name.orEmpty(),
                        style = AppTheme.type.lg,
                        color = ink.copy(alpha = 0.8f),
                        maxLines = 1,
                        overflow = TextOverflow.Ellipsis,
                        modifier = if (author != null) Modifier.pressable { nav.push(AuthorRoute(author.id)) } else Modifier,
                    )
                }
            }

            Spacer(Modifier.weight(1f).heightIn(min = Spacing.md))

            // Chapter + scrubber
            Scrubber(ink, onChapters = { sheet = PlayerSheet.Chapters }, modifier = Modifier.padding(horizontal = Spacing.lg))

            // Transport controls
            Row(
                Modifier.padding(top = Spacing.sm).padding(vertical = Spacing.md),
                horizontalArrangement = Arrangement.spacedBy(Spacing.xl),
                verticalAlignment = Alignment.CenterVertically,
            ) {
                TransportButton({
                    download = when (download) {
                        DownloadState.None -> DownloadState.Downloading
                        DownloadState.Downloading -> DownloadState.Downloading
                        DownloadState.Done -> DownloadState.None
                    }
                }) {
                    when (download) {
                        DownloadState.None -> KitIcon("arrow.down.circle", size = 28.dp, tint = ink)
                        DownloadState.Downloading -> CircularProgressIndicator(Modifier.size(24.dp), color = ink, strokeWidth = 2.dp, trackColor = ink.copy(alpha = 0.2f))
                        DownloadState.Done -> KitIcon("checkmark.circle", size = 28.dp, tint = ink)
                    }
                }
                TransportButton({ skip(-15) }) { SkipIcon("icon-rotate-ccw", ink) }
                Box(
                    Modifier
                        .size(54.dp)
                        .pressable {
                            haptics.performHapticFeedback(HapticFeedbackType.LongPress)
                            player.togglePlayPause()
                        }
                        .background(ink, CircleShape),
                    contentAlignment = Alignment.Center,
                ) {
                    AnimatedContent(
                        player.isPlaying,
                        transitionSpec = { (fadeIn(tween(150)) + scaleIn(tween(150), initialScale = 0.8f)) togetherWith fadeOut(tween(100)) },
                        label = "play",
                    ) { playing ->
                        KitIcon(if (playing) "icon-pause-solid" else "icon-play-solid", size = 24.dp, tint = Color.Black)
                    }
                }
                TransportButton({ skip(15) }) { SkipIcon("icon-rotate-cw", ink) }
                TransportButton({ sheet = PlayerSheet.Bookmarks }) { KitIcon("bookmark", size = 28.dp, tint = ink) }
            }

            // Footer
            Row(
                Modifier.fillMaxWidth().padding(horizontal = Spacing.md).padding(top = Spacing.md, bottom = Spacing.xs),
                verticalAlignment = Alignment.CenterVertically,
            ) {
                Box(
                    Modifier.size(44.dp).pressable {
                        runCatching {
                            context.startActivity(Intent(Settings.Panel.ACTION_VOLUME).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK))
                        }
                    },
                    contentAlignment = Alignment.Center,
                ) { KitIcon("icon-cast", size = 16.dp, tint = ink) }
                Spacer(Modifier.weight(1f))
                Box(
                    Modifier.size(44.dp).pressable { sheet = PlayerSheet.Sleep },
                    contentAlignment = Alignment.Center,
                ) { KitIcon("moon", size = 16.dp, tint = ink) }
            }
        }

        // Dimmed player with a centered confirmation pill while skipping.
        AnimatedVisibility(
            visible = skipLabel != null,
            enter = fadeIn(tween(200)),
            exit = fadeOut(tween(250)),
        ) {
            var shown by remember { mutableStateOf("") }
            skipLabel?.let { shown = it }
            Box(Modifier.fillMaxSize().background(Color.Black.copy(alpha = 0.75f)), contentAlignment = Alignment.Center) {
                Box(
                    Modifier.size(width = 188.dp, height = 51.dp).glass(CircleShape),
                    contentAlignment = Alignment.Center,
                ) {
                    Text(shown, style = AppTheme.type.baseMedium, color = ink)
                }
            }
        }
    }

    when (sheet) {
        PlayerSheet.Chapters -> ChaptersSheet(onDismiss = { sheet = null })
        PlayerSheet.Sleep -> SleepTimerSheet(onDismiss = { sheet = null })
        PlayerSheet.Bookmarks -> BookmarksSheet(onDismiss = { sheet = null })
        PlayerSheet.Share -> ShareBookSheet(book.id, onDismiss = { sheet = null })
        null -> Unit
    }
}

@Composable
private fun Scrubber(ink: Color, onChapters: () -> Unit, modifier: Modifier = Modifier) {
    val player = AppServices.player
    val haptics = LocalHapticFeedback.current
    var scrubValue by remember { mutableStateOf<Float?>(null) }
    val total = player.duration.coerceAtLeast(1.0).toFloat()
    val value = scrubValue ?: player.currentTime.toFloat()
    val digits = AppTheme.type.sm.copy(fontFeatureSettings = "tnum")

    Column(modifier, verticalArrangement = Arrangement.spacedBy(Spacing.sm + Spacing.xs)) {
        Row(verticalAlignment = Alignment.CenterVertically) {
            AnimatedContent(
                player.chapter?.title.orEmpty(),
                transitionSpec = { fadeIn(tween(200)) togetherWith fadeOut(tween(200)) },
                label = "chapter",
                modifier = Modifier.weight(1f),
            ) { title ->
                Text(
                    title,
                    style = AppTheme.type.base.copy(fontWeight = FontWeight.SemiBold),
                    color = ink,
                    maxLines = 1,
                    overflow = TextOverflow.Ellipsis,
                )
            }
            Box(Modifier.size(32.dp).pressable(onClick = onChapters), contentAlignment = Alignment.Center) {
                KitIcon("list.bullet", size = 24.dp, tint = ink)
            }
        }
        Column(verticalArrangement = Arrangement.spacedBy(Spacing.sm)) {
            AppSlider(
                value = value.coerceIn(0f, total),
                onValueChange = {
                    if (scrubValue == null) haptics.performHapticFeedback(HapticFeedbackType.SegmentTick)
                    scrubValue = it
                },
                onValueChangeFinished = {
                    scrubValue?.let { player.seek(it.toDouble()) }
                    scrubValue = null
                    haptics.performHapticFeedback(HapticFeedbackType.SegmentTick)
                },
                valueRange = 0f..total,
                color = ink,
                modifier = Modifier.fillMaxWidth(),
            )
            Row {
                Text(Format.clock(value.toDouble()), style = digits, color = ink.copy(alpha = 0.7f))
                Spacer(Modifier.weight(1f))
                Text(Format.clock(total.toDouble()), style = digits, color = ink.copy(alpha = 0.7f))
            }
        }
    }
}

@Composable
private fun ToolbarButton(icon: String, size: Int, tint: Color, onClick: () -> Unit) {
    Box(Modifier.size(40.dp).pressable(onClick = onClick), contentAlignment = Alignment.Center) {
        KitIcon(icon, size = size.dp, tint = tint)
    }
}

@Composable
private fun TransportButton(onClick: () -> Unit, content: @Composable () -> Unit) {
    Box(Modifier.size(44.dp).pressable(onClick = onClick), contentAlignment = Alignment.Center) { content() }
}

@Composable
private fun SkipIcon(asset: String, tint: Color) {
    Box(contentAlignment = Alignment.Center) {
        KitIcon(asset, size = 28.dp, tint = tint)
        Text("15", style = AppTheme.type.xsMedium.copy(fontSize = 11.sp), color = tint)
    }
}
