package com.example.audiobook.feature.explore

import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.PaddingValues
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.itemsIndexed
import androidx.compose.foundation.lazy.rememberLazyListState
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.platform.LocalFocusManager
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.unit.dp
import com.example.audiobook.app.AuthorRoute
import com.example.audiobook.app.BookRoute
import com.example.audiobook.app.LocalNavigator
import com.example.audiobook.app.NarratorRoute
import com.example.audiobook.app.SeriesRoute
import com.example.audiobook.core.AppServices
import com.example.audiobook.core.Book
import com.example.audiobook.core.Series
import com.example.audiobook.designsystem.AppTheme
import com.example.audiobook.designsystem.KitIcon
import com.example.audiobook.designsystem.Radius
import com.example.audiobook.designsystem.Spacing
import com.example.audiobook.designsystem.appear
import com.example.audiobook.designsystem.components.Avatar
import com.example.audiobook.designsystem.components.BookCover
import com.example.audiobook.designsystem.components.Format
import com.example.audiobook.designsystem.pressable

/** Search results for the active scope, with a filter/sort bar and an empty state. */
@Composable
internal fun ExploreResults(
    query: String,
    scope: ExploreScope,
    filter: ExploreFilter,
    onFilterChange: (ExploreFilter) -> Unit,
    sort: ExploreSort,
    onSortChange: (ExploreSort) -> Unit,
    contentPadding: PaddingValues,
    onBrowse: () -> Unit,
) {
    val repo = AppServices.repository
    val player = AppServices.player
    val navigator = LocalNavigator.current
    val context = LocalContext.current
    val focusManager = LocalFocusManager.current
    val engine = remember(repo) { ExploreSearchEngine(repo) }
    var showFilter by remember { mutableStateOf(false) }
    var showSort by remember { mutableStateOf(false) }

    val books = remember(query, filter, sort) { engine.books(query, filter, sort) }
    val authors = remember(query) { engine.authors(query) }
    val narrators = remember(query) { engine.narrators(query) }
    val series = remember(query) { engine.series(query) }
    val isEmpty = when (scope) {
        ExploreScope.Books -> books.isEmpty()
        ExploreScope.Authors -> authors.isEmpty()
        ExploreScope.Narrators -> narrators.isEmpty()
        ExploreScope.Series -> series.isEmpty()
    }

    val listState = rememberLazyListState()
    LaunchedEffect(listState.isScrollInProgress) {
        if (listState.isScrollInProgress) focusManager.clearFocus()
    }

    LazyColumn(
        state = listState,
        modifier = Modifier.fillMaxSize(),
        contentPadding = PaddingValues(start = Spacing.md, end = Spacing.md, bottom = contentPadding.calculateBottomPadding()),
    ) {
        if (isEmpty) {
            item(key = "empty") { EmptyResults(query, onBrowse) }
        } else {
            item(key = "toolbar") {
                ExploreToolbar(
                    onFilter = { showFilter = true },
                    onSort = { showSort = true },
                    modifier = Modifier
                        .padding(top = Spacing.md, bottom = Spacing.lg - Spacing.sm)
                        .appear(),
                )
            }
            when (scope) {
                ExploreScope.Books -> itemsIndexed(books, key = { _, b -> b.id }) { index, book ->
                    BookResultRow(
                        book = book,
                        author = repo.author(book.authorId)?.name.orEmpty(),
                        progress = repo.user.progress[book.id] ?: 0,
                        showsDivider = index < books.lastIndex,
                        actions = listOf(
                            MoreAction("Play", "play.fill") { player.play(book) },
                            MoreAction("Share", "square.and.arrow.up") { shareText(context, book.title) },
                        ),
                        modifier = Modifier.animateItem().rowStyle(index) { navigator.push(BookRoute(book.id)) },
                    )
                }
                ExploreScope.Authors -> itemsIndexed(authors, key = { _, a -> a.id }) { index, author ->
                    val titles = repo.booksByAuthor(author.id)
                    PersonResultRow(
                        name = author.name, image = author.avatarImage, symbol = author.avatarSymbol,
                        followers = author.followers, titleCount = titles.size,
                        newRelease = if (index == 0) titles.lastOrNull()?.title else null,
                        showsDivider = index < authors.lastIndex,
                        actions = listOf(
                            MoreAction("View Profile", "person.fill") { navigator.push(AuthorRoute(author.id)) },
                            MoreAction("Share", "square.and.arrow.up") { shareText(context, author.name) },
                        ),
                        modifier = Modifier.animateItem().rowStyle(index) { navigator.push(AuthorRoute(author.id)) },
                    )
                }
                ExploreScope.Narrators -> itemsIndexed(narrators, key = { _, n -> n.id }) { index, narrator ->
                    PersonResultRow(
                        name = narrator.name, image = narrator.avatarImage, symbol = narrator.avatarSymbol,
                        followers = narrator.followers, titleCount = repo.booksByNarrator(narrator.id).size,
                        newRelease = null,
                        showsDivider = index < narrators.lastIndex,
                        actions = listOf(
                            MoreAction("View Profile", "person.fill") { navigator.push(NarratorRoute(narrator.id)) },
                            MoreAction("Share", "square.and.arrow.up") { shareText(context, narrator.name) },
                        ),
                        modifier = Modifier.animateItem().rowStyle(index) { navigator.push(NarratorRoute(narrator.id)) },
                    )
                }
                ExploreScope.Series -> itemsIndexed(series, key = { _, s -> s.id }) { index, item ->
                    val seriesBooks = repo.books(item.bookIds)
                    SeriesResultRow(
                        series = item, books = seriesBooks,
                        authorName = seriesBooks.firstOrNull()?.let { repo.author(it.authorId)?.name }.orEmpty(),
                        showsDivider = index < series.lastIndex,
                        actions = buildList {
                            seriesBooks.firstOrNull()?.let { first -> add(MoreAction("Play First Book", "play.fill") { player.play(first) }) }
                            add(MoreAction("Share", "square.and.arrow.up") { shareText(context, item.title) })
                        },
                        modifier = Modifier.animateItem().rowStyle(index) { navigator.push(SeriesRoute(item.id)) },
                    )
                }
            }
        }
    }

    if (showFilter) {
        ExploreFilterSheet(filter = filter, onApply = onFilterChange, onDismiss = { showFilter = false })
    }
    if (showSort) {
        ExploreSortSheet(sort = sort, onSelect = onSortChange, onDismiss = { showSort = false })
    }
}

