package com.example.audiobook

import android.content.Intent
import android.os.Bundle
import androidx.activity.ComponentActivity
import androidx.activity.SystemBarStyle
import androidx.activity.compose.setContent
import androidx.activity.enableEdgeToEdge
import androidx.compose.foundation.isSystemInDarkTheme
import androidx.compose.runtime.DisposableEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableIntStateOf
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.setValue
import com.example.audiobook.app.AppFlow
import com.example.audiobook.app.DebugGallery
import com.example.audiobook.app.DeepLink
import com.example.audiobook.app.DeepLinks
import com.example.audiobook.core.AppServices
import com.example.audiobook.designsystem.Appearance
import com.example.audiobook.designsystem.AudiobookTheme

/**
 * Single activity. Shows the app flow, or in debug builds the screen gallery:
 *
 * ```
 * adb shell am start -n com.example.audiobook/.MainActivity --ez gallery true
 * adb shell am start -n com.example.audiobook/.MainActivity --es screen purchase-success
 * ```
 */
class MainActivity : ComponentActivity() {

    private var galleryScreen by mutableStateOf<String?>(null)
    /** Bumped on every gallery request so the same id can be opened again. */
    private var galleryRequest by mutableIntStateOf(0)
    private var showGallery by mutableStateOf(false)

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        AppServices.init(this)
        readIntent(intent)

        setContent {
            val settings = AppServices.settings
            val dark = when (settings.appearance) {
                Appearance.Dark -> true
                Appearance.Light -> false
                Appearance.System -> isSystemInDarkTheme()
            }
            DisposableEffect(dark) {
                val style = if (dark) SystemBarStyle.dark(android.graphics.Color.TRANSPARENT)
                else SystemBarStyle.light(android.graphics.Color.TRANSPARENT, android.graphics.Color.TRANSPARENT)
                enableEdgeToEdge(statusBarStyle = style, navigationBarStyle = style)
                onDispose {}
            }
            AudiobookTheme(darkTheme = dark) {
                if (BuildConfig.DEBUG && (showGallery || galleryScreen != null)) {
                    DebugGallery(initialScreen = galleryScreen, request = galleryRequest)
                } else {
                    AppFlow()
                }
            }
        }
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        readIntent(intent)
    }

    private fun readIntent(intent: Intent?) {
        intent ?: return
        if (BuildConfig.DEBUG) {
            val screen = intent.getStringExtra(EXTRA_SCREEN)
            val gallery = intent.getBooleanExtra(EXTRA_GALLERY, false)
            if (screen != null || gallery) {
                galleryScreen = screen
                showGallery = true
                galleryRequest++
            }
        }
        when {
            intent.action == ACTION_OPEN_PLAYER -> DeepLinks.pending = DeepLink.Player
            intent.data?.scheme == "audiobook" -> DeepLinks.pending = when (intent.data?.host) {
                "play" -> DeepLink.Play
                "goals" -> DeepLink.Goals
                else -> DeepLink.Player
            }
        }
    }

    companion object {
        const val ACTION_OPEN_PLAYER = "com.example.audiobook.OPEN_PLAYER"
        /** Debug: open one screen of the gallery directly (`--es screen <id>`). */
        const val EXTRA_SCREEN = "screen"
        /** Debug: open the screen gallery (`--ez gallery true`). */
        const val EXTRA_GALLERY = "gallery"
    }
}
