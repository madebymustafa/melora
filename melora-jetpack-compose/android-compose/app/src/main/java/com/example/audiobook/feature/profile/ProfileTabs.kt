package com.example.audiobook.feature.profile

import androidx.compose.animation.animateContentSize
import androidx.compose.animation.core.Animatable
import androidx.compose.animation.core.tween
import androidx.compose.foundation.ExperimentalFoundationApi
import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.combinedClickable
import androidx.compose.foundation.interaction.MutableInteractionSource
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.ColumnScope
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.imePadding
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.text.BasicTextField
import androidx.compose.material3.DropdownMenu
import androidx.compose.material3.DropdownMenuItem
import androidx.compose.material3.LinearProgressIndicator
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.runtime.snapshots.SnapshotStateList
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.rotate
import androidx.compose.ui.focus.FocusRequester
import androidx.compose.ui.focus.focusRequester
import androidx.compose.ui.graphics.SolidColor
import androidx.compose.ui.hapticfeedback.HapticFeedbackType
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.platform.LocalHapticFeedback
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.unit.dp
import com.example.audiobook.app.BookRoute
import com.example.audiobook.app.LocalNavigator
import com.example.audiobook.core.AppServices
import com.example.audiobook.core.Book
import com.example.audiobook.designsystem.AppTheme
import com.example.audiobook.designsystem.KitIcon
import com.example.audiobook.designsystem.Radius
import com.example.audiobook.designsystem.Spacing
import com.example.audiobook.designsystem.components.BookCover
import com.example.audiobook.designsystem.components.Format
import com.example.audiobook.designsystem.hexColor
import com.example.audiobook.designsystem.pressable
import kotlinx.coroutines.delay
import java.time.format.DateTimeFormatter
import java.util.Locale

// region Bookshelf

private class ShelfItem(val book: Book, val authorName: String, val listened: Int) {
    val isFinished get() = listened >= book.durationSeconds
    val fraction get() = (listened.toFloat() / maxOf(1, book.durationSeconds)).coerceAtMost(1f)
    val remaining get() = maxOf(0, book.durationSeconds - listened)
}

/** The user's books with listening progress (the profile's Bookshelf tab). */
@Composable
internal fun ProfileBookshelf() {
    val repo = AppServices.repository
    val items = remember {
        repo.books.take(8).mapIndexed { index, book ->
            val listened = repo.user.progress[book.id] ?: if (index % 3 == 2) book.durationSeconds else index % 3 * 1_800
            ShelfItem(book, repo.author(book.authorId)?.name.orEmpty(), listened)
        }
    }
    Column {
        items.forEachIndexed { index, item ->
            ShelfRow(item)
            if (index < items.lastIndex) InsetDivider(80.dp)
        }
    }
}

@Composable
private fun ShelfRow(item: ShelfItem) {
    val nav = LocalNavigator.current
    val context = LocalContext.current
    val colors = AppTheme.colors
    val bar = remember { Animatable(0f) }
    var menu by remember { mutableStateOf(false) }
    LaunchedEffect(Unit) {
        delay(250)
        bar.animateTo(1f, tween(800))
    }
    Row(
        Modifier
            .fillMaxWidth()
            .pressable { nav.push(BookRoute(item.book.id)) }
            .padding(vertical = Spacing.sm),
        verticalAlignment = Alignment.CenterVertically,
        horizontalArrangement = Arrangement.spacedBy(Spacing.md),
    ) {
        BookCover(item.book, width = 64.dp, cornerRadius = Radius.sm)
        Column(Modifier.weight(1f), verticalArrangement = Arrangement.spacedBy(4.dp)) {
            Text(item.book.title, style = AppTheme.type.smMedium, color = colors.foreground, maxLines = 1, overflow = TextOverflow.Ellipsis)
            Text(item.authorName, style = AppTheme.type.xs, color = colors.foregroundMuted)
            if (item.isFinished) {
                Row(verticalAlignment = Alignment.CenterVertically, horizontalArrangement = Arrangement.spacedBy(Spacing.xxs)) {
                    KitIcon("checkmark", size = 12.dp, tint = colors.successBright)
                    Text("Finished", style = AppTheme.type.xs, color = colors.successBright)
                }
            } else {
                LinearProgressIndicator(
                    progress = { item.fraction * bar.value },
                    modifier = Modifier
                        .padding(top = 4.dp)
                        .width(100.dp)
                        .height(4.dp),
                    color = colors.foreground,
                    trackColor = colors.foreground(0.12f),
                    gapSize = 0.dp,
                    drawStopIndicator = {},
                )
                Text("${Format.duration(item.remaining)} left", style = AppTheme.type.xs, color = colors.foreground(0.7f))
            }
        }
        Box {
            KitIcon(
                "lucide-ellipsis", size = 16.dp, tint = colors.foreground(0.7f),
                modifier = Modifier
                    .rotate(90f)
                    .pressable { menu = true },
            )
            DropdownMenu(expanded = menu, onDismissRequest = { menu = false }, containerColor = colors.elevated) {
                DropdownMenuItem(
                    text = { Text("Open Book", style = AppTheme.type.base) },
                    leadingIcon = { KitIcon("book.open", size = 18.dp) },
                    onClick = { menu = false; nav.push(BookRoute(item.book.id)) },
                )
                DropdownMenuItem(
                    text = { Text("Share", style = AppTheme.type.base) },
                    leadingIcon = { KitIcon("square.and.arrow.up", size = 18.dp) },
                    onClick = {
                        menu = false
                        shareText(context, "I'm listening to “${item.book.title}” by ${item.authorName}.")
                    },
                )
            }
        }
    }
}

