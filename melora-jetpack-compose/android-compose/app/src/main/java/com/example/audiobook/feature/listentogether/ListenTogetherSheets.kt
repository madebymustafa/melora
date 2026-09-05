package com.example.audiobook.feature.listentogether

import androidx.activity.compose.BackHandler
import androidx.compose.animation.AnimatedContent
import androidx.compose.animation.AnimatedVisibility
import androidx.compose.animation.core.animateDpAsState
import androidx.compose.animation.core.tween
import androidx.compose.animation.fadeIn
import androidx.compose.animation.fadeOut
import androidx.compose.animation.slideInHorizontally
import androidx.compose.animation.slideOutHorizontally
import androidx.compose.animation.togetherWith
import androidx.compose.foundation.background
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.BoxWithConstraints
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.PaddingValues
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.imePadding
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.itemsIndexed
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.automirrored.rounded.Send
import androidx.compose.material3.DropdownMenu
import androidx.compose.material3.ExperimentalMaterial3Api
import androidx.compose.material3.HorizontalDivider
import androidx.compose.material3.Icon
import androidx.compose.material3.ModalBottomSheet
import androidx.compose.material3.Switch
import androidx.compose.material3.SwitchDefaults
import androidx.compose.material3.Text
import androidx.compose.material3.rememberModalBottomSheetState
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.rememberCoroutineScope
import androidx.compose.runtime.saveable.rememberSaveable
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.focus.FocusRequester
import androidx.compose.ui.platform.LocalFocusManager
import androidx.compose.ui.unit.Dp
import androidx.compose.ui.unit.dp
import com.example.audiobook.core.AppServices
import com.example.audiobook.core.Book
import com.example.audiobook.designsystem.AppTheme
import com.example.audiobook.designsystem.KitIcon
import com.example.audiobook.designsystem.Radius
import com.example.audiobook.designsystem.Spacing
import com.example.audiobook.designsystem.appear
import com.example.audiobook.designsystem.components.Avatar
import com.example.audiobook.designsystem.components.BookCover
import com.example.audiobook.designsystem.pressable
import com.example.audiobook.feature.feed.FeedSearchEmpty
import com.example.audiobook.feature.feed.FeedSearchField
import com.example.audiobook.feature.feed.InsetDivider
import com.example.audiobook.feature.feed.MenuItem
import com.example.audiobook.feature.feed.SelectableBookRow
import kotlinx.coroutines.launch

// region Choose book + invite

/**
 * Book picker sheet for a session. Starts compact and grows to full height
 * while searching; "Next" continues to the invite step.
 */
@OptIn(ExperimentalMaterial3Api::class)
@Composable
internal fun ChooseBookSheet(
    friendName: String,
    onDismiss: () -> Unit,
    onStart: (Book, List<ListenFriend>) -> Unit,
) {
    val sheetState = rememberModalBottomSheetState(skipPartiallyExpanded = true)
    val scope = rememberCoroutineScope()
    val close: () -> Unit = {
        scope.launch { sheetState.hide() }.invokeOnCompletion { onDismiss() }
    }
    var isLarge by rememberSaveable { mutableStateOf(false) }
    var showInvite by rememberSaveable { mutableStateOf(false) }
    var selectedId by rememberSaveable { mutableStateOf<String?>(null) }
    val selected = selectedId?.let(AppServices.repository::book)

    ModalBottomSheet(
        onDismissRequest = onDismiss,
        sheetState = sheetState,
        containerColor = AppTheme.colors.elevated,
    ) {
        BackHandler(enabled = showInvite) { showInvite = false }
        BoxWithConstraints(Modifier.fillMaxWidth()) {
            val full = if (maxHeight == Dp.Infinity) 720.dp else maxHeight
            val height by animateDpAsState(if (isLarge) full else minOf(340.dp, full), tween(300), label = "detent")
            Box(Modifier.fillMaxWidth().height(height).imePadding()) {
                AnimatedContent(
                    targetState = showInvite && selected != null,
                    transitionSpec = {
                        val forward = targetState
                        (slideInHorizontally(tween(280)) { if (forward) it / 5 else -it / 5 } + fadeIn(tween(280))) togetherWith
                            (slideOutHorizontally(tween(280)) { if (forward) -it / 10 else it / 10 } + fadeOut(tween(160)))
                    },
                    label = "step",
                ) { invite ->
                    if (invite && selected != null) {
                        InviteListeners(selected, friendName, onClose = { showInvite = false }, onStart = onStart)
                    } else {
                        ChooseBook(
                            friendName = friendName,
                            selectedId = selectedId,
                            onSelect = { selectedId = it },
                            onSearchFocus = { if (it) isLarge = true },
                            onClose = close,
                            onNext = {
                                isLarge = true
                                showInvite = true
                            },
                        )
                    }
                }
            }
        }
    }
}

