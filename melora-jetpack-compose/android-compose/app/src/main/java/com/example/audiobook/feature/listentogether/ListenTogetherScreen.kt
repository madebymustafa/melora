package com.example.audiobook.feature.listentogether

import android.content.Context
import android.content.Intent
import android.media.MediaRouter2
import android.os.Build
import android.provider.Settings
import androidx.activity.compose.BackHandler
import androidx.compose.animation.Crossfade
import androidx.compose.animation.core.tween
import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.itemsIndexed
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.material3.DropdownMenu
import androidx.compose.material3.ExperimentalMaterial3Api
import androidx.compose.material3.LinearProgressIndicator
import androidx.compose.material3.ModalBottomSheet
import androidx.compose.material3.Text
import androidx.compose.material3.rememberModalBottomSheetState
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.rememberCoroutineScope
import androidx.compose.runtime.saveable.rememberSaveable
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import com.example.audiobook.app.GiftRoute
import com.example.audiobook.app.LocalNavigator
import com.example.audiobook.app.Screen
import com.example.audiobook.core.AppServices
import com.example.audiobook.core.Book
import com.example.audiobook.designsystem.AppTheme
import com.example.audiobook.designsystem.KitIcon
import com.example.audiobook.designsystem.Radius
import com.example.audiobook.designsystem.Spacing
import com.example.audiobook.designsystem.appear
import com.example.audiobook.designsystem.components.AppScreen
import com.example.audiobook.designsystem.components.BookCover
import com.example.audiobook.designsystem.components.Format
import com.example.audiobook.designsystem.components.TitleStyle
import com.example.audiobook.designsystem.components.ToolbarIcon
import com.example.audiobook.designsystem.pressable
import com.example.audiobook.feature.feed.FeedMock
import com.example.audiobook.feature.feed.MenuItem
import com.example.audiobook.feature.feed.PublicProfileScreen
import com.example.audiobook.feature.feed.shareText
import com.example.audiobook.feature.feed.toast
import kotlinx.coroutines.launch

/**
 * A listening session presented full screen. Closing the book picker
 * without a choice (or leaving the session) closes the whole presentation.
 */
data class ListenTogetherRoute(val friendName: String = "Anna") : Screen {
    @Composable override fun Content() = ListenTogetherContent(friendName, closesWhenCancelled = true)
}

/**
 * Entry screen for shared listening: an intro state and a live session state.
 * The session drives the app's real player, so play/pause here controls the
 * same audio as the full player.
 */
@Composable
fun ListenTogetherScreen() = ListenTogetherContent(friendName = "Anna", closesWhenCancelled = false)

private enum class SessionSheet { Choose, Listeners, Chapters }

@Composable
internal fun ListenTogetherContent(friendName: String, closesWhenCancelled: Boolean) {
    val nav = LocalNavigator.current
    val player = AppServices.player
    val repo = AppServices.repository
    var bookId by rememberSaveable { mutableStateOf<String?>(null) }
    var listenerIds by rememberSaveable { mutableStateOf(listOf<String>()) }
    var allowReactions by rememberSaveable { mutableStateOf(true) }
    var allowMessages by rememberSaveable { mutableStateOf(true) }
    var sheet by rememberSaveable { mutableStateOf<SessionSheet?>(null) }

    LaunchedEffect(Unit) { if (bookId == null && sheet == null) sheet = SessionSheet.Choose }

    fun leave() {
        player.pause()
        bookId = null
        listenerIds = emptyList()
        sheet = null
        if (closesWhenCancelled) nav.dismiss() else sheet = SessionSheet.Choose
    }

    fun start(book: Book, friends: List<ListenFriend>) {
        bookId = book.id
        listenerIds = friends.map { it.id }
        sheet = null
        if (player.book?.id != book.id) player.play(book)
    }

    val book = bookId?.let(repo::book)
    BackHandler(enabled = book != null) { leave() }

    Crossfade(book, animationSpec = tween(250), label = "session") { current ->
        if (current != null) {
            SessionView(
                book = current,
                listeners = ListenFriend.byIds(listenerIds),
                onLeave = ::leave,
                onShowListeners = { sheet = SessionSheet.Listeners },
                onShowChapters = { sheet = SessionSheet.Chapters },
            )
        } else {
            PublicProfileScreen(FeedMock.enzo, onListenTogether = { sheet = SessionSheet.Choose })
        }
    }

    when (sheet) {
        SessionSheet.Choose -> ChooseBookSheet(
            friendName = friendName,
            onDismiss = {
                sheet = null
                if (bookId == null && closesWhenCancelled) nav.dismiss()
            },
            onStart = ::start,
        )
        SessionSheet.Listeners -> ListenersOptionsSheet(
            listeners = ListenFriend.byIds(listenerIds),
            allowReactions = allowReactions,
            onAllowReactions = { allowReactions = it },
            allowMessages = allowMessages,
            onAllowMessages = { allowMessages = it },
            onRemove = { friend -> listenerIds = listenerIds - friend.id },
            onLeave = ::leave,
            onDismiss = { sheet = null },
        )
        SessionSheet.Chapters -> book?.let { ChaptersSheet(it) { sheet = null } }
        null -> Unit
    }
}

