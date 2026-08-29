package com.example.audiobook.feature.bookshelf

import androidx.compose.animation.AnimatedContent
import androidx.compose.animation.core.tween
import androidx.compose.animation.fadeIn
import androidx.compose.animation.fadeOut
import androidx.compose.animation.togetherWith
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.PaddingValues
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.itemsIndexed
import androidx.compose.material3.DropdownMenu
import androidx.compose.material3.DropdownMenuItem
import androidx.compose.material3.ExperimentalMaterial3Api
import androidx.compose.material3.SegmentedButton
import androidx.compose.material3.SegmentedButtonDefaults
import androidx.compose.material3.SingleChoiceSegmentedButtonRow
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.saveable.rememberSaveable
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.hapticfeedback.HapticFeedbackType
import androidx.compose.ui.platform.LocalHapticFeedback
import androidx.compose.ui.semantics.contentDescription
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.unit.dp
import com.example.audiobook.app.BookRoute
import com.example.audiobook.app.LocalNavigator
import com.example.audiobook.core.AppServices
import com.example.audiobook.core.Book
import com.example.audiobook.designsystem.AppTheme
import com.example.audiobook.designsystem.components.SegmentLabel
import com.example.audiobook.designsystem.KitIcon
import com.example.audiobook.designsystem.Spacing
import com.example.audiobook.designsystem.components.AppScreen
import com.example.audiobook.designsystem.components.TitleStyle
import com.example.audiobook.designsystem.pressable
import com.example.audiobook.feature.explore.InboxToolbarActions
import com.example.audiobook.feature.explore.MoreAction
import com.example.audiobook.feature.explore.segmentedColors

/**
 * The Bookshelf tab: filterable list of the user's books, with embedded
 * Series and Downloads sections and an empty state.
 */
@Composable
fun BookshelfScreen(forceEmpty: Boolean = false) {
    val navigator = LocalNavigator.current
    var filter by rememberSaveable { mutableStateOf(BookshelfFilter.All) }

    AppScreen(
        title = "Bookshelf",
        titleStyle = TitleStyle.Inline,
        actions = { InboxToolbarActions() },
    ) { padding ->
        Column(Modifier.fillMaxSize().padding(top = padding.calculateTopPadding())) {
            if (forceEmpty) {
                BookshelfEmptyState(BookshelfFilter.All.emptyMessage, padding) { navigator.openLibrary() }
                return@Column
            }
            BookshelfFilterBar(filter, Modifier.padding(top = Spacing.md)) { filter = it }
            var sort by rememberSaveable { mutableStateOf(BookshelfSort.Recent) }
            var isReversed by rememberSaveable { mutableStateOf(false) }
            ControlsRow(
                sort = sort,
                onSort = { sort = it },
                onReverse = { isReversed = !isReversed },
                modifier = Modifier.padding(top = Spacing.lg, bottom = Spacing.sm),
            )
            AnimatedContent(
                targetState = filter,
                transitionSpec = { fadeIn(tween(250)) togetherWith fadeOut(tween(200)) },
                modifier = Modifier.fillMaxWidth().weight(1f),
                label = "shelf",
            ) { current ->
                when (current) {
                    BookshelfFilter.Series -> BookshelfSeries(padding) { navigator.openLibrary() }
                    BookshelfFilter.Downloads -> Downloads(padding) { navigator.openLibrary() }
                    else -> ShelfBooks(current, sort, isReversed, padding)
                }
            }
        }
    }
}

/** Native segmented control for the top-level shelf filters. */
@OptIn(ExperimentalMaterial3Api::class)
@Composable
private fun BookshelfFilterBar(selection: BookshelfFilter, modifier: Modifier = Modifier, onSelect: (BookshelfFilter) -> Unit) {
    val haptics = LocalHapticFeedback.current
    SingleChoiceSegmentedButtonRow(modifier.fillMaxWidth().padding(horizontal = Spacing.md)) {
        BookshelfFilter.entries.forEachIndexed { index, item ->
            val selected = item == selection
            SegmentedButton(
                selected = selected,
                onClick = {
                    if (!selected) haptics.performHapticFeedback(HapticFeedbackType.SegmentTick)
                    onSelect(item)
                },
                shape = SegmentedButtonDefaults.itemShape(index, BookshelfFilter.entries.size),
                icon = {},
                colors = segmentedColors(),
                contentPadding = PaddingValues(horizontal = 2.dp),
                label = { SegmentLabel(item.title, selected) },
            )
        }
    }
}