// endregion

// region Notes

private val noteDate = DateTimeFormatter.ofPattern("MMM d", Locale.US)

/** Colorful sticky notes (the profile's Notes tab). Long-press for star and delete. */
@OptIn(ExperimentalFoundationApi::class)
@Composable
internal fun ProfileNotes(notes: SnapshotStateList<ProfileNote>, onEdit: (ProfileNote) -> Unit) {
    val haptics = LocalHapticFeedback.current
    fun toggleStar(note: ProfileNote) {
        val index = notes.indexOfFirst { it.id == note.id }
        if (index >= 0) notes[index] = notes[index].copy(isStarred = !notes[index].isStarred)
    }
    if (notes.isEmpty()) {
        Column(
            Modifier
                .fillMaxWidth()
                .padding(vertical = Spacing.xl),
            horizontalAlignment = Alignment.CenterHorizontally,
            verticalArrangement = Arrangement.spacedBy(Spacing.xs),
        ) {
            KitIcon("note.text", size = 40.dp, tint = AppTheme.colors.foregroundMuted)
            Text("No notes yet", style = AppTheme.type.xlSemibold, color = AppTheme.colors.foreground)
            Text("Jot down a thought while you listen.", style = AppTheme.type.base, color = AppTheme.colors.foregroundMuted)
        }
        return
    }
    Column(verticalArrangement = Arrangement.spacedBy(Spacing.md)) {
        notes.forEach { note ->
            var menu by remember(note.id) { mutableStateOf(false) }
            Box {
                NoteCard(
                    note = note,
                    onToggleStar = { toggleStar(note) },
                    modifier = Modifier.combinedClickable(
                        interactionSource = remember { MutableInteractionSource() },
                        indication = null,
                        onClick = { onEdit(note) },
                        onLongClick = {
                            haptics.performHapticFeedback(HapticFeedbackType.LongPress)
                            menu = true
                        },
                    ),
                )
                DropdownMenu(expanded = menu, onDismissRequest = { menu = false }, containerColor = AppTheme.colors.elevated) {
                    DropdownMenuItem(
                        text = { Text(if (note.isStarred) "Unstar" else "Star", style = AppTheme.type.base) },
                        leadingIcon = { KitIcon(if (note.isStarred) "star.slash" else "star", size = 18.dp) },
                        onClick = { menu = false; toggleStar(note) },
                    )
                    DropdownMenuItem(
                        text = { Text("Delete", style = AppTheme.type.base, color = AppTheme.colors.destructive) },
                        leadingIcon = { KitIcon("trash", size = 18.dp, tint = AppTheme.colors.destructive) },
                        onClick = { menu = false; notes.removeAll { it.id == note.id } },
                    )
                }
            }
        }
    }
}

@Composable
private fun NoteCard(note: ProfileNote, onToggleStar: () -> Unit, modifier: Modifier = Modifier) {
    val shape = RoundedCornerShape(Radius.lg)
    Box(
        modifier
            .fillMaxWidth()
            .background(note.swatch.fill, shape)
            .animateContentSize(),
    ) {
        Column(Modifier.padding(Spacing.md), verticalArrangement = Arrangement.spacedBy(Spacing.sm)) {
            Text(
                note.text,
                style = AppTheme.type.sm,
                color = note.swatch.ink,
                maxLines = 5,
                overflow = TextOverflow.Ellipsis,
                modifier = Modifier
                    .fillMaxWidth()
                    .padding(end = if (note.isStarred) Spacing.lg else 0.dp),
            )
            Text(note.date.format(noteDate), style = AppTheme.type.xs, color = note.swatch.ink.copy(alpha = 0.7f))
        }
        if (note.isStarred) {
            Box(
                Modifier
                    .align(Alignment.TopEnd)
                    .padding(Spacing.xs)
                    .size(28.dp)
                    .pressable(onClick = onToggleStar)
                    .background(hexColor("#FCD34D"), CircleShape),
                contentAlignment = Alignment.Center,
            ) {
                KitIcon("star.fill", size = 12.dp, tint = hexColor("#B45309"))
            }
        }
    }
}