// region Session

@Composable
private fun SessionView(
    book: Book,
    listeners: List<ListenFriend>,
    onLeave: () -> Unit,
    onShowListeners: () -> Unit,
    onShowChapters: () -> Unit,
) {
    val nav = LocalNavigator.current
    val context = LocalContext.current
    val player = AppServices.player
    val repo = AppServices.repository
    val colors = AppTheme.colors
    val isCurrent = player.book?.id == book.id
    val playing = isCurrent && player.isPlaying
    val author = repo.author(book.authorId)?.name.orEmpty()

    AppScreen(
        title = book.title,
        titleStyle = TitleStyle.Inline,
        showBack = true,
        backIcon = "chevron.down",
        onBack = onLeave,
        actions = {
            ToolbarIcon("gift", "Gift") { nav.push(GiftRoute(book.id)) }
            ToolbarIcon("square.and.arrow.up", "Share") {
                shareText(context, "Listen to “${book.title}” by $author with me.")
            }
        },
    ) { padding ->
        Column(
            Modifier
                .fillMaxSize()
                .padding(padding)
                .padding(start = Spacing.md, end = Spacing.md, bottom = Spacing.md),
            horizontalAlignment = Alignment.CenterHorizontally,
            verticalArrangement = Arrangement.spacedBy(Spacing.md),
        ) {
            Spacer(Modifier.weight(1f))
            Column(horizontalAlignment = Alignment.CenterHorizontally, verticalArrangement = Arrangement.spacedBy(Spacing.md)) {
                BookCover(book, Modifier.appear(50, offset = 16.dp), width = 256.dp, cornerRadius = Radius.sm)
                Column(horizontalAlignment = Alignment.CenterHorizontally, verticalArrangement = Arrangement.spacedBy(Spacing.xs)) {
                    Text(book.title, style = AppTheme.type.smMedium, color = colors.foreground)
                    Text(author, style = AppTheme.type.sm, color = colors.foreground(0.7f))
                }
                ListenersButton(listeners, onShowListeners)
            }
            Spacer(Modifier.weight(1f))
            Column(Modifier.appear(150), verticalArrangement = Arrangement.spacedBy(Spacing.md)) {
                Row(verticalAlignment = Alignment.CenterVertically) {
                    Text(
                        "Chapter ${if (isCurrent) player.chapterIndex + 1 else 4}",
                        style = AppTheme.type.lgMedium, color = colors.foreground,
                        modifier = Modifier.weight(1f),
                    )
                    Box(Modifier.size(32.dp).pressable(onClick = onShowChapters), contentAlignment = Alignment.Center) {
                        KitIcon("list.bullet", size = 20.dp, tint = colors.foreground)
                    }
                }
                Progress(book, isCurrent)
                Controls(book, isCurrent, playing)
            }
            Row(Modifier.fillMaxWidth().padding(top = Spacing.xs), verticalAlignment = Alignment.CenterVertically) {
                Box(Modifier.size(32.dp).pressable { openOutputSwitcher(context) }, contentAlignment = Alignment.CenterStart) {
                    KitIcon("airplayaudio", size = 18.dp, tint = colors.foreground(0.6f))
                }
                Spacer(Modifier.weight(1f))
                SleepTimerButton()
            }
        }
    }
}

@Composable
private fun ListenersButton(listeners: List<ListenFriend>, onClick: () -> Unit) {
    val colors = AppTheme.colors
    Column(
        Modifier.pressable(onClick = onClick),
        horizontalAlignment = Alignment.CenterHorizontally,
        verticalArrangement = Arrangement.spacedBy(Spacing.xs),
    ) {
        Row(horizontalArrangement = Arrangement.spacedBy((-8).dp)) {
            listeners.take(4).forEach { ListenerAvatar(it, size = 32.dp) }
            Box(
                Modifier
                    .size(32.dp)
                    .background(colors.background, CircleShape)
                    .background(colors.card, CircleShape)
                    .border(2.dp, colors.background, CircleShape),
                contentAlignment = Alignment.Center,
            ) {
                Text("+99", fontSize = 11.sp, color = colors.foreground, style = AppTheme.type.xsMedium)
            }
        }
        Text("124 people are listening now", style = AppTheme.type.xs, color = colors.foreground(0.7f))
    }
}

@Composable
private fun Progress(book: Book, isCurrent: Boolean) {
    val player = AppServices.player
    val colors = AppTheme.colors
    val fraction = if (isCurrent) player.progress else 0.4f
    Column(verticalArrangement = Arrangement.spacedBy(Spacing.xs)) {
        LinearProgressIndicator(
            progress = { fraction.coerceIn(0f, 1f) },
            modifier = Modifier.fillMaxWidth(),
            color = colors.foreground,
            trackColor = colors.foreground(0.2f),
            gapSize = 0.dp,
            drawStopIndicator = {},
        )
        Row {
            Text(
                Format.clock(if (isCurrent) player.currentTime else 0.0),
                style = AppTheme.type.xs, color = colors.foreground(0.7f),
            )
            Spacer(Modifier.weight(1f))
            Text(
                Format.clock(if (isCurrent) player.duration else book.durationSeconds.toDouble()),
                style = AppTheme.type.xs, color = colors.foreground(0.7f),
            )
        }
    }
}

