package com.example.audiobook.feature.messages

import android.content.Context
import android.graphics.Bitmap
import android.net.Uri
import androidx.activity.compose.rememberLauncherForActivityResult
import androidx.activity.result.PickVisualMediaRequest
import androidx.activity.result.contract.ActivityResultContracts
import androidx.compose.animation.core.LinearEasing
import androidx.compose.animation.core.RepeatMode
import androidx.compose.animation.core.animateFloat
import androidx.compose.animation.core.infiniteRepeatable
import androidx.compose.animation.core.rememberInfiniteTransition
import androidx.compose.animation.core.tween
import androidx.compose.foundation.background
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.PaddingValues
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.WindowInsets
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.ime
import androidx.compose.foundation.layout.navigationBars
import androidx.compose.foundation.layout.offset
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.items
import androidx.compose.foundation.lazy.rememberLazyListState
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.text.BasicTextField
import androidx.compose.foundation.text.KeyboardActions
import androidx.compose.foundation.text.KeyboardOptions
import androidx.compose.material3.DropdownMenu
import androidx.compose.material3.ExperimentalMaterial3Api
import androidx.compose.material3.IconButton
import androidx.compose.material3.Scaffold
import androidx.compose.material3.Text
import androidx.compose.material3.TopAppBar
import androidx.compose.material3.TopAppBarDefaults
import androidx.compose.runtime.Composable
import androidx.compose.runtime.DisposableEffect
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableIntStateOf
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.rememberCoroutineScope
import androidx.compose.runtime.saveable.rememberSaveable
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.draw.rotate
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.SolidColor
import androidx.compose.ui.graphics.graphicsLayer
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.platform.LocalDensity
import androidx.compose.ui.text.input.ImeAction
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.unit.dp
import com.example.audiobook.app.LocalNavigator
import com.example.audiobook.core.AppServices
import com.example.audiobook.designsystem.AppTheme
import com.example.audiobook.designsystem.KitIcon
import com.example.audiobook.designsystem.Radius
import com.example.audiobook.designsystem.Spacing
import com.example.audiobook.designsystem.components.KitImage
import com.example.audiobook.designsystem.components.LocalBottomInset
import com.example.audiobook.designsystem.p3Hex
import com.example.audiobook.designsystem.pressable
import com.example.audiobook.designsystem.reduceMotion
import com.example.audiobook.feature.feed.FeedVerifiedBadge
import com.example.audiobook.feature.feed.MenuItem
import com.example.audiobook.feature.feed.UriImage
import com.example.audiobook.feature.feed.jsonSaver
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.Job
import kotlinx.coroutines.delay
import kotlinx.coroutines.launch
import kotlinx.coroutines.withContext
import kotlinx.serialization.builtins.ListSerializer
import java.io.File
import java.time.Instant
import java.time.LocalDate
import java.time.ZoneId
import java.time.format.DateTimeFormatter
import java.util.Locale
import java.util.UUID
import kotlin.math.PI
import kotlin.math.max
import kotlin.math.sin

private val messagesSaver = jsonSaver(ListSerializer(DirectMessage.serializer()))

private sealed interface ChatItem {
    val key: String

    data class Day(val label: String) : ChatItem {
        override val key get() = "day-$label"
    }

    data class Message(val message: DirectMessage, val tail: Boolean) : ChatItem {
        override val key get() = message.id
    }
}

private fun chatItems(messages: List<DirectMessage>): List<ChatItem> {
    val zone = ZoneId.systemDefault()
    fun day(millis: Long): LocalDate = Instant.ofEpochMilli(millis).atZone(zone).toLocalDate()
    val result = mutableListOf<ChatItem>()
    var lastDay: LocalDate? = null
    messages.forEachIndexed { index, message ->
        val current = day(message.date)
        if (current != lastDay) {
            result += ChatItem.Day(dayLabel(current))
            lastDay = current
        }
        val next = messages.getOrNull(index + 1)
        val tail = next == null || next.isMine != message.isMine || day(next.date) != current
        result += ChatItem.Message(message, tail)
    }
    return result
}

