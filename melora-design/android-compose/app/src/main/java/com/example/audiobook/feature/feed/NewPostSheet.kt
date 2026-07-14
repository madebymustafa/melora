package com.example.audiobook.feature.feed

import androidx.activity.compose.rememberLauncherForActivityResult
import androidx.activity.result.PickVisualMediaRequest
import androidx.activity.result.contract.ActivityResultContracts
import androidx.compose.animation.AnimatedVisibility
import androidx.compose.animation.animateContentSize
import androidx.compose.animation.core.tween
import androidx.compose.animation.fadeIn
import androidx.compose.animation.fadeOut
import androidx.compose.animation.slideInVertically
import androidx.compose.animation.slideOutVertically
import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.PaddingValues
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxHeight
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.imePadding
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.itemsIndexed
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.text.BasicTextField
import androidx.compose.material3.ExperimentalMaterial3Api
import androidx.compose.material3.ModalBottomSheet
import androidx.compose.material3.Text
import androidx.compose.material3.rememberModalBottomSheetState
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.rememberCoroutineScope
import androidx.compose.runtime.saveable.rememberSaveable
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.draw.drawBehind
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.draw.rotate
import androidx.compose.ui.focus.FocusRequester
import androidx.compose.ui.focus.focusRequester
import androidx.compose.ui.graphics.SolidColor
import androidx.compose.ui.hapticfeedback.HapticFeedbackType
import androidx.compose.ui.platform.LocalHapticFeedback
import androidx.compose.ui.text.font.FontStyle
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.TextDecoration
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.unit.dp
import com.example.audiobook.core.AppServices
import com.example.audiobook.core.Book
import com.example.audiobook.designsystem.AppTheme
import com.example.audiobook.designsystem.KitIcon
import com.example.audiobook.designsystem.Motion
import com.example.audiobook.designsystem.Radius
import com.example.audiobook.designsystem.Spacing
import com.example.audiobook.designsystem.appear
import com.example.audiobook.designsystem.components.BookCover
import com.example.audiobook.designsystem.components.GlassIconButton
import com.example.audiobook.designsystem.components.PrimaryButton
import com.example.audiobook.designsystem.pressable
import kotlinx.coroutines.launch

/**
 * Post composer sheet: growing text field, optional book or photo,
 * Cancel / Post bar. [onPost] receives the new post.
 */
@OptIn(ExperimentalMaterial3Api::class)
@Composable
internal fun NewPostSheet(onDismiss: () -> Unit, onPost: (FeedPost) -> Unit) {
    val sheetState = rememberModalBottomSheetState(skipPartiallyExpanded = true)
    val scope = rememberCoroutineScope()
    val close: () -> Unit = {
        scope.launch { sheetState.hide() }.invokeOnCompletion { onDismiss() }
    }
    ModalBottomSheet(
        onDismissRequest = onDismiss,
        sheetState = sheetState,
        containerColor = AppTheme.colors.background,
    ) {
        NewPostContent(onCancel = close, onPost = { onPost(it); close() })
    }
}

