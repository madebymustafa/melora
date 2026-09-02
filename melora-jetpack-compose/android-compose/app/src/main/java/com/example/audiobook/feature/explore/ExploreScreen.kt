package com.example.audiobook.feature.explore

import androidx.activity.compose.BackHandler
import androidx.compose.animation.AnimatedVisibility
import androidx.compose.animation.Crossfade
import androidx.compose.animation.core.tween
import androidx.compose.animation.expandVertically
import androidx.compose.animation.fadeIn
import androidx.compose.animation.fadeOut
import androidx.compose.animation.shrinkVertically
import androidx.compose.foundation.gestures.snapping.SnapPosition
import androidx.compose.foundation.gestures.snapping.rememberSnapFlingBehavior
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.PaddingValues
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.LazyRow
import androidx.compose.foundation.lazy.items
import androidx.compose.foundation.lazy.rememberLazyListState
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material3.ExperimentalMaterial3Api
import androidx.compose.material3.SearchBarDefaults
import androidx.compose.material3.SegmentedButton
import androidx.compose.material3.SegmentedButtonDefaults
import androidx.compose.material3.SingleChoiceSegmentedButtonRow
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.key
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.saveable.rememberSaveable
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.graphicsLayer
import androidx.compose.ui.hapticfeedback.HapticFeedbackType
import androidx.compose.ui.layout.ContentScale
import androidx.compose.ui.layout.layout
import androidx.compose.ui.unit.Constraints
import androidx.compose.ui.platform.LocalFocusManager
import androidx.compose.ui.platform.LocalHapticFeedback
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.unit.dp
import com.example.audiobook.app.BookListRoute
import com.example.audiobook.app.BookRoute
import com.example.audiobook.app.CategoryRoute
import com.example.audiobook.app.LocalNavigator
import com.example.audiobook.core.AppServices
import com.example.audiobook.core.Category
import com.example.audiobook.designsystem.AppTheme
import com.example.audiobook.designsystem.KitIcon
import com.example.audiobook.designsystem.Radius
import com.example.audiobook.designsystem.Spacing
import com.example.audiobook.designsystem.appear
import com.example.audiobook.designsystem.components.AppScreen
import com.example.audiobook.designsystem.components.BookCover
import com.example.audiobook.designsystem.components.KitImage
import com.example.audiobook.designsystem.components.SectionHeader
import com.example.audiobook.designsystem.components.TitleStyle
import com.example.audiobook.designsystem.glass
import com.example.audiobook.designsystem.p3Hex
import com.example.audiobook.designsystem.pressable
import kotlin.math.abs
import kotlin.math.roundToInt

/** Explore tab: category landing page plus search with scopes, filter and sort. */
@OptIn(ExperimentalMaterial3Api::class)
@Composable
fun ExploreScreen() {
    val focusManager = LocalFocusManager.current
    var query by rememberSaveable { mutableStateOf("") }
    var isSearching by rememberSaveable { mutableStateOf(false) }
    var scope by rememberSaveable { mutableStateOf(ExploreScope.Books) }
    var filter by rememberSaveable(stateSaver = filterSaver) { mutableStateOf(ExploreFilter()) }
    var sort by rememberSaveable { mutableStateOf(ExploreSort.Popular) }
    val showsResults = isSearching || query.isNotEmpty()

    fun cancelSearch() {
        query = ""
        isSearching = false
        focusManager.clearFocus()
    }

    BackHandler(enabled = showsResults) { cancelSearch() }

    AppScreen(
        title = "Explore",
        titleStyle = TitleStyle.Inline,
        actions = { InboxToolbarActions() },
    ) { padding ->
        Column(Modifier.fillMaxSize().padding(top = padding.calculateTopPadding())) {
            SearchField(
                query = query,
                onQueryChange = { query = it },
                isSearching = isSearching,
                onStartSearch = { isSearching = true },
                onCancel = ::cancelSearch,
                onSubmit = { focusManager.clearFocus() },
            )
            AnimatedVisibility(
                visible = showsResults,
                enter = fadeIn(tween(300)) + expandVertically(tween(300)),
                exit = fadeOut(tween(200)) + shrinkVertically(tween(300)),
            ) {
                ScopePicker(scope) { scope = it }
            }
            Crossfade(showsResults, animationSpec = tween(300), label = "explore") { results ->
                if (results) {
                    Crossfade(scope, animationSpec = tween(300), label = "scope") { current ->
                        key(current) {
                            ExploreResults(
                                query = query,
                                scope = current,
                                filter = filter,
                                onFilterChange = { filter = it },
                                sort = sort,
                                onSortChange = { sort = it },
                                contentPadding = padding,
                                onBrowse = {
                                    cancelSearch()
                                    scope = ExploreScope.Books
                                    filter = ExploreFilter()
                                },
                            )
                        }
                    }
                } else {
                    Landing(padding)
                }
            }
        }
    }
}

