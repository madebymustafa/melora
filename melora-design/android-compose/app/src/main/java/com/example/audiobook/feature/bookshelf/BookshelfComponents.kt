package com.example.audiobook.feature.bookshelf

import androidx.compose.animation.core.Spring
import androidx.compose.animation.core.animateFloatAsState
import androidx.compose.animation.core.spring
import androidx.compose.foundation.ExperimentalFoundationApi
import androidx.compose.foundation.background
import androidx.compose.foundation.combinedClickable
import androidx.compose.foundation.interaction.MutableInteractionSource
import androidx.compose.foundation.interaction.collectIsPressedAsState
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.PaddingValues
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.widthIn
import androidx.compose.material3.SwipeToDismissBox
import androidx.compose.material3.SwipeToDismissBoxValue
import androidx.compose.material3.Text
import androidx.compose.material3.rememberSwipeToDismissBoxState
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.rememberCoroutineScope
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.composed
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.graphicsLayer
import androidx.compose.ui.semantics.Role
import androidx.compose.ui.semantics.contentDescription
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.unit.dp
import com.example.audiobook.app.BookListRoute
import com.example.audiobook.app.Navigator
import com.example.audiobook.core.AppServices
import com.example.audiobook.core.Book
import com.example.audiobook.designsystem.AppTheme
import com.example.audiobook.designsystem.KitIcon
import com.example.audiobook.designsystem.Spacing
import com.example.audiobook.designsystem.appear
import com.example.audiobook.designsystem.components.BookCover
import com.example.audiobook.designsystem.components.Format
import com.example.audiobook.designsystem.pressable
import com.example.audiobook.feature.explore.ExploreEmptyIllustration
import com.example.audiobook.feature.explore.ExplorePillButton
import com.example.audiobook.feature.explore.ExploreProgressBar
import com.example.audiobook.feature.explore.ExploreRow
import com.example.audiobook.feature.explore.MoreAction
import com.example.audiobook.feature.explore.ShelfDropdown
import kotlinx.coroutines.launch

/** Top-level filters shown in the Bookshelf segmented control. */
internal enum class BookshelfFilter(val title: String, val emptyMessage: String) {
    All("All", "You don't have any books yet"),
    Started("Started", "You haven't started a book yet"),
    Finished("Finished", "No finished books yet"),
    Series("Series", "No series on your shelf yet"),
    Downloads("Downloads", "Nothing downloaded yet"),
}

/** Sort orders offered by the sort menu. */
internal enum class BookshelfSort(val title: String) {
    Recent("Recently Added"),
    Title("Title"),
    Author("Author"),
    Duration("Duration"),
}

/** Listening state of a book on the shelf. */
internal sealed interface ShelfStatus {
    data object Fresh : ShelfStatus
    data class InProgress(val fraction: Float, val secondsLeft: Int) : ShelfStatus
    data object Finished : ShelfStatus

    companion object {
        fun of(book: Book, listened: Int, isFinished: Boolean): ShelfStatus = when {
            isFinished -> Finished
            listened > 0 -> InProgress(
                fraction = listened.toFloat() / book.durationSeconds.coerceAtLeast(1),
                secondsLeft = (book.durationSeconds - listened).coerceAtLeast(0),
            )
            else -> Fresh
        }
    }
}

/** Caption lines under a book title: duration, progress or finished state. */
@Composable
internal fun BookshelfStatusLines(book: Book, status: ShelfStatus) {
    val colors = AppTheme.colors
    when (status) {
        ShelfStatus.Fresh -> Text(Format.duration(book.durationSeconds), style = AppTheme.type.xs, color = colors.foreground(0.6f))
        is ShelfStatus.InProgress -> Column(verticalArrangement = Arrangement.spacedBy(Spacing.xxs)) {
            ExploreProgressBar(status.fraction)
            Text("${Format.duration(status.secondsLeft)} left", style = AppTheme.type.xs, color = colors.foreground(0.6f))
        }
        ShelfStatus.Finished -> Row(horizontalArrangement = Arrangement.spacedBy(Spacing.xxs), verticalAlignment = Alignment.CenterVertically) {
            KitIcon("icon-check", size = 12.dp, tint = colors.successBright)
            Text("Finished", style = AppTheme.type.xsMedium, color = colors.successBright)
        }
    }
}

/** Trailing "more" glyph on a shelf row; opens the row's menu. */
@Composable
internal fun ShelfMoreIcon(onClick: () -> Unit) {
    Box(Modifier.semantics { contentDescription = "More" }.pressable(onClick = onClick)) {
        KitIcon("icon-ellipsis-vertical", size = 18.dp, tint = AppTheme.colors.foreground(0.9f))
    }
}

/** A list row: cover, title, author and listening status. */
@Composable
internal fun BookshelfRow(
    book: Book,
    author: String,
    status: ShelfStatus,
    showsDivider: Boolean,
    trailing: @Composable () -> Unit,
) {
    val colors = AppTheme.colors
    ExploreRow(showsDivider = showsDivider, leading = { BookCover(book, width = 64.dp) }) {
        Row(verticalAlignment = Alignment.CenterVertically, horizontalArrangement = Arrangement.spacedBy(Spacing.md)) {
            Text(
                book.title, style = AppTheme.type.smMedium, color = colors.foreground(0.9f),
                maxLines = 1, overflow = TextOverflow.Ellipsis, modifier = Modifier.weight(1f),
            )
            trailing()
        }
        Text(author, style = AppTheme.type.sm, color = colors.foreground(0.7f), maxLines = 1, overflow = TextOverflow.Ellipsis)
        BookshelfStatusLines(book, status)
    }
}

