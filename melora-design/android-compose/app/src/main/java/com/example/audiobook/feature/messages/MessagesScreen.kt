package com.example.audiobook.feature.messages

import androidx.compose.foundation.ExperimentalFoundationApi
import androidx.compose.foundation.background
import androidx.compose.foundation.combinedClickable
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.PaddingValues
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.calculateEndPadding
import androidx.compose.foundation.layout.calculateStartPadding
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.items
import androidx.compose.foundation.lazy.itemsIndexed
import androidx.compose.material3.DropdownMenu
import androidx.compose.material3.ExperimentalMaterial3Api
import androidx.compose.material3.ModalBottomSheet
import androidx.compose.material3.SwipeToDismissBox
import androidx.compose.material3.SwipeToDismissBoxValue
import androidx.compose.material3.Text
import androidx.compose.material3.rememberModalBottomSheetState
import androidx.compose.material3.rememberSwipeToDismissBoxState
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.rememberCoroutineScope
import androidx.compose.runtime.saveable.rememberSaveable
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.platform.LocalLayoutDirection
import androidx.compose.ui.text.TextStyle
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import com.example.audiobook.app.LocalNavigator
import com.example.audiobook.app.Screen
import com.example.audiobook.designsystem.AppTheme
import com.example.audiobook.designsystem.KitIcon
import com.example.audiobook.designsystem.Motion
import com.example.audiobook.designsystem.Spacing
import com.example.audiobook.designsystem.appear
import com.example.audiobook.designsystem.components.AppScreen
import com.example.audiobook.designsystem.components.TitleStyle
import com.example.audiobook.designsystem.components.ToolbarIcon
import com.example.audiobook.designsystem.pressable
import com.example.audiobook.feature.feed.FeedSearchEmpty
import com.example.audiobook.feature.feed.FeedSearchField
import com.example.audiobook.feature.feed.FeedVerifiedBadge
import com.example.audiobook.feature.feed.InsetDivider
import com.example.audiobook.feature.feed.MenuItem
import com.example.audiobook.feature.feed.jsonSaver
import kotlinx.coroutines.launch
import kotlinx.serialization.builtins.ListSerializer

/** A chat thread. */
data class ChatRoute(val conversation: DirectConversation) : Screen {
    @Composable override fun Content() = ChatScreen(conversation)
}

private val conversationsSaver = jsonSaver(ListSerializer(DirectConversation.serializer()))

/** Conversation list with search, swipe actions and a long-press menu. Tapping a row opens the chat. */
@Composable
fun MessagesScreen() {
    val nav = LocalNavigator.current
    var conversations by rememberSaveable(stateSaver = conversationsSaver) { mutableStateOf(DirectConversation.samples()) }
    var query by rememberSaveable { mutableStateOf("") }
    var isPickingContact by rememberSaveable { mutableStateOf(false) }
    val filtered = if (query.isEmpty()) conversations else conversations.filter {
        it.contact.name.contains(query, ignoreCase = true) ||
            (it.lastMessage?.preview?.contains(query, ignoreCase = true) ?: false)
    }

    fun update(id: String, change: (DirectConversation) -> DirectConversation) {
        conversations = conversations.map { if (it.id == id) change(it) else it }
    }

    AppScreen(
        title = "Messages",
        titleStyle = TitleStyle.Inline,
        actions = {
            ToolbarIcon("icon-square-pen", "New message", size = 20.dp) { isPickingContact = true }
        },
    ) { padding ->
        val dir = LocalLayoutDirection.current
        LazyColumn(
            Modifier.fillMaxSize(),
            contentPadding = PaddingValues(
                start = padding.calculateStartPadding(dir),
                end = padding.calculateEndPadding(dir),
                top = padding.calculateTopPadding() + Spacing.xs,
                bottom = padding.calculateBottomPadding(),
            ),
        ) {
            item(key = "search") {
                FeedSearchField(
                    query, { query = it },
                    Modifier
                        .fillMaxWidth()
                        .padding(start = Spacing.md, end = Spacing.md, bottom = Spacing.sm),
                )
            }
            if (filtered.isEmpty()) {
                item(key = "empty") {
                    if (query.isEmpty()) NoMessages() else FeedSearchEmpty(query)
                }
            }
            itemsIndexed(filtered, key = { _, item -> item.id }) { index, conversation ->
                Column(
                    Modifier
                        .animateItem()
                        .appear(minOf(index, 8) * Motion.STAGGER),
                ) {
                    ConversationItem(
                        conversation = conversation,
                        onOpen = { nav.push(ChatRoute(conversation)) },
                        onDelete = { conversations = conversations.filter { it.id != conversation.id } },
                        onToggleMute = { update(conversation.id) { it.copy(isMuted = !it.isMuted) } },
                        onToggleUnread = { update(conversation.id) { it.copy(isUnread = !it.isUnread) } },
                    )
                    if (index < filtered.lastIndex) InsetDivider(Spacing.md + 44.dp + Spacing.md)
                }
            }
        }
    }

    if (isPickingContact) {
        NewMessageSheet(onDismiss = { isPickingContact = false }) { contact ->
            val existing = conversations.firstOrNull { it.contact.id == contact.id }
            val conversation = existing ?: DirectConversation(contact.id, contact, emptyList()).also {
                conversations = listOf(it) + conversations
            }
            nav.push(ChatRoute(conversation))
        }
    }
}

