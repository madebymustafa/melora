package com.example.audiobook.feature.bookshelf

import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.PaddingValues
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.offset
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.itemsIndexed
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.saveable.rememberSaveable
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.alpha
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.unit.dp
import com.example.audiobook.app.LocalNavigator
import com.example.audiobook.app.SeriesRoute
import com.example.audiobook.core.AppServices
import com.example.audiobook.core.Book
import com.example.audiobook.core.Series
import com.example.audiobook.designsystem.AppTheme
import com.example.audiobook.designsystem.Spacing
import com.example.audiobook.designsystem.components.BookCover
import com.example.audiobook.designsystem.components.Format
import com.example.audiobook.feature.explore.ExploreRow
import com.example.audiobook.feature.explore.MoreAction
import com.example.audiobook.feature.explore.SeriesTag

/** The Series section of the Bookshelf: one row per series with stacked covers. */
@Composable
internal fun BookshelfSeries(padding: PaddingValues, onExplore: () -> Unit) {
    val repo = AppServices.repository
    val player = AppServices.player
    val navigator = LocalNavigator.current
    val colors = AppTheme.colors
    var removedIds by rememberSaveable { mutableStateOf(setOf<String>()) }
    val items = repo.series.filter { it.id !in removedIds && repo.books(it.bookIds).isNotEmpty() }

    if (items.isEmpty()) {
        BookshelfEmptyState(BookshelfFilter.Series.emptyMessage, padding, onExplore)
        return
    }

    LazyColumn(Modifier.fillMaxSize(), contentPadding = PaddingValues(bottom = padding.calculateBottomPadding())) {
        itemsIndexed(items, key = { _, s -> s.id }) { index, series ->
            val books = repo.books(series.bookIds)
            val first = books.first()
            val author = repo.author(first.authorId)?.name.orEmpty()
            fun remove() { removedIds = removedIds + series.id }
            ShelfItem(
                index = index,
                modifier = Modifier.animateItem(),
                onClick = { navigator.push(SeriesRoute(series.id)) },
                menu = listOf(
                    MoreAction("Play First Book", "play.fill") { player.play(first) },
                    MoreAction("Remove Series", "trash", destructive = true) { remove() },
                ),
                endAction = SwipeAction("Remove", "trash", colors.destructive, removes = true) { remove() },
            ) { openMenu ->
                SeriesRow(series, books, author, showsDivider = index < items.lastIndex, onMore = openMenu)
            }
        }
    }
}

/** A series row: stacked covers with a "Series" tag, author and total length. */
@Composable
private fun SeriesRow(series: Series, books: List<Book>, author: String, showsDivider: Boolean, onMore: () -> Unit) {
    val colors = AppTheme.colors
    ExploreRow(showsDivider = showsDivider, leading = {
        Box(Modifier.size(72.dp, 64.dp)) {
            Box(Modifier.size(64.dp), contentAlignment = Alignment.BottomCenter) {
                if (books.size > 1) {
                    BookCover(books[1], width = 64.dp, modifier = Modifier.offset(x = 8.dp).alpha(0.6f))
                }
                BookCover(books[0], width = 64.dp)
                SeriesTag(Modifier.padding(bottom = Spacing.xxs))
            }
        }
    }) {
        Row(verticalAlignment = Alignment.CenterVertically, horizontalArrangement = Arrangement.spacedBy(Spacing.md)) {
            Text(
                series.title, style = AppTheme.type.smMedium, color = colors.foreground(0.9f),
                maxLines = 1, overflow = TextOverflow.Ellipsis, modifier = Modifier.weight(1f),
            )
            ShelfMoreIcon(onMore)
        }
        Text(author, style = AppTheme.type.sm, color = colors.foreground(0.7f), maxLines = 1, overflow = TextOverflow.Ellipsis)
        Text(Format.duration(books.sumOf { it.durationSeconds }), style = AppTheme.type.xs, color = colors.foreground(0.6f))
    }
}
