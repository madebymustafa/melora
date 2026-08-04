package com.example.audiobook.feature.wrapped

import android.content.Context
import android.media.AudioAttributes
import android.media.MediaPlayer
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.setValue
import com.example.audiobook.R
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.Job
import kotlinx.coroutines.MainScope
import kotlinx.coroutines.delay
import kotlinx.coroutines.launch

/**
 * Looping background music for the Wrapped story (`res/raw/wrapped_music`,
 * Satie's Gymnopédie No. 1, CC0). Fades in and out and pauses while the
 * story is held.
 */
internal class WrappedMusic(private val context: Context) {
    var isMuted by mutableStateOf(false)
        private set

    private var player: MediaPlayer? = null
    private val scope: CoroutineScope = MainScope()
    private var fade: Job? = null
    private var volume = 0f
    private val fullVolume = 0.6f

    fun start() {
        if (player != null) return
        val audio = runCatching { MediaPlayer.create(context, R.raw.wrapped_music) }.getOrNull() ?: return
        audio.setAudioAttributes(
            AudioAttributes.Builder()
                .setUsage(AudioAttributes.USAGE_MEDIA)
                .setContentType(AudioAttributes.CONTENT_TYPE_MUSIC)
                .build(),
        )
        audio.isLooping = true
        audio.setVolume(0f, 0f)
        audio.start()
        player = audio
        fadeTo(if (isMuted) 0f else fullVolume, 1500)
    }

    /** Fades out and releases the player. */
    fun stop() {
        val audio = player ?: return
        player = null
        fade?.cancel()
        val from = volume
        CoroutineScope(Dispatchers.Main).launch {
            val steps = 8
            for (i in 1..steps) {
                val v = from * (1 - i / steps.toFloat())
                runCatching { audio.setVolume(v, v) }
                delay(50)
            }
            runCatching { audio.stop() }
            audio.release()
        }
        scope.coroutineContext[Job]?.cancel()
    }

    fun setPaused(paused: Boolean) {
        val audio = player ?: return
        runCatching { if (paused) audio.pause() else audio.start() }
    }

    fun toggleMute() {
        isMuted = !isMuted
        fadeTo(if (isMuted) 0f else fullVolume, 250)
    }

    private fun fadeTo(target: Float, durationMillis: Long) {
        fade?.cancel()
        val from = volume
        fade = scope.launch {
            val steps = (durationMillis / 50).coerceAtLeast(1)
            for (i in 1..steps) {
                volume = from + (target - from) * i / steps
                player?.setVolume(volume, volume)
                delay(50)
            }
        }
    }
}
