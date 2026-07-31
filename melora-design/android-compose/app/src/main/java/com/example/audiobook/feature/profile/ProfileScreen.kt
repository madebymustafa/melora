package com.example.audiobook.feature.profile

import androidx.compose.animation.AnimatedContent
import androidx.compose.animation.AnimatedVisibility
import androidx.compose.animation.core.tween
import androidx.compose.animation.fadeIn
import androidx.compose.animation.fadeOut
import androidx.compose.animation.slideInVertically
import androidx.compose.animation.slideOutVertically
import androidx.compose.animation.togetherWith
import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.PaddingValues
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material3.DropdownMenu
import androidx.compose.material3.DropdownMenuItem
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateListOf
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.saveable.rememberSaveable
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.text.SpanStyle
import androidx.compose.ui.text.buildAnnotatedString
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.text.withStyle
import androidx.compose.ui.unit.Dp
import androidx.compose.ui.unit.dp
import com.example.audiobook.app.BookDetailRoute
import com.example.audiobook.app.LocalNavigator
import com.example.audiobook.app.ReviewsRoute
import com.example.audiobook.core.AppServices
import com.example.audiobook.designsystem.AppTheme
import com.example.audiobook.designsystem.KitIcon
import com.example.audiobook.designsystem.Motion
import com.example.audiobook.designsystem.Radius
import com.example.audiobook.designsystem.Spacing
import com.example.audiobook.designsystem.appear
import com.example.audiobook.designsystem.components.AppScreen
import com.example.audiobook.designsystem.components.Avatar
import com.example.audiobook.designsystem.components.KitImage
import com.example.audiobook.designsystem.components.TitleStyle
import com.example.audiobook.designsystem.glass
import com.example.audiobook.designsystem.p3
import com.example.audiobook.designsystem.pressable
import com.example.audiobook.feature.account.AccountDetailRoute

/** The profile card's tabs. */
private enum class ProfileTab(val title: String) { Timeline("Timeline"), Bookshelf("Bookshelf"), Notes("Notes"), Reviews("Reviews") }

/**
 * The signed-in user's profile: identity header, a "now listening" bar and a
 * card with Timeline, Bookshelf, Notes and Reviews tabs.
 */
@Composable
fun ProfileScreen() {
    val nav = LocalNavigator.current
    val repo = AppServices.repository
    val player = AppServices.player
    var tab by rememberSaveable { mutableStateOf(ProfileTab.Timeline) }
    val notes = remember { mutableStateListOf<ProfileNote>().apply { addAll(ProfileNote.samples()) } }
    var isAddingNote by remember { mutableStateOf(false) }
    var editingNote by remember { mutableStateOf<ProfileNote?>(null) }

    AppScreen(
        title = "Profile",
        titleStyle = TitleStyle.Inline,
        actions = {
            TextButton(onClick = { nav.push(AccountDetailRoute) }) {
                Text("Edit Profile", style = AppTheme.type.smMedium, color = AppTheme.colors.foreground)
            }
        },
    ) { padding ->
        Box(Modifier.fillMaxSize()) {
            LazyColumn(
                contentPadding = PaddingValues(
                    top = padding.calculateTopPadding(),
                    bottom = padding.calculateBottomPadding() + Spacing.xl + if (tab == ProfileTab.Notes) 60.dp else 0.dp,
                    start = Spacing.md,
                    end = Spacing.md,
                ),
                verticalArrangement = Arrangement.spacedBy(Spacing.md),
            ) {
                item { ProfileHeader(Modifier.appear()) }
                item {
                    val book = player.book ?: repo.book("book-oblomov") ?: repo.books.firstOrNull()
                    NowListeningBar(
                        modifier = Modifier
                            .appear(Motion.STAGGER)
                            .pressable { book?.let { nav.push(BookDetailRoute(it.id)) } },
                    )
                }
                item {
                    Column(
                        Modifier
                            .appear(Motion.STAGGER * 2)
                            .fillMaxWidth()
                            .background(AppTheme.colors.card, RoundedCornerShape(Radius.lg))
                            .border(0.5.dp, AppTheme.colors.border, RoundedCornerShape(Radius.lg))
                            .padding(Spacing.md),
                        verticalArrangement = Arrangement.spacedBy(Spacing.lg),
                    ) {
                        SegmentedPicker(
                            options = ProfileTab.entries.map { it.title },
                            selectedIndex = tab.ordinal,
                            onSelect = { tab = ProfileTab.entries[it] },
                            modifier = Modifier.fillMaxWidth(),
                        )
                        AnimatedContent(
                            targetState = tab,
                            transitionSpec = { fadeIn(tween(Motion.SMOOTH)) togetherWith fadeOut(tween(Motion.SMOOTH / 2)) },
                            label = "profile-tab",
                        ) { current ->
                            when (current) {
                                ProfileTab.Timeline -> ProfileTimeline()
                                ProfileTab.Bookshelf -> ProfileBookshelf()
                                ProfileTab.Notes -> ProfileNotes(
                                    notes = notes,
                                    onEdit = { editingNote = it },
                                )
                                ProfileTab.Reviews -> ProfileReviewsList()
                            }
                        }
                    }
                }
            }

            AnimatedVisibility(
                visible = tab == ProfileTab.Notes,
                enter = fadeIn() + slideInVertically { it / 2 },
                exit = fadeOut() + slideOutVertically { it / 2 },
                modifier = Modifier
                    .align(Alignment.BottomCenter)
                    .padding(bottom = padding.calculateBottomPadding() + Spacing.xs),
            ) {
                Row(
                    Modifier
                        .height(44.dp)
                        .pressable { isAddingNote = true }
                        .glass(CircleShape)
                        .padding(horizontal = Spacing.lg),
                    verticalAlignment = Alignment.CenterVertically,
                    horizontalArrangement = Arrangement.spacedBy(Spacing.xs),
                ) {
                    KitIcon("lucide-pen-line", size = 16.dp, tint = AppTheme.colors.foreground)
                    Text("Add Note", style = AppTheme.type.smMedium, color = AppTheme.colors.foreground)
                }
            }
        }
    }

    if (isAddingNote) {
        AddNoteSheet(editing = null, onSave = { notes.add(0, it) }, onDismiss = { isAddingNote = false })
    }
    editingNote?.let { note ->
        AddNoteSheet(
            editing = note,
            onSave = { updated ->
                val index = notes.indexOfFirst { it.id == updated.id }
                if (index >= 0) notes[index] = updated
            },
            onDismiss = { editingNote = null },
        )
    }
}