@OptIn(ExperimentalMaterial3Api::class)
@Composable
private fun SearchField(
    query: String,
    onQueryChange: (String) -> Unit,
    isSearching: Boolean,
    onStartSearch: () -> Unit,
    onCancel: () -> Unit,
    onSubmit: () -> Unit,
) {
    val colors = AppTheme.colors
    Row(
        Modifier.fillMaxWidth().padding(start = Spacing.md, end = if (isSearching) Spacing.xs else Spacing.md, bottom = Spacing.xs),
        verticalAlignment = Alignment.CenterVertically,
    ) {
        SearchBarDefaults.InputField(
            query = query,
            onQueryChange = onQueryChange,
            onSearch = { onSubmit() },
            expanded = isSearching,
            onExpandedChange = { if (it) onStartSearch() },
            modifier = Modifier.weight(1f),
            placeholder = { Text("Search", style = AppTheme.type.lg, color = colors.foregroundMuted) },
            leadingIcon = { KitIcon("icon-search", size = 18.dp, tint = colors.foregroundMuted) },
            trailingIcon = if (query.isNotEmpty()) {
                {
                    KitIcon(
                        "icon-close", size = 16.dp, tint = colors.foregroundMuted,
                        modifier = Modifier.pressable { onQueryChange("") },
                    )
                }
            } else null,
            colors = SearchBarDefaults.inputFieldColors(
                focusedContainerColor = colors.muted,
                unfocusedContainerColor = colors.muted,
                focusedTextColor = colors.foreground,
                unfocusedTextColor = colors.foreground,
                cursorColor = colors.foreground,
            ),
        )
        AnimatedVisibility(visible = isSearching) {
            TextButton(onClick = onCancel) {
                Text("Cancel", style = AppTheme.type.baseMedium, color = colors.foreground)
            }
        }
    }
}

@OptIn(ExperimentalMaterial3Api::class)
@Composable
private fun ScopePicker(selection: ExploreScope, onSelect: (ExploreScope) -> Unit) {
    val haptics = LocalHapticFeedback.current
    SingleChoiceSegmentedButtonRow(Modifier.fillMaxWidth().padding(horizontal = Spacing.md, vertical = Spacing.xxs)) {
        ExploreScope.entries.forEachIndexed { index, scope ->
            SegmentedButton(
                selected = scope == selection,
                onClick = {
                    if (scope != selection) haptics.performHapticFeedback(HapticFeedbackType.SegmentTick)
                    onSelect(scope)
                },
                shape = SegmentedButtonDefaults.itemShape(index, ExploreScope.entries.size),
                icon = {},
                colors = segmentedColors(),
                label = { Text(scope.title, style = AppTheme.type.smMedium, maxLines = 1) },
            )
        }
    }
}

// region Landing

