package com.example.audiobook.feature.aichat

import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableIntStateOf
import androidx.compose.runtime.mutableStateListOf
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.setValue
import androidx.compose.ui.graphics.ImageBitmap
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.Job
import kotlinx.coroutines.SupervisorJob
import kotlinx.coroutines.launch

/** Holds one conversation and drives streaming replies. */
class AIChatSession(
    val persona: AIPersona,
    private val responder: AIChatResponding = MockAIResponder(),
) {
    val messages = mutableStateListOf<AIChatMessage>().apply {
        if (persona.history.isEmpty()) {
            add(AIChatMessage(AIChatRole.Assistant, persona.greeting, dayLabel = "Today"))
        } else {
            addAll(persona.history.map { AIChatMessage(it.role, it.text, dayLabel = it.dayLabel) })
        }
    }

    var isReplying by mutableStateOf(false)
        private set

    /** Increments for every completed reply. */
    var completedReplies by mutableIntStateOf(0)
        private set

    private val scope = CoroutineScope(SupervisorJob() + Dispatchers.Main.immediate)
    private var job: Job? = null

    /** Sends a user message and streams the reply. */
    fun send(text: String) {
        val prompt = text.trim()
        if (prompt.isEmpty() || isReplying) return
        val history = messages.toList()
        messages.add(AIChatMessage(AIChatRole.User, prompt))
        reply(prompt, history)
    }

    /** Sends a photo (from the library or the camera) and streams a reply to it. */
    fun send(image: ImageBitmap) {
        if (isReplying) return
        messages.add(AIChatMessage(AIChatRole.User, "", image = image))
        reply(MockAIResponder.PHOTO_PROMPT, messages.toList())
    }

    private fun reply(prompt: String, history: List<AIChatMessage>) {
        messages.add(AIChatMessage(AIChatRole.Assistant, "", isStreaming = true))
        isReplying = true
        job = scope.launch {
            try {
                responder.reply(prompt, persona, history).collect { chunk ->
                    val last = messages.last()
                    messages[messages.lastIndex] = last.copy(text = last.text + chunk)
                }
            } finally {
                messages[messages.lastIndex] = messages.last().copy(isStreaming = false)
                isReplying = false
                completedReplies++
            }
        }
    }

    /** Stops any in-flight reply. */
    fun cancel() {
        job?.cancel()
    }
}

/**
 * Keeps one session per persona while the app runs, so the chat and the
 * voice screen share the same conversation.
 */
internal object AIChatSessions {
    private val sessions = mutableMapOf<String, AIChatSession>()

    fun session(persona: AIPersona): AIChatSession =
        sessions.getOrPut(persona.id) { AIChatSession(persona) }
}
