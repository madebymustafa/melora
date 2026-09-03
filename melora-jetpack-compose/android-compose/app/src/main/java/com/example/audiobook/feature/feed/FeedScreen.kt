package com.example.audiobook.feature.feed

import androidx.compose.foundation.background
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
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.heightIn
import androidx.compose.foundation.layout.offset
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.itemsIndexed
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.material3.DropdownMenu
import androidx.compose.material3.ExperimentalMaterial3Api
import androidx.compose.material3.Text
import androidx.compose.material3.pulltorefresh.PullToRefreshBox
import androidx.compose.material3.pulltorefresh.PullToRefreshDefaults
import androidx.compose.material3.pulltorefresh.rememberPullToRefreshState
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateMapOf
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.rememberCoroutineScope
import androidx.compose.runtime.saveable.rememberSaveable
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.drawBehind
import androidx.compose.ui.graphics.Path
import androidx.compose.ui.graphics.drawscope.Stroke
import androidx.compose.ui.layout.onPlaced
import androidx.compose.ui.layout.positionInParent
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.platform.LocalDensity
import androidx.compose.ui.platform.LocalLayoutDirection
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.unit.Dp
import androidx.compose.ui.unit.dp
import com.example.audiobook.app.LocalNavigator
import com.example.audiobook.app.MessagesRoute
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
import com.example.audiobook.feature.notifications.NotificationsScreen
import kotlinx.coroutines.delay
import kotlinx.coroutines.launch
import kotlinx.serialization.builtins.ListSerializer

/** Spacing between timeline rows. */
internal val RowSpacing = Spacing.md + Spacing.xxs

private val postsSaver = jsonSaver(ListSerializer(FeedPost.serializer()))
private val commentsSaver = jsonSaver(ListSerializer(FeedComment.serializer()))
private val postSaver = jsonSaver(FeedPost.serializer())

/** Post detail with its comment thread. */
data class PostDetailRoute(val post: FeedPost) : Screen {
    @Composable override fun Content() = PostDetailScreen(post)
}

private data object FeedNotificationsRoute : Screen {
    @Composable override fun Content() = NotificationsScreen()
}

/**
 * Feed tab root: a timeline of posts with a floating compose button.
 *
 * @param startEmpty Shows the empty state first; pull to refresh loads posts.
 */
@Composable
fun FeedScreen(startEmpty: Boolean = false) {
    val nav = LocalNavigator.current
    var posts by rememberSaveable(stateSaver = postsSaver) {
        mutableStateOf(if (startEmpty) emptyList() else FeedMock.posts())
    }
    var isComposing by rememberSaveable { mutableStateOf(false) }

    AppScreen(
        title = "Feed",
        titleStyle = TitleStyle.Inline,
        actions = {
            ToolbarIcon("envelope", "Messages") { nav.push(MessagesRoute) }
            Box {
                ToolbarIcon("bell", "Notifications") { nav.push(FeedNotificationsRoute) }
                Box(
                    Modifier
                        .align(Alignment.TopEnd)
                        .offset(x = (-12).dp, y = 12.dp)
                        .size(4.dp)
                        .background(AppTheme.colors.destructive, CircleShape),
                )
            }
        },
    ) { padding ->
        Box(Modifier.fillMaxSize()) {
            RefreshableList(
                padding = padding,
                onRefresh = {
                    delay(1000)
                    if (posts.isEmpty()) posts = FeedMock.posts()
                },
            ) {
                if (posts.isEmpty()) {
                    item { EmptyState() }
                }
                itemsIndexed(posts, key = { _, post -> post.id }) { index, post ->
                    Column(
                        Modifier
                            .animateItem()
                            .appear(minOf(index, 5) * Motion.STAGGER),
                        verticalArrangement = Arrangement.spacedBy(RowSpacing),
                    ) {
                        FeedPostRow(
                            post = post,
                            onChange = { updated -> posts = posts.map { if (it.id == updated.id) updated else it } },
                            onMute = { posts = posts.filter { it.author.id != post.author.id } },
                            onReport = { posts = posts.filter { it.id != post.id } },
                        )
                        if (index < posts.lastIndex) InsetDivider(48.dp)
                    }
                }
            }
            FeedComposeButton(
                Modifier
                    .align(Alignment.BottomEnd)
                    .padding(end = Spacing.md, bottom = padding.calculateBottomPadding()),
            ) { isComposing = true }
        }
    }

    if (isComposing) {
        NewPostSheet(
            onDismiss = { isComposing = false },
            onPost = { post -> posts = listOf(post) + posts },
        )
    }
}

