package com.example.audiobook.feature.notifications

import androidx.compose.animation.AnimatedVisibility
import androidx.compose.animation.animateContentSize
import androidx.compose.animation.fadeIn
import androidx.compose.animation.fadeOut
import androidx.compose.animation.scaleIn
import androidx.compose.animation.scaleOut
import androidx.compose.foundation.Image
import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.clickable
import androidx.compose.foundation.interaction.MutableInteractionSource
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.PaddingValues
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.offset
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material3.ExperimentalMaterial3Api
import androidx.compose.material3.SegmentedButton
import androidx.compose.material3.SegmentedButtonDefaults
import androidx.compose.material3.SingleChoiceSegmentedButtonRow
import androidx.compose.material3.Text
import androidx.compose.material3.pulltorefresh.PullToRefreshBox
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateListOf
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.blur
import androidx.compose.ui.draw.clip
import androidx.compose.ui.draw.shadow
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.hapticfeedback.HapticFeedbackType
import androidx.compose.ui.layout.ContentScale
import androidx.compose.ui.platform.LocalHapticFeedback
import androidx.compose.ui.text.SpanStyle
import androidx.compose.ui.text.TextStyle
import androidx.compose.ui.text.buildAnnotatedString
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.withStyle
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import com.example.audiobook.app.BookRoute
import com.example.audiobook.app.LocalNavigator
import com.example.audiobook.app.Screen
import com.example.audiobook.core.AppServices
import com.example.audiobook.core.Book
import com.example.audiobook.designsystem.AppTheme
import com.example.audiobook.designsystem.components.SegmentLabel
import com.example.audiobook.designsystem.KitIcon
import com.example.audiobook.designsystem.Radius
import com.example.audiobook.designsystem.Spacing
import com.example.audiobook.designsystem.appear
import com.example.audiobook.designsystem.components.AppScreen
import com.example.audiobook.designsystem.components.TitleStyle
import com.example.audiobook.designsystem.components.ToolbarIcon
import com.example.audiobook.designsystem.components.kitPainter
import com.example.audiobook.designsystem.hexColor
import com.example.audiobook.designsystem.pressable
import kotlinx.coroutines.delay

/** Notification center, opened from the bell on Home. */
data object NotificationsRoute : Screen {
    @Composable override fun Content() = NotificationsScreen()
}

/**
 * Notification center: a filter control on top of one card listing the
 * notifications, with inline friend-request actions and a release banner.
 */
@OptIn(ExperimentalMaterial3Api::class)
@Composable
fun NotificationsScreen() {
    val repo = AppServices.repository
    val nav = LocalNavigator.current
    val colors = AppTheme.colors
    val haptics = LocalHapticFeedback.current
    val items = remember { mutableStateListOf(*AppNotification.samples.toTypedArray()) }
    var filter by remember { mutableStateOf(NotificationFilter.All) }
    var isRefreshing by remember { mutableStateOf(false) }
    val visible = if (filter == NotificationFilter.All) items.toList() else items.filter { it.group == filter }

    LaunchedEffect(isRefreshing) {
        if (isRefreshing) { delay(1000); isRefreshing = false }
    }

    fun markRead(item: AppNotification) {
        val i = items.indexOfFirst { it.id == item.id }
        if (i >= 0 && items[i].isUnread) items[i] = items[i].copy(isUnread = false)
    }

    AppScreen(
        title = "Notifications",
        titleStyle = TitleStyle.Inline,
        actions = {
            ToolbarIcon("icon-settings-2", contentDescription = "Mark all as read", size = 20.dp) {
                for (i in items.indices) items[i] = items[i].copy(isUnread = false)
            }
        },
    ) { padding ->
        PullToRefreshBox(
            isRefreshing = isRefreshing,
            onRefresh = { isRefreshing = true },
            modifier = Modifier.fillMaxSize().padding(top = padding.calculateTopPadding()),
        ) {
            LazyColumn(
                Modifier.fillMaxSize(),
                contentPadding = PaddingValues(
                    start = Spacing.md,
                    end = Spacing.md,
                    top = Spacing.xs,
                    bottom = padding.calculateBottomPadding() + Spacing.md,
                ),
            ) {
                item {
                    val shape = RoundedCornerShape(Radius.lg)
                    Column(
                        Modifier
                            .fillMaxWidth()
                            .background(colors.elevated, shape)
                            .border(0.5.dp, colors.border, shape)
                            .padding(Spacing.md)
                            .animateContentSize(),
                    ) {
                        SingleChoiceSegmentedButtonRow(Modifier.fillMaxWidth().padding(bottom = Spacing.xs)) {
                            NotificationFilter.entries.forEachIndexed { index, option ->
                                SegmentedButton(
                                    selected = filter == option,
                                    onClick = {
                                        filter = option
                                        haptics.performHapticFeedback(HapticFeedbackType.SegmentTick)
                                    },
                                    shape = SegmentedButtonDefaults.itemShape(index, NotificationFilter.entries.size),
                                    icon = {},
                                    contentPadding = PaddingValues(horizontal = 4.dp),
                                ) { SegmentLabel(option.title, filter == option) }
                            }
                        }
                        if (visible.isEmpty()) {
                            EmptyState()
                        }
                        visible.forEachIndexed { index, item ->
                            Box(Modifier.appear(minOf(index * 50, 400))) {
                                NotificationRow(
                                    item = item,
                                    book = item.bookId?.let(repo::book),
                                    onTap = {
                                        markRead(item)
                                        if (item.kind == NotificationKind.Resume) item.bookId?.let { nav.push(BookRoute(it)) }
                                    },
                                    onOpenBook = { markRead(item); nav.push(BookRoute(it.id)) },
                                    onRespond = { items.removeAll { it.id == item.id } },
                                )
                            }
                            if (index < visible.size - 1) {
                                Box(Modifier.fillMaxWidth().padding(start = 48.dp).height(0.5.dp).background(colors.border))
                            }
                        }
                    }
                }
            }
        }
    }
}

