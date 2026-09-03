package com.example.audiobook.feature.feed

import androidx.compose.runtime.Immutable
import androidx.compose.runtime.saveable.Saver
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.text.AnnotatedString
import androidx.compose.ui.text.SpanStyle
import androidx.compose.ui.text.buildAnnotatedString
import kotlinx.serialization.KSerializer
import kotlinx.serialization.Serializable
import kotlinx.serialization.json.Json
import java.util.UUID

// Feed models
//
// Value types and in-file mock data for the social feed. Replace `FeedMock`
// with your own API client to connect a backend. Posts reference real book
// ids from `MockRepository`.

@Immutable
@Serializable
data class FeedUser(
    val id: String,
    val name: String,
    val handle: String,
    val bio: String,
    val avatarSymbol: String,
    /** Optional photo from the kit; falls back to [avatarSymbol]. */
    val avatarImage: String? = null,
    /** Larger portrait shown on the public profile; falls back to [avatarImage]. */
    val profileImage: String? = null,
    val isVerified: Boolean = false,
    /** Whether the verified badge is drawn next to the name in the timeline. */
    val showsBadgeOnPosts: Boolean = false,
    val location: String = "",
    val joined: String = "",
    val followers: Int = 0,
    val bookshelfCount: Int = 49,
    val following: Int = 0,
    /** Book id the user is currently listening to. */
    val nowListeningBookId: String? = null,
)

/** Media shown below the text of a post. */
@Immutable
@Serializable
sealed interface FeedAttachment {
    @Serializable
    data class Book(val bookId: String) : FeedAttachment

    /** Achievement badge artwork from the kit. */
    @Serializable
    data class Badge(val title: String, val image: String) : FeedAttachment

    /** Photo from the kit. */
    @Serializable
    data class Photo(val name: String) : FeedAttachment

    /** Photo picked from the device (content URI). */
    @Serializable
    data class Image(val uri: String) : FeedAttachment
}

@Immutable
@Serializable
data class FeedPost(
    val id: String = UUID.randomUUID().toString(),
    val author: FeedUser,
    val text: String,
    val dateText: String,
    val attachment: FeedAttachment? = null,
    val likes: Int = 0,
    val comments: Int = 0,
    val saves: Int = 0,
    val isLiked: Boolean = false,
    val isSaved: Boolean = false,
    /** Text formatting chosen in the composer. */
    val isBold: Boolean = false,
    val isItalic: Boolean = false,
    val isUnderlined: Boolean = false,
) {
    fun toggledLike() = copy(isLiked = !isLiked, likes = likes + if (isLiked) -1 else 1)
    fun toggledSave() = copy(isSaved = !isSaved, saves = saves + if (isSaved) -1 else 1)
}

@Immutable
@Serializable
data class FeedComment(
    val id: String = UUID.randomUUID().toString(),
    val author: FeedUser,
    val text: String,
    val likes: Int = 0,
    val saves: Int = 0,
    val commentCount: Int = 1,
    val isLiked: Boolean = false,
    val isSaved: Boolean = false,
    val replies: List<FeedComment> = emptyList(),
) {
    fun toggledLike() = copy(isLiked = !isLiked, likes = likes + if (isLiked) -1 else 1)
    fun toggledSave() = copy(isSaved = !isSaved, saves = saves + if (isSaved) -1 else 1)
}

// Mock data

