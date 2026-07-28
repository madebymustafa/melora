package com.example.audiobook.feature.playerextras

import androidx.compose.animation.animateContentSize
import androidx.compose.foundation.Image
import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.imePadding
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.widthIn
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.items
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.material3.HorizontalDivider
import androidx.compose.material3.SwipeToDismissBox
import androidx.compose.material3.SwipeToDismissBoxValue
import androidx.compose.material3.Text
import androidx.compose.material3.TextField
import androidx.compose.material3.TextFieldDefaults
import androidx.compose.material3.rememberSwipeToDismissBoxState
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateListOf
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.rememberCoroutineScope
import androidx.compose.runtime.saveable.rememberSaveable
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.focus.FocusRequester
import androidx.compose.ui.focus.focusRequester
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.hapticfeedback.HapticFeedbackType
import androidx.compose.ui.layout.ContentScale
import androidx.compose.ui.platform.LocalConfiguration
import androidx.compose.ui.platform.LocalHapticFeedback
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.unit.dp
import com.example.audiobook.core.AppServices
import com.example.audiobook.core.Book
import com.example.audiobook.designsystem.AppTheme
import com.example.audiobook.designsystem.KitIcon
import com.example.audiobook.designsystem.Spacing
import com.example.audiobook.designsystem.components.Format
import com.example.audiobook.designsystem.components.kitPainter
import com.example.audiobook.designsystem.pressable
import kotlinx.coroutines.delay
import kotlinx.coroutines.launch
import java.util.UUID

/** Color tag attached to a bookmark. */
enum class BookmarkTag(val title: String) {
    Favorite("Favorite"),
    Funny("Funny"),
    Insight("Insight"),
    Quote("Quote"),
}

/** A saved moment inside a book. */
data class PlayerBookmark(
    val chapterIndex: Int,
    /** Seconds from the start of the chapter. */
    val time: Double,
    val note: String,
    val tag: BookmarkTag,
    val id: String = UUID.randomUUID().toString(),
)

/**
 * Lists the bookmarks of the current book. Tapping one jumps to that moment,
 * swiping one away deletes it, and "Add Bookmark" saves the current position
 * with a note.
 */
@Composable
fun BookmarksSheet(startEmpty: Boolean = false, onDismiss: () -> Unit) {
    val player = AppServices.player
    val book = player.book ?: AppServices.repository.books.firstOrNull()
    val haptics = LocalHapticFeedback.current
    val bookmarks = remember {
        mutableStateListOf<PlayerBookmark>().apply {
            if (!startEmpty && book != null) addAll(mockBookmarks(book))
        }
    }
    var showAdd by remember { mutableStateOf(false) }
    val screenHeight = LocalConfiguration.current.screenHeightDp.dp

    ExtrasSheet(title = "Bookmarks", onDismiss = onDismiss) { dismiss ->
        Column(
            Modifier
                .fillMaxWidth()
                .height(if (bookmarks.isEmpty()) 350.dp else screenHeight * 0.6f)
                .animateContentSize()
                .padding(horizontal = Spacing.md)
                .padding(bottom = Spacing.md),
            verticalArrangement = Arrangement.spacedBy(Spacing.md),
        ) {
            Box(Modifier.weight(1f).fillMaxWidth()) {
                if (bookmarks.isEmpty()) {
                    EmptyBookmarks()
                } else {
                    LazyColumn(Modifier.fillMaxSize()) {
                        items(bookmarks, key = { it.id }) { bookmark ->
                            BookmarkRow(
                                bookmark = bookmark,
                                chapterTitle = book?.chapters?.getOrNull(bookmark.chapterIndex)?.title.orEmpty(),
                                showDivider = bookmark != bookmarks.last(),
                                onDelete = { bookmarks.remove(bookmark) },
                                onClick = {
                                    haptics.performHapticFeedback(HapticFeedbackType.SegmentTick)
                                    if (bookmark.chapterIndex != player.chapterIndex) {
                                        player.selectChapter(bookmark.chapterIndex)
                                    }
                                    player.seek(bookmark.time)
                                    dismiss()
                                },
                                modifier = Modifier.animateItem(),
                            )
                        }
                    }
                }
            }
            SheetCapsuleButton("Add Bookmark", filled = true) { showAdd = true }
        }
    }

    if (showAdd) {
        AddBookmarkSheet(onDismiss = { showAdd = false }) { note, tag ->
            bookmarks.add(0, PlayerBookmark(player.chapterIndex, player.currentTime, note, tag))
            haptics.performHapticFeedback(HapticFeedbackType.Confirm)
        }
    }
}