@Composable
private fun EmptyState() {
    val colors = AppTheme.colors
    Column(
        Modifier.fillMaxWidth().padding(vertical = Spacing.xxl),
        horizontalAlignment = Alignment.CenterHorizontally,
        verticalArrangement = Arrangement.spacedBy(Spacing.xs),
    ) {
        KitIcon("bell.slash", size = 40.dp, tint = colors.foregroundMuted)
        Text("No notifications", style = AppTheme.type.title2, color = colors.foreground)
        Text("You're all caught up.", style = AppTheme.type.base, color = colors.foregroundMuted)
    }
}

// MARK: Row

@Composable
private fun NotificationRow(
    item: AppNotification,
    book: Book?,
    onTap: () -> Unit,
    onOpenBook: (Book) -> Unit,
    onRespond: () -> Unit,
) {
    val colors = AppTheme.colors
    Row(
        Modifier
            .fillMaxWidth()
            .clickable(interactionSource = remember { MutableInteractionSource() }, indication = null, onClick = onTap)
            .padding(vertical = Spacing.md),
        horizontalArrangement = Arrangement.spacedBy(Spacing.md),
    ) {
        Leading(item)
        Column(Modifier.weight(1f), verticalArrangement = Arrangement.spacedBy(Spacing.xxs)) {
            Headline(item)
            item.subtitle?.let {
                Text(markdownBold(it), style = AppTheme.type.xs, color = colors.foreground(0.8f))
            }
            if (item.kind == NotificationKind.Release && book != null) ReleaseCard(book) { onOpenBook(book) }
            if (item.kind == NotificationKind.Like) LikerStack(Modifier.padding(vertical = Spacing.xxs))
            Text(item.time, style = AppTheme.type.xs, color = colors.foreground(0.6f))
            if (item.kind == NotificationKind.FriendRequest) FriendActions(onRespond)
        }
        AnimatedVisibility(item.isUnread, enter = fadeIn() + scaleIn(), exit = fadeOut() + scaleOut()) {
            Box(
                Modifier
                    .padding(top = Spacing.xs)
                    .size(8.dp)
                    .background(colors.successBright, CircleShape),
            )
        }
    }
}