private fun dayLabel(day: LocalDate): String {
    val today = LocalDate.now()
    return when (day) {
        today -> "Today"
        today.minusDays(1) -> "Yesterday"
        else -> day.format(DateTimeFormatter.ofPattern("MMM d, yyyy", Locale.getDefault()))
    }
}

/** A single chat thread with a composer and a mocked auto-reply. */
@OptIn(ExperimentalMaterial3Api::class)
@Composable
internal fun ChatScreen(conversation: DirectConversation) {
    val nav = LocalNavigator.current
    val context = LocalContext.current
    val player = AppServices.player
    val colors = AppTheme.colors
    val contact = conversation.contact
    val scope = rememberCoroutineScope()

    var messages by rememberSaveable(stateSaver = messagesSaver) { mutableStateOf(conversation.messages) }
    var draft by rememberSaveable { mutableStateOf("") }
    var isTyping by remember { mutableStateOf(false) }
    var replyCount by rememberSaveable { mutableIntStateOf(0) }
    var replyJob by remember { mutableStateOf<Job?>(null) }
    val items = chatItems(messages)
    val listState = rememberLazyListState(initialFirstVisibleItemIndex = items.lastIndex.coerceAtLeast(0))

    // Full-height chat: hide the mini player while visible.
    DisposableEffect(Unit) {
        player.miniPlayerSuppressionCount++
        onDispose { player.miniPlayerSuppressionCount-- }
    }

    /** Shows the typing indicator, then delivers a canned reply. */
    fun scheduleReply() {
        replyJob?.cancel()
        replyJob = scope.launch {
            delay(700)
            isTyping = true
            delay(1800)
            val replies = contact.replies.ifEmpty { listOf("Sounds good!") }
            val text = replies[replyCount % replies.size]
            replyCount++
            isTyping = false
            messages = messages + DirectMessage(DirectMessageKind.Text(text), isMine = false, date = System.currentTimeMillis())
        }
    }

    fun append(kind: DirectMessageKind) {
        messages = messages + DirectMessage(kind, isMine = true, date = System.currentTimeMillis())
        scheduleReply()
    }

    fun send() {
        val text = draft.trim()
        if (text.isEmpty()) return
        draft = ""
        append(DirectMessageKind.Text(text))
    }

    val photoPicker = rememberLauncherForActivityResult(ActivityResultContracts.PickVisualMedia()) { uri ->
        if (uri != null) append(DirectMessageKind.Photo(uri.toString()))
    }
    val camera = rememberLauncherForActivityResult(ActivityResultContracts.TakePicturePreview()) { bitmap ->
        if (bitmap != null) {
            scope.launch {
                saveToCache(context, bitmap)?.let { append(DirectMessageKind.Photo(it)) }
            }
        }
    }

    // Composer sits above the keyboard, or above the tab bar when one is shown.
    val density = LocalDensity.current
    val tabBar = (LocalBottomInset.current - Spacing.md).coerceAtLeast(0.dp)
    val imeBottom = WindowInsets.ime.getBottom(density)
    val navBottom = WindowInsets.navigationBars.getBottom(density)
    val composerBottom = with(density) { max(imeBottom, navBottom + tabBar.roundToPx()).toDp() }

    LaunchedEffect(messages.size, isTyping, imeBottom) {
        val last = listState.layoutInfo.totalItemsCount - 1
        if (last >= 0) listState.animateScrollToItem(last)
    }

    Scaffold(
        containerColor = colors.background,
        contentWindowInsets = WindowInsets(0, 0, 0, 0),
        topBar = {
            TopAppBar(
                colors = TopAppBarDefaults.topAppBarColors(
                    containerColor = colors.background,
                    scrolledContainerColor = colors.elevated,
                ),
                navigationIcon = {
                    if (nav.canPop) {
                        IconButton(onClick = { nav.pop() }) {
                            KitIcon("chevron.left", size = 22.dp, tint = colors.foreground)
                        }
                    }
                },
                title = {
                    Row(horizontalArrangement = Arrangement.spacedBy(Spacing.xs), verticalAlignment = Alignment.CenterVertically) {
                        DirectAvatar(contact, size = 28.dp)
                        Text(
                            contact.name, style = AppTheme.type.lgMedium, color = colors.foreground,
                            maxLines = 1, overflow = TextOverflow.Ellipsis,
                        )
                        if (contact.isVerified) FeedVerifiedBadge()
                    }
                },
                actions = {
                    var menu by remember { mutableStateOf(false) }
                    Box {
                        IconButton(onClick = { menu = true }) {
                            KitIcon("ellipsis", size = 14.dp, tint = colors.foreground, modifier = Modifier.rotate(90f))
                        }
                        DropdownMenu(expanded = menu, onDismissRequest = { menu = false }) {
                            MenuItem("Clear chat", "trash", destructive = true) {
                                menu = false
                                replyJob?.cancel()
                                isTyping = false
                                messages = emptyList()
                            }
                        }
                    }
                },
            )
        },
    ) { padding ->
        Column(Modifier.fillMaxSize().padding(top = padding.calculateTopPadding())) {
            LazyColumn(
                state = listState,
                modifier = Modifier.weight(1f).fillMaxWidth(),
                contentPadding = PaddingValues(start = Spacing.md, end = Spacing.md, top = Spacing.xs, bottom = Spacing.xs),
                verticalArrangement = Arrangement.spacedBy(6.dp),
            ) {
                items(items, key = { it.key }) { item ->
                    when (item) {
                        is ChatItem.Day -> Box(Modifier.fillMaxWidth().animateItem(), contentAlignment = Alignment.Center) {
                            Text(
                                item.label,
                                style = AppTheme.type.xs,
                                color = colors.foregroundMuted,
                                modifier = Modifier
                                    .padding(vertical = Spacing.xs)
                                    .background(colors.elevated, RoundedCornerShape(Radius.sm))
                                    .padding(horizontal = Spacing.xs, vertical = 4.dp),
                            )
                        }
                        is ChatItem.Message -> MessageRow(item.message, contact, item.tail, Modifier.animateItem())
                    }
                }
                if (isTyping) {
                    item(key = "typing") { TypingIndicator(contact, Modifier.animateItem()) }
                }
            }
            Composer(
                draft = draft,
                onDraftChange = { draft = it },
                onSend = ::send,
                onAdd = { photoPicker.launch(PickVisualMediaRequest(ActivityResultContracts.PickVisualMedia.ImageOnly)) },
                onCamera = { runCatching { camera.launch(null) } },
                modifier = Modifier.padding(bottom = composerBottom),
            )
        }
    }
}

