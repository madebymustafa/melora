package com.example.audiobook.core

import android.annotation.SuppressLint
import android.content.Context

/**
 * Process-wide shared stores. The phone UI, the playback service (media
 * notification, Android Auto) and the widget all read the same instances,
 * so playback and data stay in sync everywhere.
 */
@SuppressLint("StaticFieldLeak") // Holds the application context only.
object AppServices {
    private lateinit var appContext: Context

    fun init(context: Context) {
        if (!::appContext.isInitialized) appContext = context.applicationContext
    }

    val repository: MockRepository by lazy { MockRepository(appContext) }
    val player: PlayerController by lazy { PlayerController(appContext, repository) }
    val settings: AppSettings by lazy { AppSettings(appContext) }
}