// region Header

@Composable
private fun ProfileHeader(modifier: Modifier = Modifier) {
    val user = AppServices.repository.user
    val colors = AppTheme.colors
    Column(
        modifier
            .fillMaxWidth()
            .padding(top = Spacing.xs),
        horizontalAlignment = Alignment.CenterHorizontally,
        verticalArrangement = Arrangement.spacedBy(Spacing.xs),
    ) {
        ProfileAvatar(symbol = user.avatarSymbol, image = user.avatarImage, size = 64.dp, showsOnlineDot = true)
        Column(horizontalAlignment = Alignment.CenterHorizontally, verticalArrangement = Arrangement.spacedBy(Spacing.xxs)) {
            Row(verticalAlignment = Alignment.CenterVertically, horizontalArrangement = Arrangement.spacedBy(Spacing.xxs)) {
                Text(user.name, style = AppTheme.type.lgMedium, color = colors.foreground)
                KitIcon("checkmark.seal.fill", size = 16.dp, tint = colors.foreground)
            }
            Text("Dostoevsky for depth, Gogol for grin.", style = AppTheme.type.xs, color = colors.foreground(0.9f))
            Row(horizontalArrangement = Arrangement.spacedBy(Spacing.sm)) {
                Row(verticalAlignment = Alignment.CenterVertically, horizontalArrangement = Arrangement.spacedBy(Spacing.xxs)) {
                    KitIcon("lucide-map-pin", size = 12.dp, tint = colors.foregroundMuted)
                    Text("Italy", style = AppTheme.type.xs, color = colors.foregroundMuted)
                }
                Row(verticalAlignment = Alignment.CenterVertically, horizontalArrangement = Arrangement.spacedBy(Spacing.xxs)) {
                    KitIcon("lucide-calendar", size = 12.dp, tint = colors.foregroundMuted)
                    Text("Joined July 2025", style = AppTheme.type.xs, color = colors.foregroundMuted)
                }
            }
        }
        Row(Modifier.padding(top = Spacing.xxs), horizontalArrangement = Arrangement.spacedBy(Spacing.xs)) {
            FollowChip(149, "Followers")
            FollowChip(311, "Following")
        }
    }
}

@Composable
private fun FollowChip(value: Int, label: String) {
    val colors = AppTheme.colors
    Row(
        Modifier
            .height(24.dp)
            .background(colors.card, CircleShape)
            .border(0.5.dp, colors.border, CircleShape)
            .padding(horizontal = Spacing.xs),
        verticalAlignment = Alignment.CenterVertically,
        horizontalArrangement = Arrangement.spacedBy(Spacing.xxs),
    ) {
        ProfileCountText(value, AppTheme.type.xsMedium, colors.foreground)
        Text(label, style = AppTheme.type.xsMedium, color = colors.foreground)
    }
}

