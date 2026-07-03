package com.example.audiobook.designsystem

import androidx.compose.foundation.layout.size
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.automirrored.rounded.ArrowBack
import androidx.compose.material.icons.automirrored.rounded.Chat
import androidx.compose.material.icons.automirrored.rounded.ExitToApp
import androidx.compose.material.icons.automirrored.rounded.List
import androidx.compose.material.icons.automirrored.rounded.Note
import androidx.compose.material.icons.automirrored.rounded.Undo
import androidx.compose.material.icons.automirrored.rounded.VolumeOff
import androidx.compose.material.icons.automirrored.rounded.VolumeUp
import androidx.compose.material.icons.rounded.AccountCircle
import androidx.compose.material.icons.rounded.Add
import androidx.compose.material.icons.rounded.AutoAwesome
import androidx.compose.material.icons.rounded.AutoFixHigh
import androidx.compose.material.icons.rounded.Bedtime
import androidx.compose.material.icons.rounded.Bolt
import androidx.compose.material.icons.rounded.Bookmark
import androidx.compose.material.icons.rounded.BookmarkBorder
import androidx.compose.material.icons.rounded.Cast
import androidx.compose.material.icons.rounded.Check
import androidx.compose.material.icons.rounded.CheckCircle
import androidx.compose.material.icons.rounded.CheckCircleOutline
import androidx.compose.material.icons.rounded.ChevronLeft
import androidx.compose.material.icons.rounded.ChevronRight
import androidx.compose.material.icons.rounded.Close
import androidx.compose.material.icons.rounded.ContentCopy
import androidx.compose.material.icons.rounded.DarkMode
import androidx.compose.material.icons.rounded.Delete
import androidx.compose.material.icons.rounded.DirectionsWalk
import androidx.compose.material.icons.rounded.Download
import androidx.compose.material.icons.rounded.Drafts
import androidx.compose.material.icons.rounded.Email
import androidx.compose.material.icons.rounded.EmojiNature
import androidx.compose.material.icons.rounded.Explore
import androidx.compose.material.icons.rounded.Favorite
import androidx.compose.material.icons.rounded.FavoriteBorder
import androidx.compose.material.icons.rounded.Flag
import androidx.compose.material.icons.rounded.Forum
import androidx.compose.material.icons.rounded.GraphicEq
import androidx.compose.material.icons.rounded.GridView
import androidx.compose.material.icons.rounded.Headphones
import androidx.compose.material.icons.rounded.Home
import androidx.compose.material.icons.rounded.KeyboardArrowDown
import androidx.compose.material.icons.rounded.KeyboardArrowUp
import androidx.compose.material.icons.rounded.Language
import androidx.compose.material.icons.rounded.Link
import androidx.compose.material.icons.rounded.LocalFireDepartment
import androidx.compose.material.icons.rounded.MarkEmailUnread
import androidx.compose.material.icons.rounded.Mic
import androidx.compose.material.icons.rounded.MoreHoriz
import androidx.compose.material.icons.rounded.MusicNote
import androidx.compose.material.icons.rounded.NotificationsOff
import androidx.compose.material.icons.rounded.Park
import androidx.compose.material.icons.rounded.Pause
import androidx.compose.material.icons.rounded.Person
import androidx.compose.material.icons.rounded.PersonRemove
import androidx.compose.material.icons.rounded.PlayArrow
import androidx.compose.material.icons.rounded.Psychology
import androidx.compose.material.icons.rounded.RecordVoiceOver
import androidx.compose.material.icons.rounded.Replay
import androidx.compose.material.icons.rounded.Rocket
import androidx.compose.material.icons.rounded.Sailing
import androidx.compose.material.icons.rounded.School
import androidx.compose.material.icons.rounded.Search
import androidx.compose.material.icons.rounded.SelfImprovement
import androidx.compose.material.icons.rounded.Share
import androidx.compose.material.icons.rounded.Shield
import androidx.compose.material.icons.rounded.Star
import androidx.compose.material.icons.rounded.StarBorder
import androidx.compose.material.icons.rounded.Theaters
import androidx.compose.material.icons.rounded.Tune
import androidx.compose.material.icons.rounded.Verified
import androidx.compose.material.icons.rounded.Visibility
import androidx.compose.material.icons.rounded.WbSunny
import androidx.compose.material.icons.rounded.WbTwilight
import androidx.compose.material.icons.rounded.Waves
import androidx.compose.material3.Icon
import androidx.compose.material3.LocalContentColor
import androidx.compose.runtime.Composable
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.vector.ImageVector
import androidx.compose.ui.res.painterResource
import androidx.compose.ui.unit.Dp
import androidx.compose.ui.unit.dp
import com.example.audiobook.SharedDrawables

