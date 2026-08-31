package com.example.audiobook.feature.categories

import android.content.Intent
import androidx.compose.animation.AnimatedContent
import androidx.compose.animation.fadeIn
import androidx.compose.animation.fadeOut
import androidx.compose.animation.togetherWith
import androidx.compose.foundation.Image
import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.BoxWithConstraints
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.PaddingValues
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.offset
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.requiredSize
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.layout.wrapContentSize
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.grid.GridCells
import androidx.compose.foundation.lazy.grid.LazyVerticalGrid
import androidx.compose.foundation.lazy.grid.itemsIndexed
import androidx.compose.foundation.lazy.itemsIndexed
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material3.DropdownMenu
import androidx.compose.material3.DropdownMenuItem
import androidx.compose.material3.ExperimentalMaterial3Api
import androidx.compose.material3.LinearProgressIndicator
import androidx.compose.material3.Text
import androidx.compose.material3.pulltorefresh.PullToRefreshBox
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.StrokeCap
import androidx.compose.ui.graphics.graphicsLayer
import androidx.compose.ui.hapticfeedback.HapticFeedbackType
import androidx.compose.ui.layout.ContentScale
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.platform.LocalHapticFeedback
import androidx.compose.ui.semantics.contentDescription
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.unit.dp
import com.example.audiobook.app.BookRoute
import com.example.audiobook.app.CategoryRoute
import com.example.audiobook.app.GiftRoute
import com.example.audiobook.app.LocalNavigator
import com.example.audiobook.app.Screen
import com.example.audiobook.core.AppServices
import com.example.audiobook.core.Book
import com.example.audiobook.core.Category
import com.example.audiobook.designsystem.AppTheme
import com.example.audiobook.designsystem.KitIcon
import com.example.audiobook.designsystem.Radius
import com.example.audiobook.designsystem.Spacing
import com.example.audiobook.designsystem.appear
import com.example.audiobook.designsystem.components.AppScreen
import com.example.audiobook.designsystem.components.BookCover
import com.example.audiobook.designsystem.components.Format
import com.example.audiobook.designsystem.components.TitleStyle
import com.example.audiobook.designsystem.components.kitPainter
import com.example.audiobook.designsystem.pressable
import kotlinx.coroutines.delay

/** The full category grid. */
data object CategoriesRoute : Screen {
    @Composable override fun Content() = CategoriesScreen()
}

/** Grid of all book categories. Tapping a tile opens [CategoryDetailScreen]. */
@Composable
fun CategoriesScreen() {
    val repo = AppServices.repository
    val nav = LocalNavigator.current
    AppScreen(title = "Categories", titleStyle = TitleStyle.Inline) { padding ->
        LazyVerticalGrid(
            columns = GridCells.Fixed(2),
            modifier = Modifier.fillMaxSize(),
            contentPadding = PaddingValues(
                start = Spacing.md,
                end = Spacing.md,
                top = padding.calculateTopPadding() + Spacing.sm,
                bottom = padding.calculateBottomPadding() + Spacing.md,
            ),
            horizontalArrangement = Arrangement.spacedBy(10.dp),
            verticalArrangement = Arrangement.spacedBy(Spacing.sm),
        ) {
            itemsIndexed(repo.categories, key = { _, c -> c.id }) { index, category ->
                CategoryTile(
                    category = category,
                    bookCount = repo.booksInCategory(category.id).size,
                    index = index,
                    modifier = Modifier
                        .appear(minOf(index * 40, 400))
                        .pressable { nav.push(CategoryRoute(category.id)) },
                )
            }
        }
    }
}

/** How a tile crops the shared pattern artwork (fractions of the tile size; negative size = rotated 180°). */
private data class PatternSpec(
    val image: String,
    val opacity: Float,
    val width: Float,
    val height: Float,
    val left: Float,
    val top: Float,
)