/** Staggered entrance and tap handling for a result row. */
private fun Modifier.rowStyle(index: Int, onClick: () -> Unit): Modifier =
    appear(delayMillis = minOf(index * 40, 400), offset = 8.dp).pressable(onClick = onClick)

@Composable
private fun EmptyResults(query: String, onBrowse: () -> Unit) {
    val colors = AppTheme.colors
    Column(
        Modifier.fillMaxWidth().padding(top = 80.dp).appear(),
        horizontalAlignment = Alignment.CenterHorizontally,
    ) {
        ExploreEmptyIllustration(modifier = Modifier.padding(bottom = 28.dp))
        Column(horizontalAlignment = Alignment.CenterHorizontally, verticalArrangement = Arrangement.spacedBy(Spacing.xxs)) {
            Text(
                "No results for ‘$query’", style = AppTheme.type.baseMedium, color = colors.foreground,
                textAlign = TextAlign.Center,
            )
            Text(
                "Try a different keyword or check the library", style = AppTheme.type.xs,
                color = colors.foregroundMuted, textAlign = TextAlign.Center,
            )
        }
        ExplorePillButton("Browse Popular Titles", Modifier.padding(top = Spacing.lg + Spacing.xs), onClick = onBrowse)
    }
}

/** Book result row with cover, author and progress or finished state. */
@Composable
private fun BookResultRow(
    book: Book,
    author: String,
    progress: Int,
    showsDivider: Boolean,
    actions: List<MoreAction>,
    modifier: Modifier = Modifier,
) {
    val colors = AppTheme.colors
    val remaining = (book.durationSeconds - progress).coerceAtLeast(0)
    val isFinished = progress >= book.durationSeconds
    ExploreRow(modifier, showsDivider = showsDivider, leading = {
        BookCover(book, width = 64.dp, cornerRadius = Radius.sm)
    }) {
        ExploreTitleLine(actions) {
            Text(book.title, style = AppTheme.type.xsMedium, color = colors.foreground, maxLines = 1, overflow = TextOverflow.Ellipsis)
        }
        Text(author, style = AppTheme.type.xs, color = colors.foreground(0.7f), maxLines = 1, overflow = TextOverflow.Ellipsis)
        when {
            isFinished -> Row(horizontalArrangement = Arrangement.spacedBy(Spacing.xxs), verticalAlignment = Alignment.CenterVertically) {
                KitIcon("icon-check", size = 12.dp, tint = colors.successBright)
                Text("Finished", style = AppTheme.type.xsMedium, color = colors.successBright)
            }
            progress > 0 -> Column(verticalArrangement = Arrangement.spacedBy(Spacing.xxs)) {
                ExploreProgressBar(progress.toFloat() / book.durationSeconds)
                Text("${Format.duration(remaining)} left", style = captionStyle, color = colors.foreground(0.6f))
            }
            else -> Text(Format.duration(book.durationSeconds), style = captionStyle, color = colors.foreground(0.6f))
        }
    }
}