/**
 * Draws the kit's own icon (from the Figma icon set, synced from
 * `shared/icons`) for a given symbol name, falling back to a Material icon
 * when the kit has no matching glyph (filled variants, category symbols).
 *
 * Symbol names follow the SF Symbols naming used by the mock data and the
 * iOS version (`"square.and.arrow.up"`), so all platforms share one vocabulary.
 * Kit icon names (`"icon-share"`, `"lucide-bell-ring"`) work too.
 *
 * ```kotlin
 * KitIcon("square.and.arrow.up", size = 20.dp)
 * ```
 */
@Composable
fun KitIcon(
    symbol: String,
    modifier: Modifier = Modifier,
    size: Dp = 20.dp,
    tint: Color = LocalContentColor.current,
) {
    val res = KitIcons.drawable(symbol)
    if (res != null) {
        Icon(painterResource(res), contentDescription = null, modifier = modifier.size(size), tint = tint)
    } else {
        Icon(KitIcons.vector(symbol), contentDescription = null, modifier = modifier.size(size), tint = tint)
    }
}

object KitIcons {
    /** Drawable of the kit icon for a symbol or kit icon name, if any. */
    fun drawable(symbol: String): Int? =
        SharedDrawables.byName[kitMap[symbol] ?: symbol]

    /** Kit icon names for SF Symbol names (see `shared/icons.json`). */
    private val kitMap = mapOf(
        "house" to "icon-home",
        "house.fill" to "icon-home-fill",
        "square.stack" to "icon-feed",
        "books.vertical" to "icon-bookshelf",
        "person.crop.circle" to "icon-account",
        "magnifyingglass" to "icon-search",
        "clock" to "icon-clock",
        "globe" to "icon-globe",
        "calendar" to "icon-calendar",
        "mic" to "icon-microphone",
        "chevron.left" to "icon-back",
        "chevron.right" to "icon-chevron-right",
        "chevron.down" to "icon-chevron-down",
        "square.and.arrow.up" to "icon-share",
        "ellipsis" to "icon-more",
        "ellipsis.vertical" to "icon-ellipsis-vertical",
        "play.fill" to "icon-play-solid",
        "pause.fill" to "icon-pause-solid",
        "play" to "icon-play",
        "pause" to "icon-pause",
        "gobackward.15" to "icon-skip-back-15",
        "goforward.15" to "icon-skip-forward-15",
        "arrow.down.circle" to "icon-download",
        "bookmark" to "icon-bookmark",
        "bookmark.fill" to "icon-bookmark-filled",
        "list.bullet" to "icon-list",
        "moon" to "icon-moon",
        "gift" to "icon-gift",
        "heart" to "icon-heart",
        "heart.fill" to "icon-heart-filled",
        "star" to "icon-star",
        "star.fill" to "icon-star-filled",
        "bell" to "icon-bell",
        "envelope" to "icon-mail",
        "gearshape" to "icon-settings",
        "xmark" to "icon-close",
        "plus" to "icon-plus",
        "slider.horizontal.3" to "icon-filter",
        "arrow.up.arrow.down" to "icon-sort",
        "headphones" to "icon-headphones",
        "book" to "icon-book",
        "book.open" to "icon-book-open",
        "bubble.left" to "icon-chat",
        "sparkles" to "icon-sparkles",
        "checkmark" to "icon-check",
        "camera" to "icon-camera",
        "photo" to "icon-image",
        "airplayaudio" to "icon-cast",
        "person.2" to "icon-users",
        "hand.thumbsup" to "icon-thumbs-up",
        "square.and.pencil" to "icon-square-pen",
        "mappin" to "icon-map-pin",
        "rotate.left" to "icon-rotate-ccw",
        "rotate.right" to "icon-rotate-cw",
        "message" to "icon-message-circle",
        "bubble.left.and.bubble.right" to "icon-messages-square",
        "waveform" to "icon-audio-lines",
    )

