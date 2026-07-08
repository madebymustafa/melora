package com.example.audiobook.feature.bookdetail

import androidx.compose.foundation.background
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.heightIn
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material3.CircularProgressIndicator
import androidx.compose.material3.ExperimentalMaterial3Api
import androidx.compose.material3.HorizontalDivider
import androidx.compose.material3.ModalBottomSheet
import androidx.compose.material3.Text
import androidx.compose.material3.rememberModalBottomSheetState
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.rememberCoroutineScope
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.hapticfeedback.HapticFeedbackType
import androidx.compose.ui.platform.LocalHapticFeedback
import androidx.compose.ui.unit.dp
import com.example.audiobook.app.AuthorRoute
import com.example.audiobook.app.LocalNavigator
import com.example.audiobook.app.NarratorRoute
import com.example.audiobook.core.Book
import com.example.audiobook.designsystem.AppTheme
import com.example.audiobook.designsystem.KitIcon
import com.example.audiobook.designsystem.Radius
import com.example.audiobook.designsystem.Spacing
import com.example.audiobook.feature.share.ExtrasSheetHeader
import com.example.audiobook.feature.share.ShareBookSheet
import kotlinx.coroutines.delay
import kotlinx.coroutines.launch

private enum class DownloadState { Idle, Downloading, Done }

/** The "⋮" menu of the book detail screen: a grouped list of actions in a bottom sheet. */
@OptIn(ExperimentalMaterial3Api::class)
@Composable
internal fun BookDetailMenuSheet(book: Book, onDismiss: () -> Unit) {
    val colors = AppTheme.colors
    val nav = LocalNavigator.current
    val haptics = LocalHapticFeedback.current
    val scope = rememberCoroutineScope()
    val sheetState = rememberModalBottomSheetState()
    var onShelf by remember { mutableStateOf(true) }
    var finished by remember { mutableStateOf(true) }
    var download by remember { mutableStateOf(DownloadState.Idle) }
    var showShare by remember { mutableStateOf(false) }

    LaunchedEffect(download) {
        if (download == DownloadState.Downloading) {
            delay(1800)
            download = DownloadState.Done
            haptics.performHapticFeedback(HapticFeedbackType.Confirm)
        }
    }

    fun close(then: () -> Unit = {}) {
        scope.launch { sheetState.hide() }.invokeOnCompletion {
            onDismiss()
            then()
        }
    }

    ModalBottomSheet(
        onDismissRequest = onDismiss,
        sheetState = sheetState,
        containerColor = colors.elevated,
    ) {
        ExtrasSheetHeader(book.title, onClose = { close() })
        Column(
            Modifier
                .padding(Spacing.md)
                .fillMaxWidth()
                .clip(RoundedCornerShape(Radius.lg))
                .background(colors.card),
        ) {
            val rows = listOf<@Composable () -> Unit>(
                {
                    MenuRow(
                        if (onShelf) "Remove from Shelf" else "Add to Bookshelf",
                        "icon-heart-filled",
                        if (onShelf) colors.destructive else null,
                    ) { onShelf = !onShelf }
                },
                {
                    MenuRow(
                        if (finished) "Mark as Unread" else "Mark as Finished",
                        "icon-check",
                        if (finished) colors.successBright else null,
                    ) { finished = !finished }
                },
                {
                    MenuRow(
                        when (download) {
                            DownloadState.Done -> "Downloaded"
                            DownloadState.Downloading -> "Downloading..."
                            DownloadState.Idle -> "Download for Offline"
                        },
                        if (download == DownloadState.Done) "icon-check" else "icon-download",
                        if (download == DownloadState.Done) colors.successBright else null,
                        trailing = {
                            if (download == DownloadState.Downloading) {
                                CircularProgressIndicator(Modifier.size(18.dp), color = colors.foreground(0.7f), strokeWidth = 2.dp)
                            }
                        },
                    ) {
                        download = when (download) {
                            DownloadState.Idle -> DownloadState.Downloading
                            DownloadState.Downloading -> DownloadState.Downloading
                            DownloadState.Done -> DownloadState.Idle
                        }
                    }
                },
                { MenuRow("View author", "icon-feather") { close { nav.push(AuthorRoute(book.authorId)) } } },
                { MenuRow("View narrator", "icon-microphone") { close { nav.push(NarratorRoute(book.narratorId)) } } },
                { MenuRow("Share with Friends", "icon-share") { showShare = true } },
            )
            rows.forEachIndexed { index, row ->
                row()
                if (index < rows.lastIndex) {
                    HorizontalDivider(Modifier.padding(start = 52.dp), thickness = 0.5.dp, color = colors.border)
                }
            }
        }
        Spacer(Modifier.height(Spacing.md))
    }

    if (showShare) {
        ShareBookSheet(book.id, onDismiss = { showShare = false })
    }
}

@Composable
private fun MenuRow(
    title: String,
    icon: String,
    tint: Color? = null,
    trailing: @Composable () -> Unit = {},
    onClick: () -> Unit,
) {
    val colors = AppTheme.colors
    val haptics = LocalHapticFeedback.current
    Row(
        Modifier
            .fillMaxWidth()
            .heightIn(min = 52.dp)
            .clickable {
                haptics.performHapticFeedback(HapticFeedbackType.ContextClick)
                onClick()
            }
            .padding(horizontal = Spacing.md),
        verticalAlignment = Alignment.CenterVertically,
        horizontalArrangement = Arrangement.spacedBy(Spacing.sm),
    ) {
        KitIcon(icon, size = 20.dp, tint = tint ?: colors.foreground(0.8f))
        Text(title, style = AppTheme.type.base, color = colors.foreground, modifier = Modifier.weight(1f))
        Box(contentAlignment = Alignment.Center) { trailing() }
    }
}