/** Writes a captured photo to the app cache and returns its file URI. */
private suspend fun saveToCache(context: Context, bitmap: Bitmap): String? = withContext(Dispatchers.IO) {
    runCatching {
        val dir = File(context.cacheDir, "chat").apply { mkdirs() }
        val file = File(dir, "photo-${UUID.randomUUID()}.jpg")
        file.outputStream().use { bitmap.compress(Bitmap.CompressFormat.JPEG, 90, it) }
        Uri.fromFile(file).toString()
    }.getOrNull()
}

// region Composer

@Composable
private fun Composer(
    draft: String,
    onDraftChange: (String) -> Unit,
    onSend: () -> Unit,
    onAdd: () -> Unit,
    onCamera: () -> Unit,
    modifier: Modifier = Modifier,
) {
    val colors = AppTheme.colors
    Row(
        modifier
            .fillMaxWidth()
            .padding(horizontal = Spacing.md, vertical = Spacing.xs),
        horizontalArrangement = Arrangement.spacedBy(Spacing.xs),
        verticalAlignment = Alignment.CenterVertically,
    ) {
        RoundButton("icon-plus", onAdd)
        Box(
            Modifier
                .weight(1f)
                .height(48.dp)
                .background(colors.elevated, RoundedCornerShape(24.dp))
                .padding(horizontal = Spacing.md + Spacing.xxs),
            contentAlignment = Alignment.CenterStart,
        ) {
            if (draft.isEmpty()) Text("Message...", style = AppTheme.type.base, color = colors.foregroundMuted)
            BasicTextField(
                value = draft,
                onValueChange = onDraftChange,
                singleLine = true,
                textStyle = AppTheme.type.base.copy(color = colors.foreground),
                cursorBrush = SolidColor(colors.foreground),
                keyboardOptions = KeyboardOptions(imeAction = ImeAction.Send),
                keyboardActions = KeyboardActions(onSend = { onSend() }),
                modifier = Modifier.fillMaxWidth(),
            )
        }
        RoundButton("icon-camera", onCamera)
    }
}