/** "Filter" menu (sort order) on the left, reverse-order toggle on the right. */
@Composable
private fun ControlsRow(sort: BookshelfSort, onSort: (BookshelfSort) -> Unit, onReverse: () -> Unit, modifier: Modifier = Modifier) {
    val colors = AppTheme.colors
    val tint = colors.foreground(0.9f)
    val haptics = LocalHapticFeedback.current
    var menuOpen by remember { mutableStateOf(false) }
    Row(modifier.fillMaxWidth().height(16.dp).padding(horizontal = Spacing.md), verticalAlignment = Alignment.CenterVertically) {
        Box {
            Row(
                Modifier.pressable { menuOpen = true },
                horizontalArrangement = Arrangement.spacedBy(Spacing.xs),
                verticalAlignment = Alignment.CenterVertically,
            ) {
                KitIcon("icon-filter", size = 16.dp, tint = tint)
                Text("Filter", style = AppTheme.type.smMedium, color = tint)
            }
            DropdownMenu(expanded = menuOpen, onDismissRequest = { menuOpen = false }, containerColor = colors.elevated) {
                Text(
                    "Sort by", style = AppTheme.type.xsMedium, color = colors.foregroundMuted,
                    modifier = Modifier.padding(horizontal = Spacing.md, vertical = Spacing.xs),
                )
                BookshelfSort.entries.forEach { option ->
                    DropdownMenuItem(
                        text = { Text(option.title, style = AppTheme.type.base, color = colors.foreground) },
                        trailingIcon = if (option == sort) {
                            { KitIcon("icon-check", size = 16.dp, tint = colors.foreground) }
                        } else null,
                        onClick = { menuOpen = false; onSort(option) },
                    )
                }
            }
        }
        Spacer(Modifier.weight(1f))
        KitIcon(
            "icon-sort", size = 16.dp, tint = tint,
            modifier = Modifier
                .semantics { contentDescription = "Reverse order" }
                .pressable {
                    haptics.performHapticFeedback(HapticFeedbackType.ContextClick)
                    onReverse()
                },
        )
    }
}

/** All / Started / Finished book lists. */
@Composable
private fun ShelfBooks(filter: BookshelfFilter, sort: BookshelfSort, isReversed: Boolean, padding: PaddingValues) {
    val repo = AppServices.repository
    val player = AppServices.player
    val navigator = LocalNavigator.current
    val haptics = LocalHapticFeedback.current
    val colors = AppTheme.colors
    var removedIds by rememberSaveable { mutableStateOf(setOf<String>()) }
    var finishedIds by rememberSaveable { mutableStateOf(setOf("book-1984")) }

    fun listened(book: Book) = repo.user.progress[book.id] ?: 0
    fun authorName(book: Book) = repo.author(book.authorId)?.name.orEmpty()
    fun status(book: Book) = ShelfStatus.of(book, listened(book), book.id in finishedIds)
    fun toggleFinished(book: Book) {
        finishedIds = if (book.id in finishedIds) finishedIds - book.id else finishedIds + book.id
        haptics.performHapticFeedback(HapticFeedbackType.Confirm)
    }
    fun remove(book: Book) { removedIds = removedIds + book.id }

    val visible = repo.books
        .filter { it.id !in removedIds }
        .filter { book ->
            when (status(book)) {
                ShelfStatus.Fresh -> filter == BookshelfFilter.All
                is ShelfStatus.InProgress -> filter == BookshelfFilter.All || filter == BookshelfFilter.Started
                ShelfStatus.Finished -> filter == BookshelfFilter.All || filter == BookshelfFilter.Finished
            }
        }
        .let { list ->
            when (sort) {
                BookshelfSort.Recent -> list.sortedByDescending { listened(it) }
                BookshelfSort.Title -> list.sortedBy { it.title }
                BookshelfSort.Author -> list.sortedBy { authorName(it) }
                BookshelfSort.Duration -> list.sortedByDescending { it.durationSeconds }
            }
        }
        .let { if (isReversed) it.reversed() else it }

    if (visible.isEmpty()) {
        BookshelfEmptyState(filter.emptyMessage, padding) { navigator.openLibrary() }
        return
    }

    LazyColumn(Modifier.fillMaxSize(), contentPadding = PaddingValues(bottom = padding.calculateBottomPadding())) {
        itemsIndexed(visible, key = { _, book -> book.id }) { index, book ->
            val isFinished = book.id in finishedIds
            ShelfItem(
                index = index,
                modifier = Modifier.animateItem(),
                onClick = { navigator.push(BookRoute(book.id)) },
                menu = listOf(
                    MoreAction("Play", "play.fill") { player.play(book) },
                    if (isFinished) MoreAction("Mark as Unfinished", "arrow.uturn.backward.circle") { toggleFinished(book) }
                    else MoreAction("Mark as Finished", "checkmark.circle") { toggleFinished(book) },
                    MoreAction("Remove from Shelf", "trash", destructive = true) { remove(book) },
                ),
                endAction = SwipeAction("Remove", "trash", colors.destructive, removes = true) { remove(book) },
                startAction = SwipeAction(
                    if (isFinished) "Unfinished" else "Finished", "checkmark.circle", colors.success, removes = false,
                ) { toggleFinished(book) },
            ) { openMenu ->
                BookshelfRow(
                    book = book,
                    author = authorName(book),
                    status = status(book),
                    showsDivider = index < visible.lastIndex,
                    trailing = { ShelfMoreIcon(openMenu) },
                )
            }
        }
    }
}
