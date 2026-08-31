package com.example.audiobook.feature.bookshelf

import androidx.compose.animation.core.LinearEasing
import androidx.compose.animation.core.animateFloatAsState
import androidx.compose.animation.core.tween
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.PaddingValues
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.itemsIndexed
import androidx.compose.material3.CircularProgressIndicator
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateMapOf
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.rememberCoroutineScope
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.StrokeCap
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
import com.example.audiobook.designsystem.KitIcon
import com.example.audiobook.designsystem.pressable
import com.example.audiobook.feature.explore.MoreAction
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.delay
import kotlinx.coroutines.launch
import kotlin.random.Random

/** Download lifecycle of a single book. */
private sealed interface DownloadState {
    data object Idle : DownloadState
    data class Downloading(val progress: Float) : DownloadState
    data object Done : DownloadState
}

/** The Downloads section of the Bookshelf, with animated (simulated) download progress. */
@Composable
internal fun Downloads(padding: PaddingValues, onExplore: () -> Unit) {
    val repo = AppServices.repository
    val player = AppServices.player
    val navigator = LocalNavigator.current
    val haptics = LocalHapticFeedback.current
    val colors = AppTheme.colors
    val scope = rememberCoroutineScope()
    val states = remember { mutableStateMapOf<String, DownloadState>() }
    var removedIds by remember { mutableStateOf(setOf<String>()) }

    // Mock data: the first three books are listed as downloads.
    val books = repo.books.take(3).filter { it.id !in removedIds }

    fun start(book: Book) = scope.startDownload(book.id, states) {
        haptics.performHapticFeedback(HapticFeedbackType.Confirm)
    }

    LaunchedEffect(Unit) {
        val ids = repo.books.take(3).map { it.id }
        ids.getOrNull(0)?.let { states[it] = DownloadState.Done }
        ids.getOrNull(1)?.let { id -> repo.book(id)?.let(::start) }
    }

    if (books.isEmpty()) {
        BookshelfEmptyState(BookshelfFilter.Downloads.emptyMessage, padding, onExplore)
        return
    }

    LazyColumn(Modifier.fillMaxSize(), contentPadding = PaddingValues(bottom = padding.calculateBottomPadding())) {
        itemsIndexed(books, key = { _, b -> b.id }) { index, book ->
            val state = states[book.id] ?: DownloadState.Idle
            fun remove() {
                states.remove(book.id)
                removedIds = removedIds + book.id
            }
            ShelfItem(
                index = index,
                modifier = Modifier.animateItem(),
                onClick = { navigator.push(BookRoute(book.id)) },
                menu = listOf(
                    MoreAction("Play", "play.fill") { player.play(book) },
                    MoreAction("Remove Download", "trash", destructive = true) { remove() },
                ),
                endAction = SwipeAction("Remove", "trash", colors.destructive, removes = true) { remove() },
            ) {
                BookshelfRow(
                    book = book,
                    author = repo.author(book.authorId)?.name.orEmpty(),
                    status = ShelfStatus.of(book, repo.user.progress[book.id] ?: 0, isFinished = false),
                    showsDivider = index < books.lastIndex,
                    trailing = {
                        DownloadIcon(state) {
                            when (state) {
                                DownloadState.Idle -> start(book)
                                is DownloadState.Downloading -> states[book.id] = DownloadState.Idle
                                DownloadState.Done -> navigator.push(BookRoute(book.id))
                            }
                        }
                    },
                )
            }
        }
    }
}

/** Advances a simulated download until it completes or is cancelled. */
private fun CoroutineScope.startDownload(id: String, states: MutableMap<String, DownloadState>, onDone: () -> Unit) {
    states[id] = DownloadState.Downloading(0f)
    launch {
        while (true) {
            delay(80)
            val current = states[id] as? DownloadState.Downloading ?: return@launch
            val next = current.progress + Random.nextDouble(0.015, 0.04).toFloat()
            if (next >= 1f) {
                states[id] = DownloadState.Done
                onDone()
                return@launch
            }
            states[id] = DownloadState.Downloading(next)
        }
    }
}

/** Download state glyph: arrow when idle, native progress ring while downloading, check when done. */
@Composable
private fun DownloadIcon(state: DownloadState, onClick: () -> Unit) {
    val colors = AppTheme.colors
    Box(
        Modifier.size(18.dp).semantics { contentDescription = "Download" }.pressable(onClick = onClick),
        contentAlignment = Alignment.Center,
    ) {
        when (state) {
            DownloadState.Idle -> KitIcon("icon-download", size = 18.dp, tint = colors.destructive)
            is DownloadState.Downloading -> {
                val progress by animateFloatAsState(state.progress, tween(80, easing = LinearEasing), label = "download")
                CircularProgressIndicator(
                    progress = { progress },
                    modifier = Modifier.padding(2.dp).size(14.dp),
                    color = colors.destructive,
                    strokeWidth = 2.dp,
                    trackColor = Color.Transparent,
                    strokeCap = StrokeCap.Round,
                    gapSize = 0.dp,
                )
            }
            DownloadState.Done -> KitIcon("icon-check", size = 18.dp, tint = colors.successBright)
        }
    }
}
