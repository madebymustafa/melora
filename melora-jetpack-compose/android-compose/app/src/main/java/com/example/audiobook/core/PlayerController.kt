package com.example.audiobook.core

import android.content.ComponentName
import android.content.Context
import androidx.compose.runtime.derivedStateOf
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableDoubleStateOf
import androidx.compose.runtime.mutableFloatStateOf
import androidx.compose.runtime.mutableIntStateOf
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.setValue
import androidx.core.content.ContextCompat
import androidx.media3.common.MediaItem
import androidx.media3.common.PlaybackParameters
import androidx.media3.common.Player
import androidx.media3.session.MediaController
import androidx.media3.session.SessionToken
import com.example.audiobook.playback.MediaCatalog
import com.example.audiobook.playback.PlaybackService
import com.example.audiobook.widget.WidgetUpdater
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.Job
import kotlinx.coroutines.SupervisorJob
import kotlinx.coroutines.delay
import kotlinx.coroutines.isActive
import kotlinx.coroutines.launch

/**
 * Single source of truth for audio playback, exposed as Compose state.
 *
 * Playback runs in [PlaybackService] (Media3 `MediaLibraryService`), so audio
 * keeps playing in the background with a media notification, lock-screen
 * controls and Android Auto. This class talks to it through a `MediaController`.
 *
 * Every book plays the bundled sample (`res/raw/sample.m4a`) unless a raw
 * resource named after the book id exists, see [MediaCatalog.audioUri].
 */
class PlayerController(
    private val context: Context,
    private val repo: MockRepository,
) {
    // region State

    var book by mutableStateOf<Book?>(null)
        private set
    var chapterIndex by mutableIntStateOf(0)
        private set
    var isPlaying by mutableStateOf(false)
        private set
    /** Position in the current chapter, in seconds. */
    var currentTime by mutableDoubleStateOf(0.0)
        private set
    /** Duration of the current chapter's audio, in seconds. */
    var duration by mutableDoubleStateOf(0.0)
        private set
    var rate by mutableFloatStateOf(1f)
        private set

    /** Sleep timer end time (epoch millis), if set. */
    var sleepDeadline by mutableStateOf<Long?>(null)
        private set

    /** Whether the full-screen player is shown. */
    var isExpanded by mutableStateOf(false)

    /** Number of visible full-height screens (chats) that hide the mini player and the tab bar. */
    var miniPlayerSuppressionCount by mutableIntStateOf(0)
    val isMiniPlayerSuppressed: Boolean get() = miniPlayerSuppressionCount > 0

    val chapter: Chapter? get() = book?.chapters?.getOrNull(chapterIndex)

    /** 0…1 progress within the current chapter. */
    val progress: Float by derivedStateOf { if (duration > 0) (currentTime / duration).toFloat().coerceIn(0f, 1f) else 0f }

    // endregion

    private val scope = CoroutineScope(SupervisorJob() + Dispatchers.Main)
    private var controller: MediaController? = null
    private val pending = mutableListOf<(MediaController) -> Unit>()
    private var ticker: Job? = null
    private var sleepJob: Job? = null

    init {
        val token = SessionToken(context, ComponentName(context, PlaybackService::class.java))
        val future = MediaController.Builder(context, token).buildAsync()
        future.addListener({
            val c = runCatching { future.get() }.getOrNull() ?: return@addListener
            controller = c
            c.addListener(listener)
            syncFrom(c)
            pending.forEach { it(c) }
            pending.clear()
        }, ContextCompat.getMainExecutor(context))
    }

    private fun withController(block: (MediaController) -> Unit) {
        controller?.let(block) ?: pending.add(block)
    }

    // region Playback

    /** Loads a book (if different) and starts playing. */
    fun play(book: Book, chapter: Int = 0) {
        if (this.book?.id != book.id || chapterIndex != chapter) load(book, chapter)
        resume()
    }

    /** Loads a book without starting playback (e.g. to restore the last session). */
    fun prepare(book: Book, chapter: Int = 0) = load(book, chapter)

    fun togglePlayPause() = if (isPlaying) pause() else resume()

    fun resume() {
        if (book == null) return
        isPlaying = true
        withController { it.play() }
    }

    fun pause() {
        isPlaying = false
        withController { it.pause() }
    }

    fun seek(seconds: Double) {
        val clamped = seconds.coerceIn(0.0, if (duration > 0) duration else seconds.coerceAtLeast(0.0))
        currentTime = clamped
        withController { it.seekTo((clamped * 1000).toLong()) }
    }

    fun skip(seconds: Double) = seek(currentTime + seconds)

    fun nextChapter() {
        val b = book ?: return
        if (chapterIndex + 1 >= b.chapters.size) return
        selectChapter(chapterIndex + 1, autoplay = isPlaying)
    }

    fun previousChapter() {
        if (currentTime > 3 || chapterIndex == 0) { seek(0.0); return }
        selectChapter(chapterIndex - 1, autoplay = isPlaying)
    }

    fun selectChapter(index: Int, autoplay: Boolean = true) {
        if (book == null) return
        chapterIndex = index
        currentTime = 0.0
        withController { it.seekTo(index, 0) }
        if (autoplay) resume()
    }

    fun changeRate(value: Float) {
        rate = value
        withController { it.playbackParameters = PlaybackParameters(value) }
    }

    /** Pauses playback after [minutes]. Pass `null` to cancel. */
    fun setSleepTimer(minutes: Int?) {
        sleepJob?.cancel()
        if (minutes == null) { sleepDeadline = null; return }
        sleepDeadline = System.currentTimeMillis() + minutes * 60_000L
        sleepJob = scope.launch {
            delay(minutes * 60_000L)
            pause()
            sleepDeadline = null
        }
    }

    // endregion

    private fun load(book: Book, chapter: Int) {
        this.book = book
        chapterIndex = chapter
        currentTime = 0.0
        val items = MediaCatalog.chapterItems(context, repo, book)
        withController {
            it.setMediaItems(items, chapter, 0)
            it.prepare()
        }
        WidgetUpdater.update(context, this)
    }

    private val listener = object : Player.Listener {
        override fun onEvents(player: Player, events: Player.Events) {
            syncFrom(player)
        }
    }

    /** Mirrors the session's player state (it may also change from the notification or Android Auto). */
    private fun syncFrom(player: Player) {
        val item: MediaItem? = player.currentMediaItem
        val (bookId, chapter) = MediaCatalog.parseChapterId(item?.mediaId)
        if (bookId != null) {
            if (book?.id != bookId) book = repo.book(bookId)
            chapterIndex = chapter
        }
        val wasPlaying = isPlaying
        isPlaying = player.playWhenReady && player.playbackState != Player.STATE_ENDED
        if (player.duration > 0) duration = player.duration / 1000.0
        currentTime = player.currentPosition / 1000.0
        rate = player.playbackParameters.speed
        if (isPlaying) startTicker() else ticker?.cancel()
        if (wasPlaying != isPlaying || bookId != null) WidgetUpdater.update(context, this)
    }

    private fun startTicker() {
        if (ticker?.isActive == true) return
        ticker = scope.launch {
            while (isActive) {
                controller?.let { currentTime = it.currentPosition / 1000.0 }
                delay(250)
            }
        }
    }
}
