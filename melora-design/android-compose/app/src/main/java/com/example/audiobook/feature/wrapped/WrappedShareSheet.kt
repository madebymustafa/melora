package com.example.audiobook.feature.wrapped

import android.content.ClipData
import android.content.Context
import android.content.Intent
import androidx.compose.foundation.background
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.aspectRatio
import androidx.compose.foundation.layout.fillMaxHeight
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material3.ExperimentalMaterial3Api
import androidx.compose.material3.IconButton
import androidx.compose.material3.ModalBottomSheet
import androidx.compose.material3.Text
import androidx.compose.material3.rememberModalBottomSheetState
import androidx.compose.runtime.Composable
import androidx.compose.runtime.rememberCoroutineScope
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.draw.drawWithContent
import androidx.compose.ui.draw.rotate
import androidx.compose.ui.draw.shadow
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.ImageBitmap
import androidx.compose.ui.graphics.asAndroidBitmap
import androidx.compose.ui.graphics.layer.drawLayer
import androidx.compose.ui.graphics.rememberGraphicsLayer
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.unit.dp
import androidx.core.content.FileProvider
import com.example.audiobook.designsystem.AppTheme
import com.example.audiobook.designsystem.KitIcon
import com.example.audiobook.designsystem.Spacing
import com.example.audiobook.designsystem.appear
import com.example.audiobook.designsystem.components.KitImage
import com.example.audiobook.designsystem.glass
import com.example.audiobook.designsystem.pressable
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.launch
import kotlinx.coroutines.withContext
import java.io.File

/** Shown when the story ends: a shareable summary card. */
@OptIn(ExperimentalMaterial3Api::class)
@Composable
internal fun WrappedShareSheet(
    stats: WrappedStats,
    onReplay: () -> Unit,
    onClose: () -> Unit,
) {
    val colors = AppTheme.colors
    val context = LocalContext.current
    val scope = rememberCoroutineScope()
    val cardLayer = rememberGraphicsLayer()
    ModalBottomSheet(
        onDismissRequest = onClose,
        sheetState = rememberModalBottomSheetState(skipPartiallyExpanded = true),
        containerColor = colors.elevated,
        contentColor = colors.foreground,
    ) {
        Column(Modifier.fillMaxWidth().fillMaxHeight(0.92f)) {
            Box(Modifier.fillMaxWidth().padding(horizontal = Spacing.xs)) {
                IconButton(onClick = onClose, modifier = Modifier.align(Alignment.CenterEnd)) {
                    KitIcon("xmark", size = 17.dp, tint = colors.foreground)
                }
            }
            Column(
                Modifier.fillMaxWidth().padding(horizontal = Spacing.md).padding(top = Spacing.sm),
                horizontalAlignment = Alignment.CenterHorizontally,
                verticalArrangement = Arrangement.spacedBy(Spacing.lg),
            ) {
                Box(
                    Modifier
                        .appear(50)
                        .rotate(-2f)
                        .shadow(24.dp, RoundedCornerShape(24.dp), spotColor = Color.Black.copy(alpha = 0.35f), ambientColor = Color.Black.copy(alpha = 0.35f)),
                ) {
                    WrappedShareCard(
                        stats,
                        Modifier
                            .width(220.dp)
                            .drawWithContent {
                                cardLayer.record { this@drawWithContent.drawContent() }
                                drawLayer(cardLayer)
                            },
                    )
                }

                Column(
                    Modifier.appear(150),
                    horizontalAlignment = Alignment.CenterHorizontally,
                    verticalArrangement = Arrangement.spacedBy(Spacing.xxs),
                ) {
                    Text("That’s a wrap!", style = AppTheme.type.title2, color = colors.foreground)
                    Text(
                        "Share your ${stats.year} listening story with friends.",
                        style = AppTheme.type.base,
                        color = colors.foregroundMuted,
                        textAlign = TextAlign.Center,
                    )
                }

                Column(Modifier.appear(250), verticalArrangement = Arrangement.spacedBy(Spacing.sm)) {
                    Row(
                        Modifier
                            .fillMaxWidth()
                            .height(48.dp)
                            .pressable {
                                scope.launch {
                                    val image = runCatching { cardLayer.toImageBitmap() }.getOrNull()
                                    shareCard(context, image, stats)
                                }
                            }
                            .background(colors.primary, CircleShape),
                        horizontalArrangement = Arrangement.spacedBy(Spacing.xs, Alignment.CenterHorizontally),
                        verticalAlignment = Alignment.CenterVertically,
                    ) {
                        KitIcon("square.and.arrow.up", size = 16.dp, tint = colors.primaryForeground)
                        Text("Share", style = AppTheme.type.smMedium, color = colors.primaryForeground)
                    }
                    Box(
                        Modifier
                            .fillMaxWidth()
                            .height(48.dp)
                            .pressable(onClick = onReplay)
                            .glass(CircleShape),
                        contentAlignment = Alignment.Center,
                    ) {
                        Text("Watch again", style = AppTheme.type.smMedium, color = colors.foreground)
                    }
                }
            }
        }
    }
}