/** 48 dp round composer button; tapping it keeps the keyboard focus. */
@Composable
private fun RoundButton(icon: String, onClick: () -> Unit) {
    Box(
        Modifier
            .size(48.dp)
            .pressable(onClick = onClick)
            .background(AppTheme.colors.elevated, CircleShape),
        contentAlignment = Alignment.Center,
    ) {
        KitIcon(icon, size = 16.dp, tint = AppTheme.colors.foreground(0.7f))
    }
}

// endregion

// region Messages

/** Rounded bubble with a tighter corner on the tail side. */
private fun bubbleShape(isMine: Boolean, tail: Boolean): RoundedCornerShape {
    val small = if (tail) 6.dp else 20.dp
    return RoundedCornerShape(
        topStart = 20.dp,
        topEnd = 20.dp,
        bottomStart = if (isMine) 20.dp else small,
        bottomEnd = if (isMine) small else 20.dp,
    )
}

@Composable
private fun MessageRow(message: DirectMessage, contact: DirectContact, tail: Boolean, modifier: Modifier = Modifier) {
    val colors = AppTheme.colors
    Row(
        modifier.fillMaxWidth(),
        horizontalArrangement = Arrangement.spacedBy(Spacing.xs, if (message.isMine) Alignment.End else Alignment.Start),
        verticalAlignment = Alignment.Bottom,
    ) {
        if (message.isMine) {
            Spacer(Modifier.width(56.dp - Spacing.xs))
        } else if (tail) {
            DirectAvatar(contact, size = 28.dp)
        } else {
            Spacer(Modifier.size(28.dp))
        }
        Box(Modifier.weight(1f, fill = false)) {
            when (val kind = message.kind) {
                is DirectMessageKind.Text -> Text(
                    kind.text,
                    style = AppTheme.type.base,
                    color = if (message.isMine) Color.White else colors.foreground,
                    modifier = Modifier
                        .background(if (message.isMine) p3Hex("#F43F5E") else colors.elevated, bubbleShape(message.isMine, tail))
                        .padding(horizontal = Spacing.md, vertical = Spacing.sm),
                )
                is DirectMessageKind.Book -> KitImage(
                    kind.coverImage,
                    Modifier.size(width = 96.dp, height = 128.dp).clip(RoundedCornerShape(Radius.md)),
                )
                is DirectMessageKind.Photo -> UriImage(
                    kind.uri,
                    Modifier.size(width = 200.dp, height = 240.dp).clip(RoundedCornerShape(Radius.md)),
                )
            }
        }
        if (!message.isMine) Spacer(Modifier.width(56.dp - Spacing.xs))
    }
}

@Composable
private fun TypingIndicator(contact: DirectContact, modifier: Modifier = Modifier) {
    val colors = AppTheme.colors
    val reduce = reduceMotion()
    val transition = rememberInfiniteTransition(label = "typing")
    val phase by transition.animateFloat(
        initialValue = 0f,
        targetValue = (2 * PI).toFloat(),
        animationSpec = infiniteRepeatable(tween(1257, easing = LinearEasing), RepeatMode.Restart),
        label = "phase",
    )
    Row(
        modifier.fillMaxWidth(),
        horizontalArrangement = Arrangement.spacedBy(Spacing.xs),
        verticalAlignment = Alignment.Bottom,
    ) {
        DirectAvatar(contact, size = 28.dp)
        Row(
            Modifier
                .height(40.dp)
                .background(colors.elevated, bubbleShape(isMine = false, tail = true))
                .padding(horizontal = 14.dp),
            horizontalArrangement = Arrangement.spacedBy(5.dp),
            verticalAlignment = Alignment.CenterVertically,
        ) {
            repeat(3) { index ->
                val wave = if (reduce) 0.5f else ((sin(phase - index * 0.9f) + 1f) / 2f)
                Box(
                    Modifier
                        .offset(y = (-4).dp * wave)
                        .size(7.dp)
                        .graphicsLayer { alpha = 0.5f + wave * 0.5f }
                        .background(colors.foregroundMuted, CircleShape),
                )
            }
        }
    }
}

// endregion