@Composable
private fun NewPostContent(onCancel: () -> Unit, onPost: (FeedPost) -> Unit) {
    val colors = AppTheme.colors
    var text by rememberSaveable { mutableStateOf("") }
    var bookId by rememberSaveable { mutableStateOf<String?>(null) }
    var photoUri by rememberSaveable { mutableStateOf<String?>(null) }
    var isBold by rememberSaveable { mutableStateOf(false) }
    var isItalic by rememberSaveable { mutableStateOf(false) }
    var isUnderlined by rememberSaveable { mutableStateOf(false) }
    var addsLocation by rememberSaveable { mutableStateOf(false) }
    var isPickingBook by rememberSaveable { mutableStateOf(false) }
    val focus = remember { FocusRequester() }
    val canPost = text.isNotBlank() || bookId != null || photoUri != null

    val photoPicker = rememberLauncherForActivityResult(ActivityResultContracts.PickVisualMedia()) { uri ->
        if (uri != null) {
            photoUri = uri.toString()
            bookId = null
        }
    }

    LaunchedEffect(Unit) { runCatching { focus.requestFocus() } }

    fun post() {
        val attachment = bookId?.let { FeedAttachment.Book(it) } ?: photoUri?.let { FeedAttachment.Image(it) }
        val me = FeedMock.me
        onPost(
            FeedPost(
                author = me,
                text = text.trim(),
                dateText = if (addsLocation) "Now · ${me.location}" else "Now",
                attachment = attachment,
                isBold = isBold,
                isItalic = isItalic,
                isUnderlined = isUnderlined,
            ),
        )
    }

    Column(
        Modifier
            .fillMaxWidth()
            .fillMaxHeight()
            .imePadding(),
    ) {
        // Top bar
        Row(
            Modifier
                .fillMaxWidth()
                .padding(horizontal = Spacing.md, vertical = Spacing.xs),
            verticalAlignment = Alignment.CenterVertically,
        ) {
            Text(
                "Cancel", style = AppTheme.type.sm, color = colors.foreground,
                modifier = Modifier.pressable(onClick = onCancel).padding(vertical = Spacing.xs),
            )
            Spacer(Modifier.weight(1f))
            Box(
                Modifier
                    .size(width = 68.dp, height = 40.dp)
                    .pressable(enabled = canPost) { post() }
                    .background(if (canPost) colors.primary else colors.primary.copy(alpha = 0.4f), CircleShape),
                contentAlignment = Alignment.Center,
            ) {
                Text("Post", style = AppTheme.type.smMedium, color = colors.primaryForeground)
            }
        }

        // Card
        Column(
            Modifier
                .weight(1f)
                .fillMaxWidth()
                .padding(start = Spacing.md, end = Spacing.md, bottom = Spacing.md)
                .appear()
                .clip(RoundedCornerShape(Radius.xl))
                .background(colors.elevated)
                .border(0.5.dp, colors.border, RoundedCornerShape(Radius.xl))
                .padding(Spacing.md)
                .animateContentSize(),
            verticalArrangement = Arrangement.spacedBy(Spacing.sm),
        ) {
            Row(horizontalArrangement = Arrangement.spacedBy(Spacing.sm + Spacing.xs)) {
                ProfileAvatar(FeedMock.me.avatarSymbol, FeedMock.me.avatarImage, 32.dp)
                Box(Modifier.weight(1f).padding(top = 4.dp)) {
                    val style = AppTheme.type.lg.copy(
                        color = colors.foreground,
                        fontWeight = if (isBold) FontWeight.SemiBold else FontWeight.Normal,
                        fontStyle = if (isItalic) FontStyle.Italic else FontStyle.Normal,
                        textDecoration = if (isUnderlined) TextDecoration.Underline else null,
                    )
                    if (text.isEmpty()) {
                        Text("What’s on your mind?", style = style.copy(color = colors.foregroundMuted, textDecoration = null))
                    }
                    BasicTextField(
                        value = text,
                        onValueChange = { text = it },
                        textStyle = style,
                        cursorBrush = SolidColor(colors.foreground),
                        maxLines = 12,
                        modifier = Modifier.fillMaxWidth().focusRequester(focus),
                    )
                }
            }
            if (addsLocation) {
                Row(
                    Modifier.padding(start = 32.dp + Spacing.sm + Spacing.xs),
                    horizontalArrangement = Arrangement.spacedBy(Spacing.xxs),
                    verticalAlignment = Alignment.CenterVertically,
                ) {
                    KitIcon("icon-map-pin", size = 12.dp, tint = colors.foreground(0.7f))
                    Text(FeedMock.me.location, style = AppTheme.type.xs, color = colors.foreground(0.7f))
                }
            }
            val attachmentInset = Modifier.padding(start = 32.dp + Spacing.sm + Spacing.xs)
            bookId?.let { id ->
                FeedBookCard(id, attachmentInset) { bookId = null }
            }
            photoUri?.let { uri ->
                Box(attachmentInset.fillMaxWidth().height(180.dp).clip(RoundedCornerShape(Radius.md))) {
                    UriImage(uri, Modifier.fillMaxWidth().height(180.dp))
                    GlassIconButton(
                        "xmark", size = 30.dp, contentDescription = "Remove photo",
                        modifier = Modifier.align(Alignment.TopEnd).padding(Spacing.xs),
                    ) { photoUri = null }
                }
            }
            Spacer(Modifier.weight(1f))
            Row(horizontalArrangement = Arrangement.spacedBy(Spacing.xs), verticalAlignment = Alignment.CenterVertically) {
                FormatIcon("icon-bold", isBold) { isBold = !isBold }
                FormatIcon("icon-italic", isItalic) { isItalic = !isItalic }
                FormatIcon("icon-underline", isUnderlined) { isUnderlined = !isUnderlined }
                Spacer(Modifier.weight(1f))
                FormatIcon("icon-image") {
                    photoPicker.launch(PickVisualMediaRequest(ActivityResultContracts.PickVisualMedia.ImageOnly))
                }
                FormatIcon("icon-book-open") { isPickingBook = true }
                FormatIcon("icon-map-pin", addsLocation) { addsLocation = !addsLocation }
            }
        }
    }

    if (isPickingBook) {
        AddBookSheet(
            selectedId = bookId,
            onDismiss = { isPickingBook = false },
            onSelect = { id ->
                bookId = id
                photoUri = null
            },
        )
    }
}