object FeedMock {
    val me = FeedUser(
        id = "me", name = "Mia Carter", handle = "@miacarter", bio = "Night owl. Always one chapter more.",
        avatarSymbol = "person.fill", avatarImage = "avatar-person-06", location = "Canada", joined = "March 2025",
        followers = 86, following = 120, nowListeningBookId = "book-dune",
    )
    val enzo = FeedUser(
        id = "enzo", name = "Enzo Santi", handle = "@enzosanti", bio = "Dostoevsky for depth, Gogol for grin.",
        avatarSymbol = "figure.mind.and.body", avatarImage = "avatar-person-06", profileImage = "avatar-person-09",
        isVerified = true, showsBadgeOnPosts = true, location = "Italy", joined = "July 2025",
        followers = 149, following = 311, nowListeningBookId = "book-oblomov",
    )
    val daniel = FeedUser(
        id = "daniel", name = "Daniel Kim", handle = "@danielkim", bio = "Sci-fi, dystopias and strong coffee.",
        avatarSymbol = "headphones", avatarImage = "avatar-person-08", isVerified = true, location = "South Korea",
        joined = "January 2025", followers = 412, following = 98, nowListeningBookId = "book-1984",
    )
    val ethan = FeedUser(
        id = "ethan", name = "Ethan Brown", handle = "@ethanbrown", bio = "Listening on every commute.",
        avatarSymbol = "moon.stars.fill", avatarImage = "avatar-person-07", location = "United Kingdom",
        joined = "May 2025", followers = 57, following = 143, nowListeningBookId = "book-sapiens",
    )
    val mark = FeedUser(
        id = "mark", name = "Mark Davis", handle = "@markdavis", bio = "Slow reader, fast talker.",
        avatarSymbol = "bolt.fill", avatarImage = "avatar-person-01", isVerified = true, location = "United States",
        joined = "February 2025", followers = 230, following = 75, nowListeningBookId = "book-ikigai",
    )

    val users = listOf(enzo, daniel, ethan, mark)

    fun posts(): List<FeedPost> = listOf(
        FeedPost(
            author = enzo, text = "Finished reading **War and Peace** by **Leo Tolstoy.**", dateText = "15:24",
            likes = 18, comments = 3, saves = 2, isLiked = true,
        ),
        FeedPost(
            author = daniel, text = "Halfway through 1984 and I’m both hooked and uncomfortable… in a good way. 😅",
            dateText = "Yesterday", attachment = FeedAttachment.Photo("post-photo-barbed"), likes = 18, comments = 3, saves = 2,
        ),
        FeedPost(
            author = ethan, text = "", dateText = "Jul 27",
            attachment = FeedAttachment.Badge(title = "Night Owl", image = "badge-night-owl"),
            likes = 18, comments = 3, saves = 2, isLiked = true,
        ),
        FeedPost(
            author = mark, text = "Dune hits different at 1.2x speed. #NowListening", dateText = "Jul 25",
            attachment = FeedAttachment.Book("book-dune"), likes = 42, comments = 7, saves = 9,
        ),
    )

    fun comments(): List<FeedComment> = listOf(
        FeedComment(
            author = daniel, text = "Same here, I always end up listening way past midnight 😅", likes = 1, saves = 0,
            replies = listOf(
                FeedComment(author = enzo, text = "Exactly! Midnight sessions hit different ✨", likes = 1),
                FeedComment(author = daniel, text = "That's when stories sound the best, no distractions.", likes = 1),
            ),
        ),
        FeedComment(author = ethan, text = "Night owl gang ✌️ best time to keep listening.", likes = 1),
        FeedComment(author = mark, text = "Which book were you listening to when you got this badge?", likes = 1),
    )
}

// Text styling

private val highlightPattern = Regex("""\*\*(.+?)\*\*""")
private val hashtagPattern = Regex("""#\w+""")

/** Text without the `**highlight**` markers. */
val String.feedPlain: String get() = replace(highlightPattern) { it.groupValues[1] }

/** Text with `**highlights**` in [highlight] and `#hashtags` in [hashtag]. */
fun String.feedStyled(highlight: Color, hashtag: Color): AnnotatedString {
    val words = highlightPattern.findAll(this).map { it.groupValues[1] }.toList()
    val source = feedPlain
    return buildAnnotatedString {
        append(source)
        for (word in words) {
            val start = source.indexOf(word)
            if (start >= 0) addStyle(SpanStyle(color = highlight), start, start + word.length)
        }
        for (match in hashtagPattern.findAll(source)) {
            addStyle(SpanStyle(color = hashtag), match.range.first, match.range.last + 1)
        }
    }
}

// State saving

private val stateJson = Json { ignoreUnknownKeys = true }

/** Saves serializable feed state across navigation and configuration changes. */
internal fun <T> jsonSaver(serializer: KSerializer<T>): Saver<T, String> = Saver(
    save = { stateJson.encodeToString(serializer, it) },
    restore = { stateJson.decodeFromString(serializer, it) },
)