// endregion

// region Add note

/** The note editor in a full-height sheet with Cancel and Done. */
@Composable
internal fun AddNoteSheet(editing: ProfileNote?, onSave: (ProfileNote) -> Unit, onDismiss: () -> Unit) {
    KitSheet(onDismiss = onDismiss) { dismiss ->
        var text by remember { mutableStateOf(editing?.text.orEmpty()) }
        var swatch by remember { mutableStateOf(editing?.swatch ?: NoteSwatch.Yellow) }
        val trimmed = text.trim()
        Row(
            Modifier
                .fillMaxWidth()
                .padding(horizontal = Spacing.xs),
            verticalAlignment = Alignment.CenterVertically,
        ) {
            TextButton(onClick = dismiss) {
                Text("Cancel", style = AppTheme.type.lg, color = AppTheme.colors.foreground)
            }
            Box(Modifier.weight(1f))
            TextButton(
                enabled = trimmed.isNotEmpty(),
                onClick = {
                    onSave(
                        ProfileNote(
                            id = editing?.id ?: java.util.UUID.randomUUID().toString(),
                            text = trimmed,
                            date = editing?.date ?: java.time.LocalDate.now(),
                            swatch = swatch,
                            isStarred = editing?.isStarred ?: false,
                        )
                    )
                    dismiss()
                },
            ) {
                Text(
                    "Done",
                    style = AppTheme.type.lg.copy(fontWeight = FontWeight.SemiBold),
                    color = AppTheme.colors.foreground(if (trimmed.isNotEmpty()) 1f else 0.4f),
                )
            }
        }
        NoteEditor(
            text = text,
            onText = { text = it },
            swatch = swatch,
            onSwatch = { swatch = it },
            modifier = Modifier
                .fillMaxWidth()
                .height(560.dp)
                .imePadding(),
        )
    }
}

/** Note editor: a colored card with a text field and the color picker. */
@Composable
internal fun NoteEditor(
    text: String,
    onText: (String) -> Unit,
    swatch: NoteSwatch,
    onSwatch: (NoteSwatch) -> Unit,
    modifier: Modifier = Modifier,
) {
    val haptics = LocalHapticFeedback.current
    val focus = remember { FocusRequester() }
    LaunchedEffect(Unit) { focus.requestFocus() }
    Column(
        modifier.padding(start = Spacing.md, end = Spacing.md, bottom = Spacing.xs),
    ) {
        Column(
            Modifier
                .fillMaxSize()
                .background(swatch.fill, RoundedCornerShape(Radius.xl))
                .padding(Spacing.md),
            verticalArrangement = Arrangement.spacedBy(Spacing.sm),
        ) {
            BasicTextField(
                value = text,
                onValueChange = onText,
                textStyle = AppTheme.type.lg.copy(color = swatch.ink),
                cursorBrush = SolidColor(swatch.ink),
                modifier = Modifier
                    .fillMaxWidth()
                    .weight(1f)
                    .focusRequester(focus),
                decorationBox = { inner ->
                    Box {
                        if (text.isEmpty()) {
                            Text("What's on your mind?", style = AppTheme.type.lg, color = swatch.ink.copy(alpha = 0.55f))
                        }
                        inner()
                    }
                },
            )
            Row(Modifier.fillMaxWidth()) {
                NoteSwatch.entries.forEach { option ->
                    Box(Modifier.weight(1f), contentAlignment = Alignment.Center) {
                        Box(
                            Modifier
                                .size(32.dp)
                                .pressable {
                                    if (option != swatch) haptics.performHapticFeedback(HapticFeedbackType.SegmentTick)
                                    onSwatch(option)
                                }
                                .background(option.dot, CircleShape)
                                .border(1.5.dp, option.ink.copy(alpha = if (option == swatch) 0.6f else 0f), CircleShape),
                        )
                    }
                }
            }
        }
    }
}

// endregion