/** 14 dp format / attachment glyph inside a 40 dp tap target. */
@Composable
private fun FormatIcon(name: String, isActive: Boolean = false, onClick: () -> Unit) {
    val colors = AppTheme.colors
    Box(
        Modifier
            .size(40.dp)
            .pressable(onClick = onClick)
            .background(if (isActive) colors.foreground(0.08f) else colors.foreground(0f), CircleShape),
        contentAlignment = Alignment.Center,
    ) {
        KitIcon(name, size = 14.dp, tint = if (isActive) colors.foreground else colors.foreground(0.6f))
    }
}

// region Add book

private enum class BookScope(val title: String) {
    Finished("Finished"), Books("Books"), Author("Author"), Narrators("Narrators"), Series("Series"),
}

/** Searchable book picker used to attach a book to a post. */
@OptIn(ExperimentalMaterial3Api::class)
@Composable
internal fun AddBookSheet(selectedId: String?, onDismiss: () -> Unit, onSelect: (String) -> Unit) {
    val sheetState = rememberModalBottomSheetState()
    val scope = rememberCoroutineScope()
    val close: () -> Unit = {
        scope.launch { sheetState.hide() }.invokeOnCompletion { onDismiss() }
    }
    val repo = AppServices.repository
    val colors = AppTheme.colors
    val haptics = LocalHapticFeedback.current
    var query by rememberSaveable { mutableStateOf("") }
    var bookScope by rememberSaveable { mutableStateOf(BookScope.Finished) }
    var choice by rememberSaveable { mutableStateOf(selectedId) }

    val books = repo.books.filter { book ->
        if (query.isEmpty()) return@filter true
        val title = book.title.contains(query, ignoreCase = true)
        val author = repo.author(book.authorId)?.name?.contains(query, ignoreCase = true) ?: false
        when (bookScope) {
            BookScope.Books -> title
            BookScope.Author -> author
            else -> title || author
        }
    }

    LaunchedEffect(choice) { if (choice != null) sheetState.expand() }

    ModalBottomSheet(
        onDismissRequest = onDismiss,
        sheetState = sheetState,
        containerColor = colors.background,
    ) {
        Column(
            Modifier.fillMaxWidth().fillMaxHeight(),
            verticalArrangement = Arrangement.spacedBy(Spacing.md),
        ) {
            Row(
                Modifier.padding(horizontal = Spacing.md),
                horizontalArrangement = Arrangement.spacedBy(Spacing.sm),
                verticalAlignment = Alignment.CenterVertically,
            ) {
                FeedSearchField(query, { query = it }, Modifier.weight(1f))
                Text(
                    "Cancel", style = AppTheme.type.sm, color = colors.foreground,
                    modifier = Modifier.pressable(onClick = close),
                )
            }
            Column(
                Modifier
                    .weight(1f)
                    .fillMaxWidth()
                    .background(colors.elevated)
                    .drawBehind {
                        drawLine(colors.border, Offset.Zero, Offset(size.width, 0f), strokeWidth = 0.5.dp.toPx())
                    }
                    .padding(Spacing.md),
                verticalArrangement = Arrangement.spacedBy(Spacing.lg),
            ) {
                FeedSegmented(BookScope.entries, { it.title }, bookScope) { bookScope = it }
                Box(Modifier.weight(1f).fillMaxWidth()) {
                    if (books.isEmpty()) {
                        FeedSearchEmpty(query)
                    } else {
                        LazyColumn(
                            contentPadding = PaddingValues(bottom = Spacing.md),
                            verticalArrangement = Arrangement.spacedBy(Spacing.sm),
                        ) {
                            itemsIndexed(books, key = { _, book -> book.id }) { index, book ->
                                Column(
                                    Modifier.appear(minOf(index, 6) * Motion.STAGGER),
                                    verticalArrangement = Arrangement.spacedBy(Spacing.sm),
                                ) {
                                    if (index > 0) InsetDivider(82.dp)
                                    SelectableBookRow(book, isChosen = choice == book.id) {
                                        haptics.performHapticFeedback(HapticFeedbackType.SegmentTick)
                                        choice = if (choice == book.id) null else book.id
                                    }
                                }
                            }
                        }
                    }
                }
                AnimatedVisibility(
                    visible = choice != null,
                    enter = fadeIn(tween(200)) + slideInVertically(tween(250)) { it / 2 },
                    exit = fadeOut(tween(150)) + slideOutVertically(tween(200)) { it / 2 },
                ) {
                    PrimaryButton("Add book") {
                        choice?.let(onSelect)
                        close()
                    }
                }
            }
        }
    }
}

