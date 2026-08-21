package com.example.audiobook.app

import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.setValue

/** Links opened from the widget or the media notification. */
enum class DeepLink { Player, Play, Goals }

/** The link waiting to be handled by the main tabs. */
object DeepLinks {
    var pending by mutableStateOf<DeepLink?>(null)
}