/** "Anna → sent you a friend request": actor in medium weight, action muted. */
@Composable
private fun Headline(item: AppNotification) {
    val colors = AppTheme.colors
    val text = buildAnnotatedString {
        if (item.actor != null) {
            withStyle(SpanStyle(fontWeight = FontWeight.Medium, color = colors.foreground)) { append(item.actor) }
            withStyle(SpanStyle(color = colors.foreground(0.6f))) { append(" → ") }
            withStyle(SpanStyle(color = colors.foreground(0.8f))) { append(item.title) }
        } else {
            withStyle(SpanStyle(fontWeight = FontWeight.Medium, color = colors.foreground)) { append(item.title) }
        }
    }
    Text(text, style = AppTheme.type.base)
}

/** Renders inline `**bold**` spans. */
@Composable
private fun markdownBold(source: String) = buildAnnotatedString {
    source.split("**").forEachIndexed { index, part ->
        if (index % 2 == 1) withStyle(SpanStyle(fontWeight = FontWeight.Bold)) { append(part) } else append(part)
    }
}

@Composable
private fun Leading(item: AppNotification) {
    val colors = AppTheme.colors
    when (item.kind) {
        NotificationKind.Release -> Box(
            Modifier
                .size(32.dp)
                .background(if (colors.isDark) hexColor("#FBCFE8") else hexColor("#FCE7F3"), CircleShape),
            contentAlignment = Alignment.Center,
        ) { Text("🎉", style = TextStyle(fontSize = 16.sp)) }
        NotificationKind.Goal -> Box(
            Modifier
                .size(32.dp)
                .background(colors.muted, RoundedCornerShape(Radius.sm))
                .padding(7.dp),
            contentAlignment = Alignment.Center,
        ) { Image(kitPainter("logo-icon"), null, contentScale = ContentScale.Fit, modifier = Modifier.matchParentSize()) }
        NotificationKind.Like -> Box(
            Modifier.size(32.dp).background(colors.muted, CircleShape),
            contentAlignment = Alignment.Center,
        ) { KitIcon("icon-thumbs-up", size = 16.dp, tint = colors.foreground) }
        NotificationKind.Download -> Box(
            Modifier.size(32.dp).background(colors.success, CircleShape),
            contentAlignment = Alignment.Center,
        ) { KitIcon("icon-download", size = 16.dp, tint = Color.White) }
        else -> item.avatarImage?.let {
            Image(
                kitPainter(it),
                contentDescription = null,
                contentScale = ContentScale.Crop,
                modifier = Modifier.size(32.dp).clip(CircleShape),
            )
        }
    }
}

@Composable
private fun LikerStack(modifier: Modifier = Modifier) {
    val colors = AppTheme.colors
    val names = listOf("notif-avatar-liker-1", "notif-avatar-liker-2", "notif-avatar-liker-3", "notif-avatar-liker-4")
    Row(modifier) {
        names.forEachIndexed { index, name ->
            Image(
                kitPainter(name),
                contentDescription = null,
                contentScale = ContentScale.Crop,
                modifier = Modifier
                    .offset(x = (-7 * index).dp)
                    .size(28.dp)
                    .clip(CircleShape)
                    .border(2.dp, colors.elevated, CircleShape),
            )
        }
        Box(
            Modifier
                .offset(x = (-7 * names.size).dp)
                .size(28.dp)
                .background(colors.muted, CircleShape)
                .border(2.dp, colors.elevated, CircleShape),
            contentAlignment = Alignment.Center,
        ) { Text("KL", style = TextStyle(fontSize = 11.sp, fontWeight = FontWeight.Medium), color = colors.foreground) }
    }
}

@Composable
private fun ReleaseCard(book: Book, onClick: () -> Unit) {
    val shape = RoundedCornerShape(Radius.md)
    Box(
        Modifier
            .padding(vertical = Spacing.xxs)
            .fillMaxWidth()
            .height(183.dp)
            .pressable(onClick = onClick)
            .clip(shape),
        contentAlignment = Alignment.CenterStart,
    ) {
        Image(kitPainter(book.coverImage), null, contentScale = ContentScale.Crop, modifier = Modifier.matchParentSize().blur(6.dp))
        Box(Modifier.matchParentSize().background(Color.Black.copy(alpha = 0.35f)))
        Row(
            Modifier.padding(start = Spacing.lg),
            horizontalArrangement = Arrangement.spacedBy(Spacing.md),
            verticalAlignment = Alignment.CenterVertically,
        ) {
            Image(
                kitPainter(book.coverImage),
                contentDescription = null,
                contentScale = ContentScale.Crop,
                modifier = Modifier
                    .shadow(8.dp, RoundedCornerShape(Radius.sm))
                    .width(110.dp)
                    .height(142.dp)
                    .clip(RoundedCornerShape(Radius.sm)),
            )
            Row(horizontalArrangement = Arrangement.spacedBy(Spacing.xs), verticalAlignment = Alignment.CenterVertically) {
                Box(Modifier.size(36.dp).background(Color(0xFFFAFAFA), CircleShape), contentAlignment = Alignment.Center) {
                    KitIcon("icon-play-solid", size = 16.dp, tint = Color.Black)
                }
                Text("Listen\nNow", style = AppTheme.type.baseMedium, color = Color.White)
            }
            Spacer(Modifier.weight(1f))
        }
    }
}