/** Book row with a round selection mark, cover, title, author and progress. */
@Composable
internal fun SelectableBookRow(
    book: Book,
    isChosen: Boolean,
    showsMore: Boolean = true,
    onClick: () -> Unit,
) {
    val colors = AppTheme.colors
    val repo = AppServices.repository
    Row(
        Modifier.fillMaxWidth().pressable(onClick = onClick),
        horizontalArrangement = Arrangement.spacedBy(Spacing.md),
        verticalAlignment = Alignment.CenterVertically,
    ) {
        Box(
            Modifier
                .size(24.dp)
                .background(if (isChosen) colors.primary else colors.background, CircleShape)
                .border(1.dp, if (isChosen) colors.primary else colors.border, CircleShape),
            contentAlignment = Alignment.Center,
        ) {
            if (isChosen) KitIcon("checkmark", size = 14.dp, tint = colors.primaryForeground)
        }
        BookCover(book, width = 64.dp)
        Column(Modifier.weight(1f), verticalArrangement = Arrangement.spacedBy(Spacing.xxs)) {
            Row(verticalAlignment = Alignment.CenterVertically) {
                Text(
                    book.title, style = titleStyle, color = colors.foreground,
                    maxLines = 1, overflow = TextOverflow.Ellipsis, modifier = Modifier.weight(1f),
                )
                if (showsMore) {
                    KitIcon("ellipsis", size = 12.dp, tint = colors.foreground(0.7f), modifier = Modifier.rotate(90f))
                }
            }
            Text(
                repo.author(book.authorId)?.name.orEmpty(), style = AppTheme.type.xs, color = colors.foreground(0.7f),
                maxLines = 1, overflow = TextOverflow.Ellipsis,
            )
            FeedBookStatus(book)
        }
    }
}

// endregion