@Composable
private fun NowListeningBar(modifier: Modifier = Modifier) {
    val repo = AppServices.repository
    val book = AppServices.player.book ?: repo.book("book-oblomov") ?: repo.books.firstOrNull()
    val author = book?.let { repo.author(it.authorId)?.name }.orEmpty()
    val tint = AppTheme.colors.foreground(0.7f)
    Row(
        modifier
            .fillMaxWidth()
            .height(32.dp)
            .background(AppTheme.colors.card, CircleShape)
            .border(0.5.dp, AppTheme.colors.border, CircleShape)
            .padding(horizontal = Spacing.md),
        verticalAlignment = Alignment.CenterVertically,
        horizontalArrangement = Arrangement.spacedBy(Spacing.xs),
    ) {
        KitIcon("lucide-headphones", size = 12.dp, tint = tint)
        Text(
            "Now Listening: “${book?.title.orEmpty()}” by $author",
            style = AppTheme.type.xs,
            color = tint,
            maxLines = 1,
            overflow = TextOverflow.Ellipsis,
            modifier = Modifier.weight(1f),
        )
        KitIcon("lucide-chevron-right", size = 14.dp, tint = tint)
    }
}

// endregion

// region Timeline

/** The user's activity feed: a finished-book post, a photo post and an achievement. */
@Composable
private fun ProfileTimeline() {
    val nav = LocalNavigator.current
    val context = LocalContext.current
    val hidden = remember { mutableStateListOf<Int>() }
    val bold = SpanStyle(fontWeight = FontWeight.SemiBold)
    val posts = listOf(
        TimelinePost(
            time = "15:24", liked = true,
            text = buildAnnotatedString {
                append("Finished reading "); withStyle(bold) { append("War and Peace") }
                append(" by "); withStyle(bold) { append("Leo Tolstoy") }; append(".")
            },
            shareText = "Finished reading War and Peace by Leo Tolstoy.",
        ),
        TimelinePost(
            time = "Yesterday", liked = false,
            text = buildAnnotatedString { append("Halfway through 1984 and I’m both hooked and uncomfortable… in a good way. 😅") },
            shareText = "Halfway through 1984 and I’m both hooked and uncomfortable… in a good way.",
            commentBookId = "book-1984",
            media = {
                KitImage(
                    "profile-post-photo",
                    Modifier
                        .padding(top = Spacing.xs)
                        .fillMaxWidth()
                        .height(339.dp)
                        .clip(RoundedCornerShape(Radius.md)),
                )
            },
        ),
        TimelinePost(
            time = "Jul 27", liked = true, text = null,
            shareText = "Achieved the Night Owl milestone for staying up late with a book.",
            media = {
                Row(
                    Modifier
                        .fillMaxWidth()
                        .background(AppTheme.colors.cardInner, RoundedCornerShape(Radius.md))
                        .padding(Spacing.xs),
                    verticalAlignment = Alignment.CenterVertically,
                    horizontalArrangement = Arrangement.spacedBy(Spacing.xs),
                ) {
                    BadgeArt(ProfileBadge.nightOwl, size = 72.dp)
                    Text(
                        "“Achieved the Night Owl milestone for staying up late with a book.”",
                        style = AppTheme.type.sm,
                        color = AppTheme.colors.foreground(0.7f),
                        modifier = Modifier.weight(1f),
                    )
                }
            },
        ),
    )
    val visible = posts.withIndex().filter { it.index !in hidden }
    Column {
        visible.forEachIndexed { position, (index, post) ->
            if (position > 0) {
                Box(
                    Modifier
                        .padding(start = 44.dp, top = Spacing.md, bottom = Spacing.md)
                        .fillMaxWidth()
                        .height(0.5.dp)
                        .background(AppTheme.colors.border),
                )
            }
            TimelineActivity(
                post = post,
                onHide = { hidden.add(index) },
                onShare = { shareText(context, post.shareText) },
                onComment = post.commentBookId?.let { id -> { nav.push(ReviewsRoute(id)) } },
            )
        }
    }
}

private class TimelinePost(
    val time: String,
    val liked: Boolean,
    val text: androidx.compose.ui.text.AnnotatedString?,
    val shareText: String,
    val commentBookId: String? = null,
    val media: (@Composable () -> Unit)? = null,
)