@Composable
private fun EmptyState() {
    Column(
        Modifier
            .fillMaxWidth()
            .padding(horizontal = Spacing.lg)
            .padding(top = 160.dp),
        horizontalAlignment = Alignment.CenterHorizontally,
        verticalArrangement = Arrangement.spacedBy(Spacing.xs),
    ) {
        Text(
            "Nothing here yet", style = AppTheme.type.lgMedium, color = AppTheme.colors.foreground,
            modifier = Modifier.appear(),
        )
        Text(
            "Pull down to see what readers are saying.",
            style = AppTheme.type.base,
            color = AppTheme.colors.foregroundMuted,
            textAlign = TextAlign.Center,
            modifier = Modifier.appear(Motion.STAGGER),
        )
    }
}

/** Hairline separator inset from the leading edge. */
@Composable
internal fun InsetDivider(start: Dp, modifier: Modifier = Modifier) {
    Box(
        modifier
            .padding(start = start)
            .fillMaxWidth()
            .height(0.5.dp)
            .background(AppTheme.colors.border),
    )
}

/** Hairline separator inset to align with the text column. */
@Composable
internal fun FeedDivider() = InsetDivider(44.dp)

/**
 * A pull-to-refresh list with the timeline margins. The refresh indicator
 * sits below the top bar.
 */
@OptIn(ExperimentalMaterial3Api::class)
@Composable
internal fun RefreshableList(
    padding: PaddingValues,
    onRefresh: suspend () -> Unit,
    bottomExtra: Dp = 64.dp,
    spacing: Dp = RowSpacing,
    content: androidx.compose.foundation.lazy.LazyListScope.() -> Unit,
) {
    val scope = rememberCoroutineScope()
    val state = rememberPullToRefreshState()
    var refreshing by remember { mutableStateOf(false) }
    val dir = LocalLayoutDirection.current
    PullToRefreshBox(
        isRefreshing = refreshing,
        onRefresh = {
            scope.launch {
                refreshing = true
                onRefresh()
                refreshing = false
            }
        },
        state = state,
        modifier = Modifier.fillMaxSize(),
        indicator = {
            PullToRefreshDefaults.Indicator(
                state = state,
                isRefreshing = refreshing,
                modifier = Modifier
                    .align(Alignment.TopCenter)
                    .padding(top = padding.calculateTopPadding()),
                containerColor = AppTheme.colors.elevated,
                color = AppTheme.colors.foreground,
            )
        },
    ) {
        LazyColumn(
            modifier = Modifier.fillMaxSize(),
            contentPadding = PaddingValues(
                start = padding.calculateStartPadding(dir) + Spacing.md,
                end = padding.calculateEndPadding(dir) + Spacing.md,
                top = padding.calculateTopPadding() + Spacing.sm,
                bottom = padding.calculateBottomPadding() + bottomExtra,
            ),
            verticalArrangement = Arrangement.spacedBy(spacing),
            content = content,
        )
    }
}

// region Post detail

/** A post with its comment thread. */
@Composable
internal fun PostDetailScreen(initial: FeedPost) {
    var post by rememberSaveable(stateSaver = postSaver) { mutableStateOf(initial) }
    var comments by rememberSaveable(stateSaver = commentsSaver) { mutableStateOf(FeedMock.comments()) }
    var isComposing by rememberSaveable { mutableStateOf(false) }

    AppScreen(title = "Post", titleStyle = TitleStyle.Inline) { padding ->
        Box(Modifier.fillMaxSize()) {
            RefreshableList(padding = padding, onRefresh = { delay(1000) }) {
                item(key = "post") {
                    FeedPostRow(post = post, onChange = { post = it }, isDetail = true, modifier = Modifier.appear())
                }
                item(key = "divider") { FeedDivider() }
                comments.forEach { comment ->
                    item(key = comment.id) {
                        CommentThread(
                            comment = comment,
                            onChange = { updated -> comments = comments.replacing(updated) },
                            onReply = { isComposing = true },
                            modifier = Modifier.animateItem().appear(Motion.STAGGER),
                        )
                    }
                }
            }
            FeedComposeButton(
                Modifier
                    .align(Alignment.BottomEnd)
                    .padding(end = Spacing.md, bottom = padding.calculateBottomPadding()),
            ) { isComposing = true }
        }
    }

    if (isComposing) {
        NewPostSheet(
            onDismiss = { isComposing = false },
            onPost = { reply ->
                comments = comments + FeedComment(author = FeedMock.me, text = reply.commentText(), commentCount = 0)
                post = post.copy(comments = post.comments + 1)
            },
        )
    }
}

/** Text used when a composed post is added as a comment. */
private fun FeedPost.commentText(): String = text.ifEmpty {
    when (val attachment = attachment) {
        is FeedAttachment.Book ->
            com.example.audiobook.core.AppServices.repository.book(attachment.bookId)?.let { "Listening to ${it.title}" }.orEmpty()
        is FeedAttachment.Image, is FeedAttachment.Photo -> "Shared a photo"
        else -> ""
    }
}