@Composable
private fun ChooseBook(
    friendName: String,
    selectedId: String?,
    onSelect: (String?) -> Unit,
    onSearchFocus: (Boolean) -> Unit,
    onClose: () -> Unit,
    onNext: () -> Unit,
) {
    val repo = AppServices.repository
    val colors = AppTheme.colors
    val focusManager = LocalFocusManager.current
    val focus = remember { FocusRequester() }
    var query by rememberSaveable { mutableStateOf("") }
    var searching by remember { mutableStateOf(false) }
    val results = if (query.isEmpty()) repo.books else repo.books.filter {
        it.title.contains(query, ignoreCase = true) ||
            (repo.author(it.authorId)?.name?.contains(query, ignoreCase = true) ?: false)
    }
    val showsList = searching || selectedId != null || query.isNotEmpty()

    Column(Modifier.fillMaxSize(), verticalArrangement = Arrangement.spacedBy(Spacing.sm)) {
        ListenSheetHeader("Choose a book to listen with $friendName", onClose)
        Row(
            Modifier.padding(horizontal = Spacing.md),
            horizontalArrangement = Arrangement.spacedBy(Spacing.sm),
            verticalAlignment = Alignment.CenterVertically,
        ) {
            FeedSearchField(
                query = query,
                onQueryChange = { query = it },
                modifier = Modifier.weight(1f),
                background = colors.cardInner,
                bordered = false,
                focusRequester = focus,
                onFocusChange = {
                    searching = it
                    onSearchFocus(it)
                },
            )
            AnimatedVisibility(searching) {
                Text(
                    "Cancel", style = AppTheme.type.sm, color = colors.foreground,
                    modifier = Modifier.pressable {
                        focusManager.clearFocus()
                        query = ""
                    },
                )
            }
        }

        Box(Modifier.weight(1f).fillMaxWidth()) {
            when {
                showsList && results.isEmpty() -> FeedSearchEmpty(query)
                showsList -> LazyColumn(
                    contentPadding = PaddingValues(start = Spacing.md, end = Spacing.md, top = Spacing.sm, bottom = Spacing.sm),
                    verticalArrangement = Arrangement.spacedBy(Spacing.sm),
                ) {
                    itemsIndexed(results, key = { _, book -> book.id }) { index, book ->
                        val isSelected = book.id == selectedId
                        Column(verticalArrangement = Arrangement.spacedBy(Spacing.sm)) {
                            if (index > 0) InsetDivider(82.dp)
                            SelectableBookRow(
                                book = book,
                                isChosen = isSelected,
                                showsMore = isSelected || book.id != results.first().id,
                            ) { onSelect(if (isSelected) null else book.id) }
                        }
                    }
                }
                else -> Column(
                    Modifier.fillMaxSize(),
                    horizontalAlignment = Alignment.CenterHorizontally,
                    verticalArrangement = Arrangement.spacedBy(Spacing.sm, Alignment.CenterVertically),
                ) {
                    KitIcon("icon-book-open", size = 32.dp, tint = colors.foreground(0.6f))
                    Text("Choose a book to begin listening together.", style = AppTheme.type.base, color = colors.foreground)
                }
            }
        }

        val enabled = selectedId != null
        Box(
            Modifier
                .padding(start = Spacing.md, end = Spacing.md, bottom = Spacing.xs)
                .fillMaxWidth()
                .height(48.dp)
                .pressable(enabled = enabled, onClick = onNext)
                .background(if (enabled) colors.primary else colors.card, CircleShape),
            contentAlignment = Alignment.Center,
        ) {
            Text(
                "Next", style = AppTheme.type.baseMedium,
                color = if (enabled) colors.primaryForeground else colors.foreground(0.6f),
            )
        }
    }
}