@Composable
private fun FriendActions(onRespond: () -> Unit) {
    val colors = AppTheme.colors
    Row(Modifier.padding(top = Spacing.xs), horizontalArrangement = Arrangement.spacedBy(Spacing.xs)) {
        Box(
            Modifier
                .height(36.dp)
                .pressable(onClick = onRespond)
                .background(colors.primary, CircleShape)
                .padding(horizontal = Spacing.lg),
            contentAlignment = Alignment.Center,
        ) { Text("Accept", style = AppTheme.type.baseMedium, color = colors.primaryForeground) }
        Box(
            Modifier
                .height(36.dp)
                .pressable(onClick = onRespond)
                .border(1.dp, colors.border, CircleShape)
                .padding(horizontal = Spacing.md),
            contentAlignment = Alignment.Center,
        ) { Text("Decline", style = AppTheme.type.baseMedium, color = colors.foreground(0.8f)) }
    }
}

// MARK: Mock model

internal enum class NotificationFilter(val title: String) {
    All("All"), Activity("Activity"), Books("Books"), Community("Community"),
}

internal enum class NotificationKind { Release, Goal, FriendRequest, Like, Follow, Download, Resume, NoteLike }

internal data class AppNotification(
    val id: Int,
    val kind: NotificationKind,
    val group: NotificationFilter,
    /** Person (or group) the notification is about, shown before the arrow. */
    val actor: String? = null,
    val title: String,
    /** Supports inline `**bold**`. */
    val subtitle: String? = null,
    val bookId: String? = null,
    /** Photo of the person or book behind the notification, if any. */
    val avatarImage: String? = null,
    val time: String,
    val isUnread: Boolean,
) {
    companion object {
        val samples = listOf(
            AppNotification(1, NotificationKind.Release, NotificationFilter.Books, title = "New Release", subtitle = "Oblomov - Ivan Goncharov", bookId = "book-oblomov", time = "1d ago", isUnread = false),
            AppNotification(2, NotificationKind.Goal, NotificationFilter.Activity, title = "Reading Goal", subtitle = "You finished **3 books** this month 🎉", time = "1d ago", isUnread = true),
            AppNotification(3, NotificationKind.FriendRequest, NotificationFilter.Community, actor = "Anna", title = "sent you a friend request", avatarImage = "notif-avatar-anna", time = "1d ago", isUnread = true),
            AppNotification(4, NotificationKind.Like, NotificationFilter.Community, actor = "5 people", title = "liked your review on “Crime and Punishment”", time = "1d ago", isUnread = false),
            AppNotification(5, NotificationKind.Follow, NotificationFilter.Community, actor = "Chani", title = "started following you", avatarImage = "notif-avatar-chani", time = "1d ago", isUnread = true),
            AppNotification(6, NotificationKind.Download, NotificationFilter.Books, title = "The Brothers Karamazov • download completed", time = "1d ago", isUnread = false),
            AppNotification(7, NotificationKind.Resume, NotificationFilter.Activity, title = "You left off at Chapter 12 of Dune", subtitle = "tap to continue", bookId = "book-dune", avatarImage = "cover-dune", time = "1d ago", isUnread = false),
            AppNotification(8, NotificationKind.NoteLike, NotificationFilter.Community, actor = "Emily liked", title = "your note on “The Lord of the Rings”", avatarImage = "notif-avatar-anna", time = "1d ago", isUnread = false),
        )
    }
}