private fun List<FeedComment>.replacing(updated: FeedComment): List<FeedComment> =
    map { if (it.id == updated.id) updated else it.copy(replies = it.replies.replacing(updated)) }

/** A top-level comment followed by its replies, joined by curved connector lines. */
@Composable
private fun CommentThread(
    comment: FeedComment,
    onChange: (FeedComment) -> Unit,
    onReply: () -> Unit,
    modifier: Modifier = Modifier,
) {
    val replyMidYs = remember { mutableStateMapOf<String, Float>() }
    val density = LocalDensity.current
    val line = AppTheme.colors.border
    Column(
        modifier
            .fillMaxWidth()
            .drawBehind {
                val ends = comment.replies.mapNotNull { replyMidYs[it.id] }.sorted()
                val last = ends.lastOrNull() ?: return@drawBehind
                val x = 16.dp.toPx()
                val radius = 14.dp.toPx()
                val reach = 36.dp.toPx()
                val path = Path().apply {
                    moveTo(x, 36.dp.toPx())
                    lineTo(x, last - radius)
                    for (y in ends) {
                        moveTo(x, y - radius)
                        quadraticTo(x, y, x + radius, y)
                        lineTo(reach, y)
                    }
                }
                drawPath(path, line, style = Stroke(width = 1.dp.toPx()))
            },
        verticalArrangement = Arrangement.spacedBy(RowSpacing),
    ) {
        CommentRow(comment, onChange, onReply)
        comment.replies.forEach { reply ->
            FeedDivider()
            CommentRow(
                reply, onChange, onReply,
                Modifier
                    .onPlaced { replyMidYs[reply.id] = it.positionInParent().y + with(density) { 16.dp.toPx() } }
                    .padding(start = 40.dp),
            )
        }
        FeedDivider()
    }
}

@Composable
private fun CommentRow(
    comment: FeedComment,
    onChange: (FeedComment) -> Unit,
    onReply: () -> Unit,
    modifier: Modifier = Modifier,
) {
    val nav = LocalNavigator.current
    val context = LocalContext.current
    val colors = AppTheme.colors
    Row(modifier.fillMaxWidth(), horizontalArrangement = Arrangement.spacedBy(Spacing.sm)) {
        ProfileAvatar(
            comment.author.avatarSymbol, comment.author.avatarImage, 32.dp,
            Modifier.pressable { nav.push(PublicProfileRoute(comment.author)) },
        )
        Column(Modifier.weight(1f), verticalArrangement = Arrangement.spacedBy(Spacing.xs)) {
            Row(
                Modifier.fillMaxWidth().heightIn(min = 20.dp),
                horizontalArrangement = Arrangement.spacedBy(Spacing.xxs),
                verticalAlignment = Alignment.CenterVertically,
            ) {
                Text(comment.author.name, style = AppTheme.type.baseMedium, color = colors.foreground)
                if (comment.author.isVerified) FeedVerifiedBadge()
                Spacer(Modifier.weight(1f))
                var menu by remember { mutableStateOf(false) }
                Box {
                    Box(Modifier.size(24.dp).pressable { menu = true }, contentAlignment = Alignment.Center) {
                        KitIcon("ellipsis", size = 14.dp, tint = colors.foreground(0.7f))
                    }
                    DropdownMenu(expanded = menu, onDismissRequest = { menu = false }) {
                        MenuItem("Copy text", "doc.on.doc") { menu = false; copyToClipboard(context, comment.text) }
                        MenuItem("Report", "flag", destructive = true) {
                            menu = false
                            toast(context, "Thanks for letting us know.")
                        }
                    }
                }
            }
            Text(comment.text, style = AppTheme.type.sm, color = colors.foreground(0.7f), modifier = Modifier.fillMaxWidth())
            Row(Modifier.fillMaxWidth(), verticalAlignment = Alignment.CenterVertically) {
                Box(Modifier.weight(1f)) {
                    FeedCountLabel("bubble.left", comment.commentCount, Modifier.pressable(onClick = onReply))
                }
                Box(Modifier.weight(1f)) {
                    FeedCountButton(
                        symbol = "heart", activeSymbol = "heart.fill", count = comment.likes,
                        isActive = comment.isLiked, activeColor = colors.destructive, bursts = true,
                    ) { onChange(comment.toggledLike()) }
                }
                Box(Modifier.weight(1f)) {
                    FeedCountButton(
                        symbol = "bookmark", activeSymbol = "bookmark.fill", count = comment.saves,
                        isActive = comment.isSaved,
                    ) { onChange(comment.toggledSave()) }
                }
            }
        }
    }
}

// endregion