/** Step two of a session: confirm the invite and start listening. */
@Composable
private fun InviteListeners(
    book: Book,
    friendName: String,
    onClose: () -> Unit,
    onStart: (Book, List<ListenFriend>) -> Unit,
) {
    val repo = AppServices.repository
    val colors = AppTheme.colors
    Column(Modifier.fillMaxSize(), verticalArrangement = Arrangement.spacedBy(Spacing.md)) {
        ListenSheetHeader("Choose a book to listen with $friendName", onClose)
        Column(
            Modifier.weight(1f).fillMaxWidth().appear(50),
            horizontalAlignment = Alignment.CenterHorizontally,
            verticalArrangement = Arrangement.spacedBy(Spacing.lg, Alignment.CenterVertically),
        ) {
            Column(horizontalAlignment = Alignment.CenterHorizontally, verticalArrangement = Arrangement.spacedBy(Spacing.xs)) {
                BookCover(book, width = 160.dp, cornerRadius = Radius.sm)
                Text(
                    book.title, style = AppTheme.type.smMedium, color = colors.foreground,
                    modifier = Modifier.padding(top = Spacing.xs),
                )
                Text(repo.author(book.authorId)?.name.orEmpty(), style = AppTheme.type.sm, color = colors.foreground(0.7f))
            }
            Row(horizontalArrangement = Arrangement.spacedBy(Spacing.md), verticalAlignment = Alignment.CenterVertically) {
                Avatar(repo.user.avatarImage ?: "avatar-person-06", symbol = "person.fill", size = 64.dp)
                KitIcon("link", size = 20.dp, tint = colors.foreground(0.6f))
                Avatar("avatar-person-09", symbol = "person.fill", size = 64.dp)
            }
        }
        Row(
            Modifier
                .padding(start = Spacing.md, end = Spacing.md, bottom = Spacing.xs)
                .fillMaxWidth()
                .height(48.dp)
                .pressable { onStart(book, ListenFriend.samples.take(3)) }
                .background(colors.primary, CircleShape),
            horizontalArrangement = Arrangement.spacedBy(Spacing.xs, Alignment.CenterHorizontally),
            verticalAlignment = Alignment.CenterVertically,
        ) {
            Text("Invite to Listen", style = AppTheme.type.baseMedium, color = colors.primaryForeground)
            Icon(Icons.AutoMirrored.Rounded.Send, null, tint = colors.primaryForeground, modifier = Modifier.size(14.dp))
        }
    }
}

// endregion

// region Listeners

/** Bottom sheet listing session listeners with moderation and session options. */
@OptIn(ExperimentalMaterial3Api::class)
@Composable
internal fun ListenersOptionsSheet(
    listeners: List<ListenFriend>,
    allowReactions: Boolean,
    onAllowReactions: (Boolean) -> Unit,
    allowMessages: Boolean,
    onAllowMessages: (Boolean) -> Unit,
    onRemove: (ListenFriend) -> Unit,
    onLeave: () -> Unit,
    onDismiss: () -> Unit,
) {
    val sheetState = rememberModalBottomSheetState()
    val scope = rememberCoroutineScope()
    val colors = AppTheme.colors
    val repo = AppServices.repository
    var muted by rememberSaveable { mutableStateOf(listOf<String>()) }
    val close: () -> Unit = {
        scope.launch { sheetState.hide() }.invokeOnCompletion { onDismiss() }
    }

    ModalBottomSheet(onDismissRequest = onDismiss, sheetState = sheetState, containerColor = colors.elevated) {
        Box(Modifier.fillMaxWidth().height(44.dp).padding(horizontal = Spacing.md), contentAlignment = Alignment.Center) {
            Text("Listeners", style = AppTheme.type.baseSemibold, color = colors.foreground)
            Box(
                Modifier
                    .align(Alignment.CenterEnd)
                    .size(32.dp)
                    .pressable(onClick = close)
                    .background(colors.card, CircleShape),
                contentAlignment = Alignment.Center,
            ) {
                KitIcon("xmark", size = 12.dp, tint = colors.foreground)
            }
        }
        LazyColumn(
            Modifier.fillMaxWidth(),
            contentPadding = PaddingValues(start = Spacing.md, end = Spacing.md, top = Spacing.xs, bottom = Spacing.lg),
        ) {
            item { SectionTitle("Listening now") }
            item {
                Group {
                    ListenerRow("You", repo.user.avatarImage, "person.crop.circle.fill", status = "Listening")
                    listeners.forEach { friend ->
                        RowDivider()
                        val isMuted = friend.id in muted
                        ListenerRow(friend.name, friend.image, friend.symbol, status = if (isMuted) "Muted" else "Listening") {
                            var open by remember { mutableStateOf(false) }
                            Box {
                                Box(Modifier.size(32.dp).pressable { open = true }, contentAlignment = Alignment.Center) {
                                    KitIcon("ellipsis", size = 18.dp, tint = colors.foregroundMuted)
                                }
                                DropdownMenu(expanded = open, onDismissRequest = { open = false }) {
                                    MenuItem(
                                        if (isMuted) "Unmute" else "Mute",
                                        if (isMuted) "speaker.wave.2" else "speaker.slash",
                                    ) {
                                        open = false
                                        muted = if (isMuted) muted - friend.id else muted + friend.id
                                    }
                                    MenuItem("Remove", "person.badge.minus", destructive = true) {
                                        open = false
                                        onRemove(friend)
                                    }
                                }
                            }
                        }
                    }
                }
            }
            item { SectionTitle("Session") }
            item {
                Group {
                    SwitchRow("Allow reactions", allowReactions, onAllowReactions)
                    RowDivider()
                    SwitchRow("Allow messages", allowMessages, onAllowMessages)
                }
            }
            item { Spacer(Modifier.height(Spacing.lg)) }
            item {
                Group {
                    Row(
                        Modifier
                            .fillMaxWidth()
                            .pressable(onClick = onLeave)
                            .padding(horizontal = Spacing.md, vertical = Spacing.sm),
                        horizontalArrangement = Arrangement.spacedBy(Spacing.sm),
                        verticalAlignment = Alignment.CenterVertically,
                    ) {
                        KitIcon("rectangle.portrait.and.arrow.right", size = 20.dp, tint = colors.destructive)
                        Text("Leave session", style = AppTheme.type.base, color = colors.destructive)
                    }
                }
            }
        }
    }
}