@Composable
private fun Landing(padding: PaddingValues) {
    val repo = AppServices.repository
    val navigator = LocalNavigator.current
    val colors = AppTheme.colors
    val rows = repo.categories.withIndex().chunked(2)
    LazyColumn(
        Modifier.fillMaxSize(),
        contentPadding = PaddingValues(top = Spacing.sm, bottom = padding.calculateBottomPadding() + Spacing.sm),
    ) {
        item(key = "categories-title") {
            Text(
                "CATEGORIES", style = AppTheme.type.smMedium, color = colors.foreground(0.6f),
                modifier = Modifier.padding(horizontal = Spacing.md).padding(bottom = Spacing.sm),
            )
        }
        items(rows, key = { row -> row.first().value.id }) { row ->
            Row(
                Modifier.padding(horizontal = Spacing.md).padding(bottom = Spacing.sm),
                horizontalArrangement = Arrangement.spacedBy(10.dp),
            ) {
                row.forEach { (index, category) ->
                    CategoryChip(
                        category, index,
                        Modifier
                            .weight(1f)
                            .appear(minOf(index * 40, 400))
                            .pressable { navigator.push(CategoryRoute(category.id)) },
                    )
                }
                if (row.size == 1) Spacer(Modifier.weight(1f))
            }
        }
        repo.shelves.firstOrNull()?.let { shelf ->
            item(key = "just-for-you") {
                val books = repo.books(shelf)
                Column(
                    Modifier.padding(top = Spacing.lg - Spacing.sm).appear(400),
                    verticalArrangement = Arrangement.spacedBy(Spacing.sm),
                ) {
                    SectionHeader(
                        "Just for You",
                        Modifier.padding(horizontal = Spacing.md),
                        onAction = { navigator.push(BookListRoute("Just for You", shelf.bookIds)) },
                    )
                    val rowState = rememberLazyListState()
                    LazyRow(
                        state = rowState,
                        flingBehavior = rememberSnapFlingBehavior(rowState, SnapPosition.Start),
                        contentPadding = PaddingValues(horizontal = Spacing.md),
                        horizontalArrangement = Arrangement.spacedBy(Spacing.md),
                    ) {
                        items(books, key = { it.id }) { book ->
                            Column(
                                Modifier.width(158.dp).pressable { navigator.push(BookRoute(book.id)) },
                                verticalArrangement = Arrangement.spacedBy(Spacing.xs),
                            ) {
                                BookCover(book, width = 158.dp, cornerRadius = Radius.sm)
                                Column(verticalArrangement = Arrangement.spacedBy(Spacing.xxs)) {
                                    Text(
                                        book.title, style = AppTheme.type.smMedium, color = colors.foreground,
                                        maxLines = 1, overflow = TextOverflow.Ellipsis,
                                    )
                                    Text(
                                        repo.author(book.authorId)?.name.orEmpty(), style = AppTheme.type.xs,
                                        color = colors.foreground(0.6f), maxLines = 1, overflow = TextOverflow.Ellipsis,
                                    )
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}

/** Placement of the pattern image inside a chip, in fractions of the chip size. Negative sizes mirror it. */
private class ChipPattern(val image: String, val opacity: Float, val w: Float, val h: Float, val left: Float, val top: Float)

private val chipPatterns = listOf(
    ChipPattern("category-pattern-a", 0.2f, 1.6396f, 5.2723f, -0.5333f, -0.8108f),
    ChipPattern("category-pattern-a", 0.4f, 1.4833f, 5.1346f, 0f, -0.1731f),
    ChipPattern("category-pattern-a", 0.2f, 1.7722f, 5.0979f, -0.1889f, -1.5402f),
    ChipPattern("category-pattern-b", 0.2f, 1.6396f, 4.5416f, -0.5333f, -2.7339f),
    ChipPattern("category-pattern-b", 0.2f, 1.6146f, 4.3639f, 0f, -1.3255f),
    ChipPattern("category-pattern-b", 0.2f, -1.2137f, -3.9429f, 1.0692f, 3.2692f),
    ChipPattern("category-pattern-b", 0.2f, 1.6146f, 4.3639f, -0.2849f, -2.4019f),
    ChipPattern("category-pattern-b", 0.2f, -1.2137f, -3.9429f, 1.1512f, 2.47f),
    ChipPattern("category-pattern-b", 0.2f, 1.6146f, 4.3639f, -0.607f, -1.087f),
    ChipPattern("category-pattern-b", 0.2f, -1.2137f, -3.9429f, 1.2013f, 1.4674f),
)

/** Category tile: tinted glass with a decorative pattern showing through at low opacity. */
@Composable
private fun CategoryChip(category: Category, index: Int, modifier: Modifier = Modifier) {
    val shape = RoundedCornerShape(Radius.lg)
    val pattern = chipPatterns[index % chipPatterns.size]
    Box(modifier.glass(shape, tint = p3Hex(category.color)).clip(shape)) {
        KitImage(
            pattern.image,
            contentScale = ContentScale.FillBounds,
            modifier = Modifier
                .matchParentSize()
                .layout { measurable, constraints ->
                    val w = constraints.maxWidth
                    val h = constraints.maxHeight
                    val placeable = measurable.measure(
                        Constraints.fixed((w * abs(pattern.w)).roundToInt(), (h * abs(pattern.h)).roundToInt())
                    )
                    val x = if (pattern.w < 0) pattern.left + pattern.w else pattern.left
                    val y = if (pattern.h < 0) pattern.top + pattern.h else pattern.top
                    layout(w, h) { placeable.place((w * x).roundToInt(), (h * y).roundToInt()) }
                }
                .graphicsLayer {
                    alpha = pattern.opacity
                    scaleX = if (pattern.w < 0) -1f else 1f
                    scaleY = if (pattern.h < 0) -1f else 1f
                },
        )
        Text(
            category.name,
            style = AppTheme.type.baseMedium,
            color = AppTheme.colors.foreground(0.9f),
            maxLines = 1,
            overflow = TextOverflow.Ellipsis,
            modifier = Modifier.fillMaxWidth().padding(Spacing.md),
        )
    }
}

// endregion

private val filterSaver = androidx.compose.runtime.saveable.Saver<ExploreFilter, List<Any?>>(
    save = {
        listOf(it.categoryId, it.language, it.format.name, it.lengthHours.start, it.lengthHours.endInclusive, it.friendsReading, it.mostListened)
    },
    restore = {
        ExploreFilter(
            categoryId = it[0] as String?,
            language = it[1] as String?,
            format = ExploreFormat.valueOf(it[2] as String),
            lengthHours = (it[3] as Float)..(it[4] as Float),
            friendsReading = it[5] as Boolean,
            mostListened = it[6] as Boolean,
        )
    },
)