/** A trailing or leading swipe action. */
internal data class SwipeAction(val title: String, val icon: String, val color: Color, val removes: Boolean, val onAction: () -> Unit)

/**
 * Shelf list item: tap opens, long press or the more glyph opens a menu,
 * swipes run [endAction] (trailing) and [startAction] (leading).
 */
@Composable
internal fun ShelfItem(
    index: Int,
    menu: List<MoreAction>,
    onClick: () -> Unit,
    endAction: SwipeAction?,
    startAction: SwipeAction? = null,
    modifier: Modifier = Modifier,
    content: @Composable (openMenu: () -> Unit) -> Unit,
) {
    var menuOpen by remember { mutableStateOf(false) }
    val state = rememberSwipeToDismissBoxState()
    val scope = rememberCoroutineScope()
    val background = AppTheme.colors.background
    SwipeToDismissBox(
        state = state,
        modifier = modifier.appear(minOf(index * 40, 400), offset = 8.dp),
        enableDismissFromStartToEnd = startAction != null,
        enableDismissFromEndToStart = endAction != null,
        backgroundContent = {
            val action = when (state.dismissDirection) {
                SwipeToDismissBoxValue.StartToEnd -> startAction
                SwipeToDismissBoxValue.EndToStart -> endAction
                SwipeToDismissBoxValue.Settled -> null
            }
            if (action != null) {
                val alignEnd = state.dismissDirection == SwipeToDismissBoxValue.EndToStart
                Box(
                    Modifier.fillMaxSize().background(action.color).padding(horizontal = Spacing.lg),
                    contentAlignment = if (alignEnd) Alignment.CenterEnd else Alignment.CenterStart,
                ) {
                    Column(horizontalAlignment = Alignment.CenterHorizontally, verticalArrangement = Arrangement.spacedBy(Spacing.xxs)) {
                        KitIcon(action.icon, size = 20.dp, tint = Color.White)
                        Text(action.title, style = AppTheme.type.xsMedium, color = Color.White)
                    }
                }
            }
        },
        onDismiss = { value ->
            val action = if (value == SwipeToDismissBoxValue.EndToStart) endAction else startAction
            action?.onAction?.invoke()
            if (action?.removes != true) scope.launch { state.reset() }
        },
    ) {
        Box(
            Modifier
                .background(background)
                .shelfPressable(onClick = onClick, onLongClick = { menuOpen = true })
                .padding(horizontal = Spacing.md)
        ) {
            content { menuOpen = true }
            ShelfDropdown(menuOpen, onDismiss = { menuOpen = false }, actions = menu)
        }
    }
}

/** Press feedback (shrink and dim) with tap and long-press handling. */
@OptIn(ExperimentalFoundationApi::class)
private fun Modifier.shelfPressable(onClick: () -> Unit, onLongClick: () -> Unit): Modifier = composed {
    val source = remember { MutableInteractionSource() }
    val pressed by source.collectIsPressedAsState()
    val scale by animateFloatAsState(
        if (pressed) 0.98f else 1f,
        spring(dampingRatio = 0.7f, stiffness = Spring.StiffnessMedium),
        label = "press",
    )
    graphicsLayer {
        scaleX = scale; scaleY = scale
        alpha = if (pressed) 0.85f else 1f
    }.combinedClickable(
        interactionSource = source,
        indication = null,
        role = Role.Button,
        onLongClick = onLongClick,
        onClick = onClick,
    )
}

/** Illustration, message and call to action shown when a filter yields no books. */
@Composable
internal fun BookshelfEmptyState(message: String, contentPadding: PaddingValues, onExplore: () -> Unit) {
    val colors = AppTheme.colors
    Box(
        Modifier.fillMaxSize().padding(bottom = contentPadding.calculateBottomPadding()).padding(horizontal = Spacing.md),
        contentAlignment = Alignment.Center,
    ) {
        Column(horizontalAlignment = Alignment.CenterHorizontally) {
            ExploreEmptyIllustration(frontIcon = "icon-bookshelf", modifier = Modifier.padding(bottom = 28.dp).appear())
            Column(
                Modifier.appear(100),
                horizontalAlignment = Alignment.CenterHorizontally,
                verticalArrangement = Arrangement.spacedBy(Spacing.xxs),
            ) {
                Text(message, style = AppTheme.type.baseMedium, color = colors.foreground(0.9f), textAlign = TextAlign.Center)
                Text(
                    "Add your first one by searching or exploring the library.",
                    style = AppTheme.type.xs,
                    color = colors.foregroundMuted,
                    textAlign = TextAlign.Center,
                    modifier = Modifier.widthIn(max = 260.dp),
                )
            }
            ExplorePillButton(
                "Explore Library",
                Modifier.padding(top = Spacing.lg + Spacing.xs).appear(200),
                onClick = onExplore,
            )
        }
    }
}

/** Opens the full library as a book list. */
internal fun Navigator.openLibrary() {
    push(BookListRoute("All Books", AppServices.repository.books.map { it.id }))
}