    /** Material fallbacks for symbols the kit's icon set does not contain. */
    fun vector(symbol: String): ImageVector = when (symbol) {
        "apple.logo" -> Icons.Rounded.AccountCircle
        "arrow.uturn.backward.circle" -> Icons.AutoMirrored.Rounded.Undo
        "bed.double.fill" -> Icons.Rounded.Bedtime
        "bell.slash", "notifications.disabled" -> Icons.Rounded.NotificationsOff
        "bird.fill" -> Icons.Rounded.EmojiNature
        "bolt.fill" -> Icons.Rounded.Bolt
        "bubble.left.and.bubble.right.fill" -> Icons.Rounded.Forum
        "bubble.left.fill" -> Icons.AutoMirrored.Rounded.Chat
        "checkmark.circle" -> Icons.Rounded.CheckCircleOutline
        "checkmark.circle.fill" -> Icons.Rounded.CheckCircle
        "checkmark.seal.fill" -> Icons.Rounded.Verified
        "chevron.up" -> Icons.Rounded.KeyboardArrowUp
        "chevron.down" -> Icons.Rounded.KeyboardArrowDown
        "chevron.left" -> Icons.Rounded.ChevronLeft
        "chevron.right" -> Icons.Rounded.ChevronRight
        "cloud.sun.fill", "sun.max.fill", "preferences.brightness" -> Icons.Rounded.WbSunny
        "doc.on.doc" -> Icons.Rounded.ContentCopy
        "envelope.badge" -> Icons.Rounded.MarkEmailUnread
        "envelope.open" -> Icons.Rounded.Drafts
        "envelope" -> Icons.Rounded.Email
        "figure.mind.and.body" -> Icons.Rounded.SelfImprovement
        "figure.walk" -> Icons.Rounded.DirectionsWalk
        "figure.wave" -> Icons.Rounded.Person
        "flame.fill" -> Icons.Rounded.LocalFireDepartment
        "flag", "flag.fill" -> Icons.Rounded.Flag
        "graduationcap.fill" -> Icons.Rounded.School
        "heart.fill" -> Icons.Rounded.Favorite
        "heart" -> Icons.Rounded.FavoriteBorder
        "house.fill" -> Icons.Rounded.Home
        "leaf.fill" -> Icons.Rounded.Park
        "link" -> Icons.Rounded.Link
        "list.bullet" -> Icons.AutoMirrored.Rounded.List
        "moon.stars.fill", "moon" -> Icons.Rounded.DarkMode
        "music.note" -> Icons.Rounded.MusicNote
        "note.text", "scroll.fill" -> Icons.AutoMirrored.Rounded.Note
        "pause.fill" -> Icons.Rounded.Pause
        "play.fill" -> Icons.Rounded.PlayArrow
        "person.badge.minus" -> Icons.Rounded.PersonRemove
        "person.crop.circle", "person.crop.circle.fill" -> Icons.Rounded.AccountCircle
        "person.fill" -> Icons.Rounded.Person
        "person.wave.2.fill" -> Icons.Rounded.RecordVoiceOver
        "preferences.language", "globe.europe.africa.fill" -> Icons.Rounded.Language
        "rectangle.portrait.and.arrow.right" -> Icons.AutoMirrored.Rounded.ExitToApp
        "sailboat.fill" -> Icons.Rounded.Sailing
        "shield.fill" -> Icons.Rounded.Shield
        "speaker.slash" -> Icons.AutoMirrored.Rounded.VolumeOff
        "speaker.wave.2" -> Icons.AutoMirrored.Rounded.VolumeUp
        "square.grid.2x2.fill" -> Icons.Rounded.GridView
        "star.fill" -> Icons.Rounded.Star
        "star", "star.slash", "star.bubble" -> Icons.Rounded.StarBorder
        "theatermasks.fill" -> Icons.Rounded.Theaters
        "waveform.circle.fill", "waveform" -> Icons.Rounded.GraphicEq
        "wand.and.stars" -> Icons.Rounded.AutoFixHigh
        "sparkles" -> Icons.Rounded.AutoAwesome
        "binoculars.fill" -> Icons.Rounded.Explore
        "building.columns.fill" -> Icons.Rounded.Theaters
        "book.fill", "book.closed", "book.closed.fill", "books.vertical.fill" -> Icons.Rounded.Bookmark
        "bookmark.fill" -> Icons.Rounded.Bookmark
        "bookmark" -> Icons.Rounded.BookmarkBorder
        "headphones" -> Icons.Rounded.Headphones
        "mic.fill", "mic" -> Icons.Rounded.Mic
        "trash" -> Icons.Rounded.Delete
        "eye", "eye.fill" -> Icons.Rounded.Visibility
        "checkmark" -> Icons.Rounded.Check
        "xmark" -> Icons.Rounded.Close
        "plus" -> Icons.Rounded.Add
        "ellipsis" -> Icons.Rounded.MoreHoriz
        "square.and.arrow.up" -> Icons.Rounded.Share
        "arrow.down.circle" -> Icons.Rounded.Download
        "magnifyingglass" -> Icons.Rounded.Search
        "slider.horizontal.3" -> Icons.Rounded.Tune
        "gobackward.15" -> Icons.Rounded.Replay
        "airplayaudio" -> Icons.Rounded.Cast
        "rocket.fill" -> Icons.Rounded.Rocket
        "brain.head.profile" -> Icons.Rounded.Psychology
        "water.waves" -> Icons.Rounded.Waves
        "sunset.fill" -> Icons.Rounded.WbTwilight
        "arrow.left" -> Icons.AutoMirrored.Rounded.ArrowBack
        else -> Icons.Rounded.AutoAwesome
    }
}
