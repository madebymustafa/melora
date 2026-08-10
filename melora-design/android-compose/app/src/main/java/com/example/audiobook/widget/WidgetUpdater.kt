package com.example.audiobook.widget

import android.content.Context
import androidx.core.content.edit
import androidx.glance.appwidget.updateAll
import com.example.audiobook.core.PlayerController
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.SupervisorJob
import kotlinx.coroutines.launch

/** What the Continue Listening widget shows, stored in shared preferences. */
data class WidgetSnapshot(
    val bookId: String,
    val chapterTitle: String,
    /** 0…1 progress through the whole book. */
    val progress: Float,
    val secondsLeft: Int,
    val isPlaying: Boolean,
)

/**
 * Shares the current book with the home screen widget and refreshes it when
 * something it shows changes (book, chapter, play state or a percent of progress).
 */
object WidgetUpdater {
    private const val PREFS = "widget"
    private val scope = CoroutineScope(SupervisorJob() + Dispatchers.Default)
    private var lastKey = ""

    fun update(context: Context, player: PlayerController) {
        val book = player.book ?: return
        val chapters = book.chapters.size.coerceAtLeast(1)
        val progress = ((player.chapterIndex + player.progress) / chapters).coerceIn(0f, 1f)
        val snapshot = WidgetSnapshot(
            bookId = book.id,
            chapterTitle = player.chapter?.title.orEmpty(),
            progress = progress,
            secondsLeft = (book.durationSeconds * (1 - progress)).toInt(),
            isPlaying = player.isPlaying,
        )
        val key = "${book.id}|${player.chapterIndex}|${player.isPlaying}|${(progress * 100).toInt()}"
        if (key == lastKey) return
        lastKey = key
        save(context, snapshot)
        val app = context.applicationContext
        scope.launch { ContinueListeningWidget().updateAll(app) }
    }

    fun load(context: Context): WidgetSnapshot? {
        val prefs = context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
        val bookId = prefs.getString("bookId", null) ?: return null
        return WidgetSnapshot(
            bookId = bookId,
            chapterTitle = prefs.getString("chapterTitle", "").orEmpty(),
            progress = prefs.getFloat("progress", 0f),
            secondsLeft = prefs.getInt("secondsLeft", 0),
            isPlaying = prefs.getBoolean("isPlaying", false),
        )
    }

    private fun save(context: Context, s: WidgetSnapshot) {
        context.getSharedPreferences(PREFS, Context.MODE_PRIVATE).edit {
            putString("bookId", s.bookId)
            putString("chapterTitle", s.chapterTitle)
            putFloat("progress", s.progress)
            putInt("secondsLeft", s.secondsLeft)
            putBoolean("isPlaying", s.isPlaying)
        }
    }
}