@Composable
private fun SectionTitle(title: String) {
    Text(
        title,
        style = AppTheme.type.sm,
        color = AppTheme.colors.foregroundMuted,
        modifier = Modifier.padding(start = Spacing.md, top = Spacing.lg, bottom = Spacing.xs),
    )
}

@Composable
private fun Group(content: @Composable () -> Unit) {
    Column(
        Modifier
            .fillMaxWidth()
            .background(AppTheme.colors.card, RoundedCornerShape(Radius.md)),
    ) { content() }
}

@Composable
private fun RowDivider() {
    HorizontalDivider(Modifier.padding(start = Spacing.md), thickness = 0.5.dp, color = AppTheme.colors.border)
}

@Composable
private fun ListenerRow(
    name: String,
    image: String?,
    symbol: String,
    status: String,
    trailing: @Composable () -> Unit = {},
) {
    val colors = AppTheme.colors
    Row(
        Modifier.fillMaxWidth().padding(horizontal = Spacing.md, vertical = Spacing.sm),
        horizontalArrangement = Arrangement.spacedBy(Spacing.sm),
        verticalAlignment = Alignment.CenterVertically,
    ) {
        Avatar(image, symbol = symbol, size = 40.dp)
        Column(Modifier.weight(1f), verticalArrangement = Arrangement.spacedBy(2.dp)) {
            Text(name, style = AppTheme.type.baseMedium, color = colors.foreground)
            Row(horizontalArrangement = Arrangement.spacedBy(2.dp), verticalAlignment = Alignment.CenterVertically) {
                LiveDot(dotSize = 4.8.dp)
                Text(status, style = AppTheme.type.xs, color = colors.foregroundMuted)
            }
        }
        trailing()
    }
}

@Composable
private fun SwitchRow(title: String, checked: Boolean, onChange: (Boolean) -> Unit) {
    val colors = AppTheme.colors
    Row(
        Modifier.fillMaxWidth().padding(horizontal = Spacing.md, vertical = Spacing.xs),
        verticalAlignment = Alignment.CenterVertically,
    ) {
        Text(title, style = AppTheme.type.base, color = colors.foreground, modifier = Modifier.weight(1f))
        Switch(
            checked = checked,
            onCheckedChange = onChange,
            colors = SwitchDefaults.colors(
                checkedTrackColor = colors.successBright,
                checkedThumbColor = androidx.compose.ui.graphics.Color.White,
                checkedBorderColor = colors.successBright,
            ),
        )
    }
}

// endregion