@Composable
private fun BookmarkRow(
    bookmark: PlayerBookmark,
    chapterTitle: String,
    showDivider: Boolean,
    onDelete: () -> Unit,
    onClick: () -> Unit,
    modifier: Modifier = Modifier,
) {
    val colors = AppTheme.colors
    val state = rememberSwipeToDismissBoxState()
    SwipeToDismissBox(
        state = state,
        modifier = modifier,
        enableDismissFromStartToEnd = false,
        onDismiss = { if (it == SwipeToDismissBoxValue.EndToStart) onDelete() },
        backgroundContent = {
            Box(
                Modifier.fillMaxSize().background(colors.destructive).padding(horizontal = Spacing.md),
                contentAlignment = Alignment.CenterEnd,
            ) {
                Text("Delete", style = AppTheme.type.baseMedium, color = Color.White)
            }
        },
    ) {
        Column(Modifier.background(colors.elevated)) {
            Row(
                Modifier
                    .fillMaxWidth()
                    .pressable(onClick = onClick)
                    .padding(vertical = Spacing.md),
                horizontalArrangement = Arrangement.spacedBy(Spacing.sm),
            ) {
                KitIcon("bookmark", size = 20.dp, tint = colors.foreground(0.8f), modifier = Modifier.padding(top = 2.dp))
                Column(verticalArrangement = Arrangement.spacedBy(Spacing.xs)) {
                    Text(
                        bookmark.note.ifEmpty { chapterTitle },
                        style = AppTheme.type.base,
                        color = colors.foreground,
                    )
                    Text(
                        Format.clock(bookmark.time),
                        style = AppTheme.type.xs.copy(fontFeatureSettings = "tnum"),
                        color = colors.foreground(0.6f),
                    )
                }
            }
            if (showDivider) HorizontalDivider(thickness = 0.5.dp, color = colors.border)
        }
    }
}

@Composable
private fun EmptyBookmarks() {
    Column(
        Modifier.fillMaxSize(),
        horizontalAlignment = Alignment.CenterHorizontally,
        verticalArrangement = Arrangement.spacedBy(Spacing.xxs, Alignment.CenterVertically),
    ) {
        Image(
            kitPainter("bookmarks-empty"),
            contentDescription = null,
            contentScale = ContentScale.Fit,
            modifier = Modifier.widthIn(max = 342.dp).fillMaxWidth().weight(1f, fill = false).padding(bottom = Spacing.lg),
        )
        Text("You don't have any bookmarks", style = AppTheme.type.baseMedium, color = AppTheme.colors.foreground)
        Text(
            "Save your favorite moments to revisit anytime.",
            style = AppTheme.type.xs,
            color = AppTheme.colors.foreground(0.6f),
            textAlign = TextAlign.Center,
        )
    }
}

/** Captures a note for the current playback position. */
@Composable
private fun AddBookmarkSheet(onDismiss: () -> Unit, onSave: (note: String, tag: BookmarkTag) -> Unit) {
    var note by rememberSaveable { mutableStateOf("") }
    var saved by remember { mutableStateOf(false) }
    val focus = remember { FocusRequester() }
    val scope = rememberCoroutineScope()
    val colors = AppTheme.colors

    ExtrasSheet(title = "", onDismiss = onDismiss) { dismiss ->
        Column(
            Modifier
                .fillMaxWidth()
                .height(190.dp)
                .padding(Spacing.md)
                .imePadding(),
            verticalArrangement = Arrangement.spacedBy(Spacing.md),
        ) {
            TextField(
                value = note,
                onValueChange = { note = it },
                placeholder = { Text("Note this moment...", style = AppTheme.type.base) },
                textStyle = AppTheme.type.base,
                colors = TextFieldDefaults.colors(
                    focusedContainerColor = Color.Transparent,
                    unfocusedContainerColor = Color.Transparent,
                    focusedIndicatorColor = Color.Transparent,
                    unfocusedIndicatorColor = Color.Transparent,
                    cursorColor = colors.foreground,
                    focusedTextColor = colors.foreground,
                    unfocusedTextColor = colors.foreground,
                    focusedPlaceholderColor = colors.foreground(0.5f),
                    unfocusedPlaceholderColor = colors.foreground(0.5f),
                ),
                modifier = Modifier.fillMaxWidth().weight(1f).focusRequester(focus),
            )
            SheetCapsuleButton("Add Bookmark", filled = false) {
                if (saved) return@SheetCapsuleButton
                saved = true
                onSave(note.trim(), BookmarkTag.Favorite)
                scope.launch {
                    delay(300)
                    dismiss()
                }
            }
        }
    }
    LaunchedEffect(Unit) {
        delay(150)
        runCatching { focus.requestFocus() }
    }
}

/** Full-width 48 pt capsule: filled with the primary color, or outlined. */
@Composable
internal fun SheetCapsuleButton(title: String, filled: Boolean, onClick: () -> Unit) {
    val colors = AppTheme.colors
    val base = Modifier.fillMaxWidth().height(48.dp).pressable(onClick = onClick)
    Box(
        if (filled) base.background(colors.primary, CircleShape) else base.border(1.dp, colors.border, CircleShape),
        contentAlignment = Alignment.Center,
    ) {
        Text(
            title,
            style = AppTheme.type.base.copy(fontWeight = FontWeight.Medium),
            color = if (filled) colors.primaryForeground else colors.foreground,
        )
    }
}

/** Mock bookmarks for a book. */
private fun mockBookmarks(book: Book): List<PlayerBookmark> {
    val last = (book.chapters.size - 1).coerceAtLeast(0)
    return listOf(
        PlayerBookmark(0, 765.0, "His morning laziness is just too real.", BookmarkTag.Favorite),
        PlayerBookmark(1, 2230.0, "Zakhar cracks me up here. 😅", BookmarkTag.Funny),
        PlayerBookmark(2, 4462.0, "He's finally talking about love.", BookmarkTag.Insight),
        PlayerBookmark(3, 7508.0, "That childhood dream scene is beautiful.", BookmarkTag.Quote),
        PlayerBookmark(4, 12171.0, "Wow... this letter hits hard.", BookmarkTag.Favorite),
    ).map { it.copy(chapterIndex = it.chapterIndex.coerceAtMost(last)) }
}