@Composable
private fun NoMessages() {
    val colors = AppTheme.colors
    Column(
        Modifier.fillMaxWidth().padding(horizontal = Spacing.lg, vertical = 120.dp),
        horizontalAlignment = Alignment.CenterHorizontally,
        verticalArrangement = Arrangement.spacedBy(Spacing.xs),
    ) {
        KitIcon("bubble.left.and.bubble.right", size = 40.dp, tint = colors.foregroundMuted)
        Text("No messages", style = AppTheme.type.xlSemibold, color = colors.foreground)
        Text(
            "Start a chat with a friend.", style = AppTheme.type.base, color = colors.foregroundMuted,
            textAlign = TextAlign.Center,
        )
    }
}

@OptIn(ExperimentalMaterial3Api::class, ExperimentalFoundationApi::class)
@Composable
private fun ConversationItem(
    conversation: DirectConversation,
    onOpen: () -> Unit,
    onDelete: () -> Unit,
    onToggleMute: () -> Unit,
    onToggleUnread: () -> Unit,
) {
    val colors = AppTheme.colors
    val scope = rememberCoroutineScope()
    val state = rememberSwipeToDismissBoxState()
    var menu by remember { mutableStateOf(false) }

    SwipeToDismissBox(
        state = state,
        backgroundContent = {
            val direction = state.dismissDirection
            val (color, icon, label, alignment) = when (direction) {
                SwipeToDismissBoxValue.EndToStart -> Quad(colors.destructive, "trash", "Delete", Alignment.CenterEnd)
                SwipeToDismissBoxValue.StartToEnd -> Quad(
                    colors.info,
                    if (conversation.isUnread) "envelope.open" else "envelope.badge",
                    if (conversation.isUnread) "Read" else "Unread",
                    Alignment.CenterStart,
                )
                else -> Quad(Color.Transparent, "", "", Alignment.Center)
            }
            Box(
                Modifier
                    .fillMaxSize()
                    .background(color)
                    .padding(horizontal = Spacing.lg),
                contentAlignment = alignment,
            ) {
                if (icon.isNotEmpty()) {
                    Column(horizontalAlignment = Alignment.CenterHorizontally) {
                        KitIcon(icon, size = 20.dp, tint = Color.White)
                        Text(label, style = AppTheme.type.xsMedium, color = Color.White)
                    }
                }
            }
        },
        onDismiss = { value ->
            when (value) {
                SwipeToDismissBoxValue.EndToStart -> onDelete()
                SwipeToDismissBoxValue.StartToEnd -> {
                    onToggleUnread()
                    scope.launch { state.reset() }
                }
                SwipeToDismissBoxValue.Settled -> Unit
            }
        },
    ) {
        Box {
            ConversationRow(
                conversation,
                Modifier
                    .background(colors.background)
                    .combinedClickable(onClick = onOpen, onLongClick = { menu = true }),
            )
            DropdownMenu(expanded = menu, onDismissRequest = { menu = false }) {
                MenuItem(
                    if (conversation.isUnread) "Mark as read" else "Mark as unread",
                    if (conversation.isUnread) "envelope.open" else "envelope.badge",
                ) { menu = false; onToggleUnread() }
                MenuItem(
                    if (conversation.isMuted) "Unmute" else "Mute",
                    if (conversation.isMuted) "bell" else "bell.slash",
                ) { menu = false; onToggleMute() }
                MenuItem("Delete", "trash", destructive = true) { menu = false; onDelete() }
            }
        }
    }
}