@Composable
private fun TimelineActivity(
    post: TimelinePost,
    onHide: () -> Unit,
    onShare: () -> Unit,
    onComment: (() -> Unit)?,
) {
    val user = AppServices.repository.user
    val colors = AppTheme.colors
    var liked by remember { mutableStateOf(post.liked) }
    var bookmarked by remember { mutableStateOf(false) }
    var menu by remember { mutableStateOf(false) }
    Row(horizontalArrangement = Arrangement.spacedBy(Spacing.sm)) {
        Avatar(image = user.avatarImage, symbol = user.avatarSymbol, size = 28.dp)
        Column(Modifier.weight(1f), verticalArrangement = Arrangement.spacedBy(Spacing.xs)) {
            Row(verticalAlignment = Alignment.CenterVertically, horizontalArrangement = Arrangement.spacedBy(Spacing.xs)) {
                Text(user.name, style = AppTheme.type.xsMedium, color = colors.foreground(0.9f), modifier = Modifier.weight(1f))
                Text(post.time, style = AppTheme.type.xs, color = colors.foregroundMuted)
                Box {
                    KitIcon("lucide-ellipsis", size = 14.dp, tint = colors.foreground(0.7f), modifier = Modifier.pressable { menu = true })
                    DropdownMenu(expanded = menu, onDismissRequest = { menu = false }, containerColor = colors.elevated) {
                        DropdownMenuItem(
                            text = { Text("Share", style = AppTheme.type.base) },
                            leadingIcon = { KitIcon("square.and.arrow.up", size = 18.dp) },
                            onClick = { menu = false; onShare() },
                        )
                        DropdownMenuItem(
                            text = { Text("Hide", style = AppTheme.type.base) },
                            leadingIcon = { KitIcon("eye", size = 18.dp) },
                            onClick = { menu = false; onHide() },
                        )
                    }
                }
            }
            post.text?.let { Text(it, style = AppTheme.type.base, color = colors.foreground(0.9f)) }
            post.media?.invoke()
            ProfileActionsRow(
                comments = 3,
                likes = 18 - (if (post.liked) 1 else 0) + (if (liked) 1 else 0),
                isLiked = liked,
                bookmarks = 2 + if (bookmarked) 1 else 0,
                isBookmarked = bookmarked,
                onComment = onComment,
                onLike = { liked = !liked },
                onBookmark = { bookmarked = !bookmarked },
                onShare = onShare,
                modifier = Modifier.padding(top = Spacing.xxs),
            )
        }
    }
}

/** Comment, like, bookmark and share counters under a post or review. */
@Composable
internal fun ProfileActionsRow(
    comments: Int,
    likes: Int,
    isLiked: Boolean,
    bookmarks: Int,
    isBookmarked: Boolean,
    onComment: (() -> Unit)?,
    onLike: () -> Unit,
    onBookmark: () -> Unit,
    onShare: () -> Unit,
    modifier: Modifier = Modifier,
) {
    val tint = AppTheme.colors.foreground(0.7f)
    Row(modifier.fillMaxWidth(), verticalAlignment = Alignment.CenterVertically) {
        ActionItem(Modifier.weight(1f), "$comments", onComment) {
            KitIcon("lucide-message-circle", size = 16.dp, tint = tint)
        }
        ActionItem(Modifier.weight(1f), "$likes", onLike) {
            if (isLiked) {
                KitIcon("heart.fill", size = 15.dp, tint = p3(0.88f, 0.12f, 0.32f))
            } else {
                KitIcon("lucide-heart", size = 16.dp, tint = tint)
            }
        }
        ActionItem(Modifier.weight(1f), "$bookmarks", onBookmark) {
            KitIcon(if (isBookmarked) "bookmark.fill" else "lucide-bookmark", size = 16.dp, tint = if (isBookmarked) AppTheme.colors.foreground else tint)
        }
        KitIcon("icon-share-small", size = 16.dp, tint = tint, modifier = Modifier.pressable(onClick = onShare))
    }
}

@Composable
private fun ActionItem(modifier: Modifier, count: String, onClick: (() -> Unit)?, icon: @Composable () -> Unit) {
    Box(modifier) {
        Row(
            if (onClick != null) Modifier.pressable(onClick = onClick) else Modifier,
            verticalAlignment = Alignment.CenterVertically,
            horizontalArrangement = Arrangement.spacedBy(Spacing.xxs),
        ) {
            icon()
            Text(count, style = AppTheme.type.xs, color = AppTheme.colors.foreground(0.7f))
        }
    }
}

// endregion

/** Hairline divider inset from the leading edge. */
@Composable
internal fun InsetDivider(start: Dp) {
    Box(
        Modifier
            .padding(start = start)
            .fillMaxWidth()
            .height(0.5.dp)
            .background(AppTheme.colors.border),
    )
}