@Composable
private fun Controls(book: Book, isCurrent: Boolean, playing: Boolean) {
    val player = AppServices.player
    val context = LocalContext.current
    val colors = AppTheme.colors
    var downloaded by rememberSaveable(book.id) { mutableStateOf(false) }
    var bookmarked by rememberSaveable(book.id) { mutableStateOf(false) }
    Row(Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.SpaceBetween, verticalAlignment = Alignment.CenterVertically) {
        ControlIcon(if (downloaded) "checkmark.circle.fill" else "arrow.down.circle", 24) {
            downloaded = !downloaded
            if (downloaded) toast(context, "Downloaded for offline listening")
        }
        ControlIcon("gobackward.15", 28) { player.skip(-15.0) }
        Box(
            Modifier
                .size(56.dp)
                .pressable { if (isCurrent) player.togglePlayPause() else player.play(book) }
                .background(colors.primary, CircleShape),
            contentAlignment = Alignment.Center,
        ) {
            KitIcon(if (playing) "pause.fill" else "play.fill", size = 24.dp, tint = colors.primaryForeground)
        }
        ControlIcon("goforward.15", 28) { player.skip(15.0) }
        ControlIcon(if (bookmarked) "bookmark.fill" else "bookmark", 24) {
            bookmarked = !bookmarked
            if (bookmarked) toast(context, "Bookmark added")
        }
    }
}

@Composable
private fun ControlIcon(icon: String, size: Int, onClick: () -> Unit) {
    Box(Modifier.size(44.dp).pressable(onClick = onClick), contentAlignment = Alignment.Center) {
        KitIcon(icon, size = size.dp, tint = AppTheme.colors.foreground)
    }
}

@Composable
private fun SleepTimerButton() {
    val player = AppServices.player
    val colors = AppTheme.colors
    var open by remember { mutableStateOf(false) }
    val active = player.sleepDeadline != null
    Box {
        Box(Modifier.size(32.dp).pressable { open = true }, contentAlignment = Alignment.CenterEnd) {
            KitIcon("moon", size = 18.dp, tint = if (active) colors.foreground else colors.foreground(0.6f))
        }
        DropdownMenu(expanded = open, onDismissRequest = { open = false }) {
            listOf(15 to "15 minutes", 30 to "30 minutes", 45 to "45 minutes", 60 to "1 hour").forEach { (minutes, title) ->
                MenuItem(title, "moon") { open = false; player.setSleepTimer(minutes) }
            }
            if (active) MenuItem("Turn off timer", "xmark") { open = false; player.setSleepTimer(null) }
        }
    }
}

/** Opens the system audio output picker (or Bluetooth settings on older versions). */
private fun openOutputSwitcher(context: Context) {
    if (Build.VERSION.SDK_INT >= 34 && MediaRouter2.getInstance(context).showSystemOutputSwitcher()) return
    runCatching {
        context.startActivity(Intent(Settings.ACTION_BLUETOOTH_SETTINGS).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK))
    }
}

// endregion

// region Chapters

@OptIn(ExperimentalMaterial3Api::class)
@Composable
private fun ChaptersSheet(book: Book, onDismiss: () -> Unit) {
    val player = AppServices.player
    val colors = AppTheme.colors
    val sheetState = rememberModalBottomSheetState()
    val scope = rememberCoroutineScope()
    val isCurrent = player.book?.id == book.id
    ModalBottomSheet(onDismissRequest = onDismiss, sheetState = sheetState, containerColor = colors.elevated) {
        Text(
            "Chapters", style = AppTheme.type.lgMedium, color = colors.foreground,
            modifier = Modifier.padding(horizontal = Spacing.md, vertical = Spacing.xs),
        )
        LazyColumn(Modifier.fillMaxWidth()) {
            itemsIndexed(book.chapters) { index, chapter ->
                val selected = isCurrent && player.chapterIndex == index
                Row(
                    Modifier
                        .fillMaxWidth()
                        .pressable {
                            if (isCurrent) player.selectChapter(index) else player.play(book, index)
                            scope.launch { sheetState.hide() }.invokeOnCompletion { onDismiss() }
                        }
                        .padding(horizontal = Spacing.md, vertical = Spacing.sm),
                    horizontalArrangement = Arrangement.spacedBy(Spacing.sm),
                    verticalAlignment = Alignment.CenterVertically,
                ) {
                    Text(
                        chapter.title,
                        style = if (selected) AppTheme.type.baseMedium else AppTheme.type.base,
                        color = if (selected) colors.foreground else colors.foreground(0.8f),
                        maxLines = 1, overflow = TextOverflow.Ellipsis,
                        modifier = Modifier.weight(1f),
                    )
                    Text(Format.duration(chapter.durationSeconds), style = AppTheme.type.xs, color = colors.foregroundMuted)
                }
            }
        }
    }
}

// endregion