private val patterns = listOf(
    PatternSpec("category-pattern-a", 0.2f, 1.6396f, 5.2723f, -0.5333f, -0.8108f),
    PatternSpec("category-pattern-a", 0.4f, 1.4833f, 5.1346f, 0f, -0.1731f),
    PatternSpec("category-pattern-a", 0.2f, 1.7722f, 5.0979f, -0.1889f, -1.5402f),
    PatternSpec("category-pattern-b", 0.2f, 1.6396f, 4.5416f, -0.5333f, -2.7339f),
    PatternSpec("category-pattern-b", 0.2f, 1.6146f, 4.3639f, 0f, -1.3255f),
    PatternSpec("category-pattern-b", 0.2f, -1.2137f, -3.9429f, 1.0692f, 3.2692f),
    PatternSpec("category-pattern-b", 0.2f, 1.6146f, 4.3639f, -0.2849f, -2.4019f),
    PatternSpec("category-pattern-b", 0.2f, -1.2137f, -3.9429f, 1.1512f, 2.47f),
    PatternSpec("category-pattern-b", 0.2f, 1.6146f, 4.3639f, -0.607f, -1.087f),
    PatternSpec("category-pattern-b", 0.2f, -1.2137f, -3.9429f, 1.2013f, 1.4674f),
)

/** A single category card: elevated surface with decorative artwork and the name. */
@Composable
private fun CategoryTile(category: Category, bookCount: Int, index: Int, modifier: Modifier = Modifier) {
    val colors = AppTheme.colors
    val shape = RoundedCornerShape(Radius.lg)
    val spec = patterns[index % patterns.size]
    Box(
        modifier
            .fillMaxWidth()
            .height(52.dp)
            .clip(shape)
            .background(colors.elevated)
            .border(0.5.dp, colors.border, shape)
            .semantics { contentDescription = "${category.name}, $bookCount books" },
        contentAlignment = Alignment.CenterStart,
    ) {
        BoxWithConstraints(Modifier.matchParentSize()) {
            val flipped = spec.width < 0
            val w = maxWidth * kotlin.math.abs(spec.width)
            val h = maxHeight * kotlin.math.abs(spec.height)
            val x = maxWidth * (if (flipped) spec.left + spec.width else spec.left)
            val y = maxHeight * (if (spec.height < 0) spec.top + spec.height else spec.top)
            Image(
                kitPainter(spec.image),
                contentDescription = null,
                contentScale = ContentScale.FillBounds,
                modifier = Modifier
                    .wrapContentSize(Alignment.TopStart, unbounded = true)
                    .offset(x, y)
                    .requiredSize(w, h)
                    .graphicsLayer {
                        rotationZ = if (flipped) 180f else 0f
                        alpha = spec.opacity
                    },
            )
        }
        Text(
            category.name,
            style = AppTheme.type.baseMedium,
            color = colors.foreground(0.9f),
            maxLines = 1,
            overflow = TextOverflow.Ellipsis,
            modifier = Modifier.padding(horizontal = Spacing.md),
        )
    }
}

// MARK: Category detail

/** Lists the books of one category with progress and a follow toggle. */
@OptIn(ExperimentalMaterial3Api::class)
@Composable
fun CategoryDetailScreen(categoryId: String) {
    val repo = AppServices.repository
    val category = repo.category(categoryId) ?: return
    val books = remember(categoryId) { repo.booksInCategory(categoryId) }
    val colors = AppTheme.colors
    val haptics = LocalHapticFeedback.current
    var isFollowing by remember { mutableStateOf(false) }
    var isRefreshing by remember { mutableStateOf(false) }

    LaunchedEffect(isRefreshing) {
        if (isRefreshing) { delay(1000); isRefreshing = false }
    }

    AppScreen(
        title = category.name,
        titleStyle = TitleStyle.Inline,
        actions = {
            Row(
                Modifier
                    .padding(end = Spacing.sm)
                    .pressable {
                        isFollowing = !isFollowing
                        haptics.performHapticFeedback(HapticFeedbackType.SegmentTick)
                    }
                    .padding(horizontal = Spacing.xs, vertical = Spacing.xs),
                horizontalArrangement = Arrangement.spacedBy(Spacing.xs),
                verticalAlignment = Alignment.CenterVertically,
            ) {
                AnimatedContent(isFollowing, transitionSpec = { fadeIn() togetherWith fadeOut() }, label = "follow") { following ->
                    Row(horizontalArrangement = Arrangement.spacedBy(Spacing.xs), verticalAlignment = Alignment.CenterVertically) {
                        KitIcon(if (following) "checkmark" else "plus", size = 16.dp, tint = colors.foreground)
                        Text(if (following) "Following" else "Follow", style = AppTheme.type.baseMedium, color = colors.foreground)
                    }
                }
            }
        },
    ) { padding ->
        PullToRefreshBox(
            isRefreshing = isRefreshing,
            onRefresh = { isRefreshing = true },
            modifier = Modifier.fillMaxSize().padding(top = padding.calculateTopPadding()),
        ) {
            LazyColumn(
                Modifier.fillMaxSize(),
                contentPadding = PaddingValues(
                    start = Spacing.md,
                    end = Spacing.md,
                    bottom = padding.calculateBottomPadding(),
                ),
            ) {
                itemsIndexed(books, key = { _, b -> b.id }) { index, book ->
                    Column(Modifier.appear(minOf(index * 50, 400))) {
                        CategoryBookRow(
                            book = book,
                            authorName = repo.author(book.authorId)?.name ?: "",
                            listened = repo.user.progress[book.id] ?: 0,
                        )
                        if (index < books.size - 1) {
                            Box(Modifier.fillMaxWidth().padding(start = 80.dp).height(0.5.dp).background(colors.border))
                        }
                    }
                }
            }
        }
    }
}