/** Author or narrator result row. */
@Composable
private fun PersonResultRow(
    name: String,
    image: String?,
    symbol: String,
    followers: Int,
    titleCount: Int,
    newRelease: String?,
    showsDivider: Boolean,
    actions: List<MoreAction>,
    modifier: Modifier = Modifier,
) {
    val colors = AppTheme.colors
    val meta = colors.foreground(0.6f)
    ExploreRow(modifier, spacing = Spacing.xs, showsDivider = showsDivider, leading = {
        Avatar(image, symbol = symbol, size = 64.dp, seed = name)
    }) {
        ExploreTitleLine(actions) {
            Text(
                name, style = AppTheme.type.smMedium, color = colors.foreground(0.9f), maxLines = 1,
                overflow = TextOverflow.Ellipsis, modifier = Modifier.weight(1f, fill = false),
            )
            Box(Modifier.padding(start = Spacing.xxs)) { PersonVerifiedBadge() }
        }
        Row(horizontalArrangement = Arrangement.spacedBy(Spacing.xxs)) {
            Text("${ExploreCount.compact(followers)} Followers", style = AppTheme.type.xs, color = meta)
            Text("•", style = AppTheme.type.xs, color = colors.foreground(0.5f))
            Text(if (titleCount == 1) "1 Title" else "$titleCount Titles", style = AppTheme.type.xs, color = meta)
        }
        if (newRelease != null) {
            Row(horizontalArrangement = Arrangement.spacedBy(Spacing.xs), verticalAlignment = Alignment.CenterVertically) {
                KitIcon("icon-feather-plus", size = 12.dp, tint = meta)
                Text(
                    "New Release Coming: “$newRelease”", style = AppTheme.type.xs, color = meta,
                    maxLines = 1, overflow = TextOverflow.Ellipsis,
                )
            }
        }
    }
}

/** Series result row: cover with a "Series" tag, author and total length. */
@Composable
private fun SeriesResultRow(
    series: Series,
    books: List<Book>,
    authorName: String,
    showsDivider: Boolean,
    actions: List<MoreAction>,
    modifier: Modifier = Modifier,
) {
    val colors = AppTheme.colors
    ExploreRow(modifier, showsDivider = showsDivider, leading = {
        Box(contentAlignment = Alignment.BottomCenter) {
            val first = books.firstOrNull()
            if (first != null) {
                BookCover(first, width = 64.dp, cornerRadius = Radius.sm)
            } else {
                Box(Modifier.size(64.dp))
            }
            SeriesTag(Modifier.padding(bottom = Spacing.xxs))
        }
    }) {
        ExploreTitleLine(actions) {
            Text(series.title, style = AppTheme.type.xsMedium, color = colors.foreground, maxLines = 1, overflow = TextOverflow.Ellipsis)
        }
        Text(authorName, style = AppTheme.type.xs, color = colors.foreground(0.7f), maxLines = 1, overflow = TextOverflow.Ellipsis)
        Text(Format.duration(books.sumOf { it.durationSeconds }), style = AppTheme.type.xs, color = colors.foreground(0.6f))
    }
}
