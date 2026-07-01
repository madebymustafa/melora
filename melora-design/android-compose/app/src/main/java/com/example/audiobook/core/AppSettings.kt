package com.example.audiobook.core

import android.content.Context
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.setValue
import androidx.core.content.edit
import com.example.audiobook.designsystem.Appearance

/**
 * Small persisted app settings (onboarding progress and preferences),
 * exposed as Compose state. Clear the app's storage to see onboarding again.
 */
class AppSettings(context: Context) {
    private val prefs = context.getSharedPreferences("app-settings", Context.MODE_PRIVATE)

    var hasSeenWalkthrough by persisted("hasSeenWalkthrough", false)
    var isSignedIn by persisted("isSignedIn", false)
    var hasPersonalized by persisted("hasPersonalized", false)
    var isPremium by persisted("isPremium", false)

    var appearance by mutableStateOf(
        runCatching { Appearance.valueOf(prefs.getString("appearance", null) ?: "") }.getOrDefault(Appearance.System)
    )
        private set

    fun updateAppearance(value: Appearance) {
        appearance = value
        prefs.edit { putString("appearance", value.name) }
    }

    private fun persisted(key: String, default: Boolean) = object : kotlin.properties.ReadWriteProperty<Any?, Boolean> {
        private val state = mutableStateOf(prefs.getBoolean(key, default))
        override fun getValue(thisRef: Any?, property: kotlin.reflect.KProperty<*>) = state.value
        override fun setValue(thisRef: Any?, property: kotlin.reflect.KProperty<*>, value: Boolean) {
            state.value = value
            prefs.edit { putBoolean(key, value) }
        }
    }
}