/** One book row: cover, title, author and progress / duration, with a book menu. */
@Composable
private fun CategoryBookRow(book: Book, authorName: String, listened: Int) {
    val nav = LocalNavigator.current
    val context = LocalContext.current
    val colors = AppTheme.colors
    val isFinished = listened > 0 && listened >= book.durationSeconds
    val progress = if (book.durationSeconds > 0) minOf(1f, listened.toFloat() / book.durationSeconds) else 0f
    var menuOpen by remember { mutableStateOf(false) }

    Row(
        Modifier
            .fillMaxWidth()
            .pressable { nav.push(BookRoute(book.id)) }
            .padding(vertical = Spacing.sm)
            .height(64.dp),
        horizontalArrangement = Arrangement.spacedBy(Spacing.md),
    ) {
        BookCover(book, width = 64.dp, cornerRadius = Radius.sm)
        Column(Modifier.weight(1f), verticalArrangement = Arrangement.spacedBy(Spacing.xs)) {
            Text(book.title, style = AppTheme.type.baseMedium, color = colors.foreground, maxLines = 1, overflow = TextOverflow.Ellipsis)
            Text(authorName, style = AppTheme.type.xs, color = colors.foreground(0.7f), maxLines = 1, overflow = TextOverflow.Ellipsis)
            when {
                isFinished -> Row(horizontalArrangement = Arrangement.spacedBy(Spacing.xxs), verticalAlignment = Alignment.CenterVertically) {
                    KitIcon("checkmark", size = 12.dp, tint = colors.successBright)
                    Text("Finished", style = AppTheme.type.xs, color = colors.successBright)
                }
                listened > 0 -> Column(verticalArrangement = Arrangement.spacedBy(Spacing.xxs)) {
                    LinearProgressIndicator(
                        progress = { progress },
                        modifier = Modifier.width(100.dp),
                        color = colors.primary,
                        trackColor = colors.foreground(0.15f),
                        strokeCap = StrokeCap.Round,
                        gapSize = 0.dp,
                        drawStopIndicator = {},
                    )
                    Text("${Format.duration(book.durationSeconds - listened)} left", style = AppTheme.type.xs, color = colors.foreground(0.6f))
                }
                else -> Text(Format.duration(book.durationSeconds), style = AppTheme.type.xs, color = colors.foreground(0.6f))
            }
        }
        Box {
            Box(
                Modifier
                    .size(32.dp)
                    .pressable { menuOpen = true }
                    .semantics { contentDescription = "More" },
                contentAlignment = Alignment.TopEnd,
            ) {
                KitIcon("icon-ellipsis-vertical", size = 16.dp, tint = colors.foreground(0.8f))
            }
            DropdownMenu(
                expanded = menuOpen,
                onDismissRequest = { menuOpen = false },
                containerColor = colors.elevated,
            ) {
                DropdownMenuItem(
                    text = { Text("Gift This Book", style = AppTheme.type.base, color = colors.foreground) },
                    leadingIcon = { KitIcon("gift", size = 18.dp, tint = colors.foreground) },
                    onClick = { menuOpen = false; nav.push(GiftRoute(book.id)) },
                )
                DropdownMenuItem(
                    text = { Text("Share", style = AppTheme.type.base, color = colors.foreground) },
                    leadingIcon = { KitIcon("square.and.arrow.up", size = 18.dp, tint = colors.foreground) },
                    onClick = {
                        menuOpen = false
                        val send = Intent(Intent.ACTION_SEND).apply {
                            type = "text/plain"
                            putExtra(Intent.EXTRA_TEXT, "${book.title} by $authorName")
                        }
                        context.startActivity(Intent.createChooser(send, null))
                    },
                )
            }
        }
    }
}