/** The story-sized summary card (intro slide palette). */
@Composable
internal fun WrappedShareCard(stats: WrappedStats, modifier: Modifier = Modifier) {
    val palette = WrappedSlide.Intro.palette
    Column(
        modifier
            .aspectRatio(9f / 16f)
            .clip(RoundedCornerShape(24.dp))
            .background(palette.background)
            .padding(Spacing.lg),
    ) {
        Text(stats.year.toString(), style = wrappedFont(56, FontWeight.ExtraBold), color = palette.accent)
        Text(
            "wrapped",
            style = wrappedFont(34, FontWeight.Light),
            color = palette.accent,
            modifier = Modifier.padding(bottom = Spacing.md),
        )
        Row(Modifier.fillMaxWidth().padding(bottom = Spacing.md), horizontalArrangement = Arrangement.spacedBy((-18).dp)) {
            WrappedContent.covers.take(4).forEachIndexed { index, cover ->
                KitImage(
                    cover,
                    Modifier
                        .weight(1f)
                        .aspectRatio(0.73f)
                        .rotate((index - 2) * 5f + 2f)
                        .shadow(4.dp, RoundedCornerShape(4.dp), spotColor = Color.Black.copy(alpha = 0.3f), ambientColor = Color.Black.copy(alpha = 0.3f))
                        .clip(RoundedCornerShape(4.dp)),
                )
            }
        }
        CardStat(stats.hours.toString(), "hours listened", palette)
        CardStat(stats.completedCount.toString(), "books completed", palette)
        CardStat(stats.topCategoryName, "top genre", palette)
    }
}

@Composable
private fun CardStat(value: String, label: String, palette: WrappedSlide.Palette) {
    Row(Modifier.padding(vertical = 2.dp), horizontalArrangement = Arrangement.spacedBy(Spacing.xs)) {
        Text(value, style = wrappedFont(22, FontWeight.Bold), color = palette.ink, modifier = Modifier.alignByBaseline())
        Text(label, style = wrappedFont(14), color = palette.ink.copy(alpha = 0.75f), modifier = Modifier.alignByBaseline())
    }
}

/**
 * Shares the rendered card as an image when the app declares a FileProvider
 * (`<applicationId>.fileprovider` with a `cache-path` for `shared/`), and the
 * summary text otherwise.
 */
private suspend fun shareCard(context: Context, image: ImageBitmap?, stats: WrappedStats) {
    val authority = "${context.packageName}.fileprovider"
    val hasProvider = context.packageManager.resolveContentProvider(authority, 0) != null
    if (image == null || !hasProvider) {
        shareText(context, stats.shareText)
        return
    }
    val uri = withContext(Dispatchers.IO) {
        runCatching {
            val dir = File(context.cacheDir, "shared").apply { mkdirs() }
            val file = File(dir, "wrapped-${stats.year}.png")
            file.outputStream().use { image.asAndroidBitmap().compress(android.graphics.Bitmap.CompressFormat.PNG, 100, it) }
            FileProvider.getUriForFile(context, authority, file)
        }.getOrNull()
    }
    if (uri == null) {
        shareText(context, stats.shareText)
        return
    }
    val send = Intent(Intent.ACTION_SEND).apply {
        type = "image/png"
        putExtra(Intent.EXTRA_STREAM, uri)
        putExtra(Intent.EXTRA_TEXT, stats.shareText)
        putExtra(Intent.EXTRA_SUBJECT, "My ${stats.year} Wrapped")
        clipData = ClipData.newRawUri(null, uri)
        addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
    }
    context.startActivity(Intent.createChooser(send, null))
}
