package com.example.audiobook.feature.messages

import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.runtime.Composable
import androidx.compose.runtime.Immutable
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.unit.Dp
import androidx.compose.ui.unit.dp
import com.example.audiobook.designsystem.AppTheme
import com.example.audiobook.designsystem.components.Avatar
import com.example.audiobook.designsystem.p3Hex
import kotlinx.serialization.Serializable
import java.util.UUID

/** A mock person you can chat with. */
@Immutable
@Serializable
data class DirectContact(
    val id: String,
    val name: String,
    val symbol: String,
    val image: String?,
    val isVerified: Boolean = false,
    val isOnline: Boolean = false,
    /** Canned replies used by the mock auto-responder. */
    val replies: List<String> = emptyList(),
)

@Immutable
@Serializable
sealed interface DirectMessageKind {
    @Serializable
    data class Text(val text: String) : DirectMessageKind

    @Serializable
    data class Book(val coverImage: String) : DirectMessageKind

    /** A photo from the device (content or file URI). */
    @Serializable
    data class Photo(val uri: String) : DirectMessageKind
}

@Immutable
@Serializable
data class DirectMessage(
    val kind: DirectMessageKind,
    val isMine: Boolean,
    /** Epoch milliseconds. */
    val date: Long,
    val id: String = UUID.randomUUID().toString(),
) {
    val preview: String
        get() = when (kind) {
            is DirectMessageKind.Text -> kind.text
            is DirectMessageKind.Book -> "Shared a book"
            is DirectMessageKind.Photo -> "Sent a photo"
        }
}

@Immutable
@Serializable
data class DirectConversation(
    val id: String,
    val contact: DirectContact,
    val messages: List<DirectMessage>,
    val isUnread: Boolean = false,
    val isMuted: Boolean = false,
) {
    val lastMessage: DirectMessage? get() = messages.lastOrNull()

    companion object {
        private const val MINUTE = 60_000L
        private const val DAY = 86_400_000L

        val emily = DirectContact(
            id = "emily", name = "Emily Carter", symbol = "person.crop.circle.fill", image = "avatar-person-10",
            isVerified = true, isOnline = true,
            replies = listOf("Ha, I knew you'd say that!", "Send me your next pick.", "Let's listen together tonight.", "That chapter was wild."),
        )
        val sophia = DirectContact(
            id = "sophia", name = "Sophia Bennett", symbol = "leaf.fill", image = "avatar-person-12",
            replies = listOf("Try a short story collection.", "I'll dig up a few titles."),
        )
        val olivia = DirectContact(
            id = "olivia", name = "Olivia Turner", symbol = "headphones", image = "avatar-olivia",
            replies = listOf("Chapter nine is the best so far.", "Join me, I'm halfway through."),
        )
        val hannah = DirectContact(
            id = "hannah", name = "Hannah Collins", symbol = "sun.max.fill", image = "avatar-person-11",
            isVerified = true, replies = listOf("Morning!", "Coffee and an audiobook, perfect."),
        )

        val contacts = listOf(emily, sophia, olivia, hannah)

        fun samples(): List<DirectConversation> {
            val now = System.currentTimeMillis()
            val yesterday = now - DAY
            fun text(value: String, mine: Boolean, date: Long) = DirectMessage(DirectMessageKind.Text(value), mine, date)
            return listOf(
                DirectConversation(
                    "emily", emily,
                    listOf(
                        text("Hey!", false, yesterday),
                        text("👋", false, yesterday),
                        text("What are you listening to these days?", false, yesterday),
                        text("Hey!", true, yesterday),
                        text("Sapiens right now, super intense.", true, yesterday),
                        DirectMessage(DirectMessageKind.Book("cover-sapiens"), true, yesterday),
                        text("Haha perfect match for your vibe 😄", false, now - 10 * MINUTE),
                        text("Finished Dune, world-building's insane!", false, now - 2 * MINUTE),
                    ),
                    isUnread = true,
                ),
                DirectConversation("sophia", sophia, listOf(text("Any recommendations for short audiobooks?", false, yesterday))),
                DirectConversation("olivia", olivia, listOf(text("Listening to Oblomov right now, and you?", false, now - 480 * MINUTE))),
                DirectConversation("hannah", hannah, listOf(text("Good morning 🥰", false, now - 3 * DAY))),
            )
        }
    }
}

/** Circular avatar with an optional online dot. */
@Composable
internal fun DirectAvatar(contact: DirectContact, size: Dp = 56.dp, modifier: Modifier = Modifier) {
    Box(modifier) {
        Avatar(image = contact.image, symbol = contact.symbol, size = size, seed = contact.id)
        if (contact.isOnline) {
            Box(
                Modifier
                    .align(Alignment.BottomEnd)
                    .size(size * 0.24f)
                    .background(p3Hex("#059669"), CircleShape)
                    .border(2.dp, AppTheme.colors.background, CircleShape),
            )
        }
    }
}

/** Compact relative time: "2m", "8h", "3d". */
internal fun directShortAgo(date: Long): String {
    val seconds = maxOf(0L, (System.currentTimeMillis() - date) / 1000)
    return when {
        seconds < 60 -> "now"
        seconds < 3600 -> "${seconds / 60}m"
        seconds < 86_400 -> "${seconds / 3600}h"
        else -> "${seconds / 86_400}d"
    }
}