private data class Quad(val color: Color, val icon: String, val label: String, val alignment: Alignment)

/** One row of the conversation list. */
@Composable
private fun ConversationRow(conversation: DirectConversation, modifier: Modifier = Modifier) {
    val colors = AppTheme.colors
    Row(
        modifier
            .fillMaxWidth()
            .padding(horizontal = Spacing.md, vertical = Spacing.sm),
        horizontalArrangement = Arrangement.spacedBy(Spacing.md),
        verticalAlignment = Alignment.CenterVertically,
    ) {
        DirectAvatar(conversation.contact, size = 44.dp)
        Column(Modifier.weight(1f), verticalArrangement = Arrangement.spacedBy(Spacing.xs)) {
            Row(horizontalArrangement = Arrangement.spacedBy(Spacing.xxs), verticalAlignment = Alignment.CenterVertically) {
                Text(conversation.contact.name, style = AppTheme.type.smMedium, color = colors.foreground(0.9f))
                if (conversation.contact.isVerified) FeedVerifiedBadge()
                if (conversation.isMuted) KitIcon("bell", size = 12.dp, tint = colors.foregroundMuted)
                Spacer(Modifier.weight(1f))
                KitIcon("chevron.right", size = 14.dp, tint = colors.foreground(0.7f))
            }
            Row(horizontalArrangement = Arrangement.spacedBy(Spacing.xxs), verticalAlignment = Alignment.CenterVertically) {
                val unread = conversation.isUnread
                Text(
                    conversation.lastMessage?.preview.orEmpty(),
                    style = TextStyle(
                        fontSize = 12.sp, lineHeight = 16.sp,
                        fontWeight = if (unread) FontWeight.Medium else FontWeight.Normal,
                    ),
                    color = colors.foreground(if (unread) 0.9f else 0.6f),
                    maxLines = 1,
                    overflow = TextOverflow.Ellipsis,
                    modifier = Modifier.weight(1f, fill = false),
                )
                conversation.lastMessage?.let { last ->
                    Text("•", style = AppTheme.type.xs, color = colors.foreground(0.5f))
                    Text(directShortAgo(last.date), style = AppTheme.type.xs, color = colors.foreground(0.5f))
                }
            }
        }
    }
}

/** Contact picker for starting a chat. */
@OptIn(ExperimentalMaterial3Api::class)
@Composable
private fun NewMessageSheet(onDismiss: () -> Unit, onPick: (DirectContact) -> Unit) {
    val sheetState = rememberModalBottomSheetState()
    val scope = rememberCoroutineScope()
    val colors = AppTheme.colors
    ModalBottomSheet(onDismissRequest = onDismiss, sheetState = sheetState, containerColor = colors.elevated) {
        Text(
            "New message", style = AppTheme.type.lgMedium, color = colors.foreground,
            modifier = Modifier.padding(horizontal = Spacing.md, vertical = Spacing.xs),
        )
        LazyColumn(contentPadding = PaddingValues(bottom = Spacing.lg)) {
            items(DirectConversation.contacts, key = { it.id }) { contact ->
                Row(
                    Modifier
                        .fillMaxWidth()
                        .pressable {
                            scope.launch { sheetState.hide() }.invokeOnCompletion {
                                onDismiss()
                                onPick(contact)
                            }
                        }
                        .padding(horizontal = Spacing.md, vertical = Spacing.sm),
                    horizontalArrangement = Arrangement.spacedBy(Spacing.md),
                    verticalAlignment = Alignment.CenterVertically,
                ) {
                    DirectAvatar(contact, size = 44.dp)
                    Text(contact.name, style = AppTheme.type.baseMedium, color = colors.foreground)
                    if (contact.isVerified) FeedVerifiedBadge()
                }
            }
        }
    }
}
