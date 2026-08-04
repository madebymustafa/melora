package com.example.audiobook.feature.share

import android.content.Context
import android.content.Intent
import androidx.compose.foundation.background
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material3.ExperimentalMaterial3Api
import androidx.compose.material3.ModalBottomSheet
import androidx.compose.material3.SegmentedButton
import androidx.compose.material3.SegmentedButtonDefaults
import androidx.compose.material3.SingleChoiceSegmentedButtonRow
import androidx.compose.material3.Text
import androidx.compose.material3.rememberModalBottomSheetState
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.draw.shadow
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.hapticfeedback.HapticFeedbackType
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.platform.LocalHapticFeedback
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import com.example.audiobook.core.AppServices
import com.example.audiobook.designsystem.AppTheme
import com.example.audiobook.designsystem.KitIcon
import com.example.audiobook.designsystem.Radius
import com.example.audiobook.designsystem.Spacing
import com.example.audiobook.designsystem.components.BookCover
import com.example.audiobook.designsystem.hexColor
import com.example.audiobook.designsystem.pressable

/** Public web link of a book, used in shared text. */
fun bookLink(bookId: String): String = "https://example.com/books/$bookId"

/** Opens the Android share chooser with plain text. */
fun Context.shareText(text: String, subject: String? = null) {
    val send = Intent(Intent.ACTION_SEND).apply {
        type = "text/plain"
        putExtra(Intent.EXTRA_TEXT, text)
        if (subject != null) putExtra(Intent.EXTRA_SUBJECT, subject)
    }
    startActivity(Intent.createChooser(send, null).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK))
}

/** Sheet chrome: centered inline title with a circular close button at the trailing edge. */
@Composable
fun ExtrasSheetHeader(title: String, onClose: () -> Unit) {
    val colors = AppTheme.colors
    Box(
        Modifier
            .fillMaxWidth()
            .height(44.dp)
            .padding(horizontal = Spacing.md),
    ) {
        Text(
            title,
            style = AppTheme.type.lgMedium,
            color = colors.foreground,
            maxLines = 1,
            modifier = Modifier
                .align(Alignment.Center)
                .padding(horizontal = 48.dp),
        )
        Box(
            Modifier
                .align(Alignment.CenterEnd)
                .size(36.dp)
                .pressable(onClick = onClose)
                .background(colors.muted, CircleShape),
            contentAlignment = Alignment.Center,
        ) {
            KitIcon("xmark", size = 16.dp, tint = colors.foreground)
        }
    }
}

private enum class ShareFormat(val label: String) { Reels("Reels"), Story("Story"), TikTok("TikTok"), Post("Post") }

/** Share card preview with a format picker, plus system sharing (design: "Share"). */
@OptIn(ExperimentalMaterial3Api::class)
@Composable
fun ShareBookSheet(bookId: String, onDismiss: () -> Unit) {
    val repo = AppServices.repository
    val book = repo.book(bookId) ?: return
    val colors = AppTheme.colors
    val context = LocalContext.current
    val haptics = LocalHapticFeedback.current
    var format by remember { mutableStateOf(ShareFormat.Reels) }
    val message = "I just finished listening to ${book.title}"
    val sheetState = rememberModalBottomSheetState(skipPartiallyExpanded = true)

    ModalBottomSheet(
        onDismissRequest = onDismiss,
        sheetState = sheetState,
        containerColor = colors.elevated,
    ) {
        ExtrasSheetHeader("Share", onClose = onDismiss)
        Column(
            Modifier
                .fillMaxSize()
                .padding(horizontal = Spacing.md)
                .padding(top = Spacing.sm, bottom = Spacing.md),
            verticalArrangement = Arrangement.spacedBy(Spacing.md),
        ) {
            SingleChoiceSegmentedButtonRow(Modifier.fillMaxWidth()) {
                ShareFormat.entries.forEachIndexed { index, item ->
                    SegmentedButton(
                        selected = format == item,
                        onClick = {
                            if (format != item) haptics.performHapticFeedback(HapticFeedbackType.SegmentTick)
                            format = item
                        },
                        shape = SegmentedButtonDefaults.itemShape(index, ShareFormat.entries.size),
                        icon = {},
                        colors = SegmentedButtonDefaults.colors(
                            activeContainerColor = colors.card,
                            activeContentColor = colors.foreground,
                            inactiveContainerColor = Color.Transparent,
                            inactiveContentColor = colors.foreground(0.7f),
                            activeBorderColor = colors.border,
                            inactiveBorderColor = colors.border,
                        ),
                    ) { Text(item.label, style = AppTheme.type.baseMedium) }
                }
            }

            val tint = hexColor(book.coverColor)
            Column(
                Modifier
                    .weight(1f)
                    .fillMaxWidth()
                    .clip(RoundedCornerShape(Radius.xl))
                    .background(Brush.verticalGradient(listOf(tint.copy(alpha = 0.6f), colors.cardInner))),
                horizontalAlignment = Alignment.CenterHorizontally,
                verticalArrangement = Arrangement.Center,
            ) {
                BookCover(
                    book,
                    width = if (format == ShareFormat.Post) 150.dp else 256.dp,
                    cornerRadius = Radius.sm,
                    modifier = Modifier.shadow(16.dp, RoundedCornerShape(Radius.sm), ambientColor = Color.Black, spotColor = Color.Black),
                )
                Spacer(Modifier.height(Spacing.md))
                Text(book.title, style = AppTheme.type.smMedium, color = colors.foreground)
                Spacer(Modifier.height(Spacing.xs))
                Text(repo.author(book.authorId)?.name.orEmpty(), style = AppTheme.type.sm, color = colors.foreground(0.8f))
                Spacer(Modifier.height(Spacing.lg))
                Text("🎉", fontSize = 24.sp)
                Spacer(Modifier.height(Spacing.xs))
                Text(
                    message,
                    fontSize = 24.sp,
                    lineHeight = 30.sp,
                    fontWeight = FontWeight.Medium,
                    color = colors.foreground,
                    textAlign = TextAlign.Center,
                    modifier = Modifier.padding(horizontal = Spacing.xl),
                )
            }

            Row(
                Modifier
                    .fillMaxWidth()
                    .height(48.dp)
                    .pressable { context.shareText("$message\n${bookLink(book.id)}", subject = book.title) }
                    .background(colors.primary, CircleShape),
                horizontalArrangement = Arrangement.Center,
                verticalAlignment = Alignment.CenterVertically,
            ) {
                Text("Share as ${format.label.lowercase()}", style = AppTheme.type.baseMedium, color = colors.primaryForeground)
                Spacer(Modifier.width(Spacing.xs))
                KitIcon("square.and.arrow.up", size = 16.dp, tint = colors.primaryForeground)
            }
        }
    }
}
