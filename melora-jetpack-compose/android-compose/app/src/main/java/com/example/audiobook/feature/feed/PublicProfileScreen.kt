package com.example.audiobook.feature.feed

import androidx.compose.animation.Crossfade
import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material3.DropdownMenu
import androidx.compose.material3.HorizontalDivider
import androidx.compose.material3.IconButton
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.saveable.rememberSaveable
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.rotate
import androidx.compose.ui.hapticfeedback.HapticFeedbackType
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.platform.LocalHapticFeedback
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.unit.dp
import com.example.audiobook.app.BookRoute
import com.example.audiobook.app.LocalNavigator
import com.example.audiobook.app.ReviewsRoute
import com.example.audiobook.app.Screen
import com.example.audiobook.core.AppServices
import com.example.audiobook.core.Book
import com.example.audiobook.designsystem.AppTheme
import com.example.audiobook.designsystem.KitIcon
import com.example.audiobook.designsystem.Motion
import com.example.audiobook.designsystem.Radius
import com.example.audiobook.designsystem.Spacing
import com.example.audiobook.designsystem.appear
import com.example.audiobook.designsystem.components.AppScreen
import com.example.audiobook.designsystem.components.BookCover
import com.example.audiobook.designsystem.components.RatingLabel
import com.example.audiobook.designsystem.components.TitleStyle
import com.example.audiobook.designsystem.pressable
import com.example.audiobook.feature.listentogether.ListenTogetherRoute
import kotlinx.coroutines.delay
import kotlinx.serialization.builtins.ListSerializer

/** Another reader's profile. */
data class PublicProfileRoute(val user: FeedUser) : Screen {
    @Composable override fun Content() = PublicProfileScreen(user)
}

private enum class ProfileTab { Timeline, Bookshelf, Reviews }

private val profilePostsSaver = jsonSaver(ListSerializer(FeedPost.serializer()))

/**
 * Another reader's profile: header, follow button and timeline / bookshelf / reviews.
 *
 * @param onListenTogether Overrides the "Listen Together" action (defaults to
 *   presenting a listening session with this user).
 */
@Composable
internal fun PublicProfileScreen(user: FeedUser, onListenTogether: (() -> Unit)? = null) {
    val nav = LocalNavigator.current
    val context = LocalContext.current
    val repo = AppServices.repository
    val haptics = LocalHapticFeedback.current
    var tab by rememberSaveable { mutableStateOf(ProfileTab.Timeline) }
    var isFollowing by rememberSaveable { mutableStateOf(false) }
    var posts by rememberSaveable(stateSaver = profilePostsSaver) { mutableStateOf(initialPosts(user)) }
    val firstName = user.name.substringBefore(' ').ifEmpty { "Anna" }

    AppScreen(
        title = user.name,
        titleStyle = TitleStyle.None,
        actions = {
            var menu by remember { mutableStateOf(false) }
            Box {
                IconButton(onClick = { menu = true }) {
                    KitIcon(
                        "ellipsis", size = 14.dp, tint = AppTheme.colors.foreground,
                        modifier = Modifier.rotate(90f),
                    )
                }
                DropdownMenu(expanded = menu, onDismissRequest = { menu = false }) {
                    MenuItem("Share profile", "square.and.arrow.up") {
                        menu = false
                        shareText(context, "${user.name} (${user.handle})")
                    }
                    MenuItem("Copy handle", "doc.on.doc") {
                        menu = false
                        copyToClipboard(context, user.handle)
                    }
                }
            }
            Row(
                Modifier
                    .padding(end = Spacing.xs)
                    .height(34.dp)
                    .pressable {
                        isFollowing = !isFollowing
                        haptics.performHapticFeedback(HapticFeedbackType.Confirm)
                    }
                    .background(AppTheme.colors.primary, CircleShape)
                    .padding(horizontal = Spacing.md),
                horizontalArrangement = Arrangement.spacedBy(Spacing.xs),
                verticalAlignment = Alignment.CenterVertically,
            ) {
                KitIcon(if (isFollowing) "checkmark" else "plus", size = 14.dp, tint = AppTheme.colors.primaryForeground)
                Text(
                    if (isFollowing) "Following" else "Follow",
                    style = AppTheme.type.smMedium, color = AppTheme.colors.primaryForeground,
                )
            }
        },
    ) { padding ->
        RefreshableList(padding = padding, onRefresh = { delay(1000) }, bottomExtra = Spacing.xl, spacing = Spacing.lg) {
            item(key = "header") { Header(user, isFollowing) }
            val book = user.nowListeningBookId?.let(repo::book)
            if (book != null) {
                item(key = "now") { NowListening(book) { nav.push(BookRoute(book.id)) } }
            }
            item(key = "listen") {
                Box(Modifier.fillMaxWidth().appear(Motion.STAGGER * 5), contentAlignment = Alignment.Center) {
                    ListenTogetherButton {
                        onListenTogether?.invoke() ?: nav.present(ListenTogetherRoute(firstName))
                    }
                }
            }
            item(key = "panel") {
                Column(
                    Modifier
                        .appear(Motion.STAGGER * 6)
                        .fillMaxWidth()
                        .background(AppTheme.colors.elevated, RoundedCornerShape(Radius.xl))
                        .border(0.5.dp, AppTheme.colors.border, RoundedCornerShape(Radius.xl))
                        .padding(Spacing.md),
                    verticalArrangement = Arrangement.spacedBy(Spacing.lg),
                ) {
                    FeedSegmented(
                        ProfileTab.entries,
                        {
                            when (it) {
                                ProfileTab.Timeline -> "Timeline"
                                ProfileTab.Bookshelf -> "Bookshelf (${user.bookshelfCount})"
                                ProfileTab.Reviews -> "Reviews"
                            }
                        },
                        tab,
                    ) { tab = it }
                    Crossfade(tab, label = "profileTab") { current ->
                        when (current) {
                            ProfileTab.Timeline -> Column(verticalArrangement = Arrangement.spacedBy(RowSpacing)) {
                                posts.forEach { post ->
                                    FeedPostRow(
                                        post = post,
                                        onChange = { updated -> posts = posts.map { if (it.id == updated.id) updated else it } },
                                        avatarSize = 28.dp,
                                        onReport = { posts = posts.filter { it.id != post.id } },
                                    )
                                    if (post.id != posts.last().id) InsetDivider(44.dp)
                                }
                            }
                            ProfileTab.Bookshelf -> Bookshelf(repo.books) { nav.push(BookRoute(it)) }
                            ProfileTab.Reviews -> Reviews { nav.push(ReviewsRoute(it)) }
                        }
                    }
                }
            }
        }
    }
}

private fun initialPosts(user: FeedUser): List<FeedPost> {
    val own = FeedMock.posts().filter { it.author.id == user.id }
    val source = own.ifEmpty {
        FeedMock.posts().take(3).map { it.copy(author = user, isSaved = false) }
    }
    // Timeline rows use the profile portrait and hide the verified badge, as in the design.
    val author = user.copy(avatarImage = user.profileImage ?: user.avatarImage, showsBadgeOnPosts = false)
    return source.map { it.copy(author = author) }
}

@Composable
private fun Header(user: FeedUser, isFollowing: Boolean) {
    val colors = AppTheme.colors
    Column(
        Modifier.fillMaxWidth(),
        horizontalAlignment = Alignment.CenterHorizontally,
        verticalArrangement = Arrangement.spacedBy(Spacing.xs),
    ) {
        ProfileAvatar(
            user.avatarSymbol, user.profileImage ?: user.avatarImage, 64.dp,
            Modifier.appear(), showsOnlineDot = true,
        )
        Column(
            Modifier.appear(Motion.STAGGER),
            horizontalAlignment = Alignment.CenterHorizontally,
            verticalArrangement = Arrangement.spacedBy(Spacing.xxs),
        ) {
            Row(horizontalArrangement = Arrangement.spacedBy(Spacing.xxs), verticalAlignment = Alignment.CenterVertically) {
                Text(user.name, style = AppTheme.type.xlSemibold, color = colors.foreground)
                if (user.isVerified) FeedVerifiedBadge()
            }
            Text(user.bio, style = AppTheme.type.sm, color = colors.foreground(0.7f), textAlign = TextAlign.Center)
            Row(horizontalArrangement = Arrangement.spacedBy(Spacing.sm)) {
                Detail("icon-map-pin", user.location)
                Detail("icon-calendar", "Joined ${user.joined}")
            }
        }
        Row(Modifier.appear(Motion.STAGGER * 2), horizontalArrangement = Arrangement.spacedBy(Spacing.xs)) {
            Tag(user.followers + if (isFollowing) 1 else 0, "Followers")
            Tag(user.following, "Following")
        }
    }
}

@Composable
private fun Detail(icon: String, text: String) {
    Row(horizontalArrangement = Arrangement.spacedBy(Spacing.xxs), verticalAlignment = Alignment.CenterVertically) {
        KitIcon(icon, size = 12.dp, tint = AppTheme.colors.foreground(0.7f))
        Text(text, style = AppTheme.type.xs, color = AppTheme.colors.foreground(0.7f))
    }
}

@Composable
private fun Tag(value: Int, title: String) {
    Row(
        Modifier
            .height(24.dp)
            .border(0.5.dp, AppTheme.colors.border, CircleShape)
            .padding(horizontal = Spacing.xs),
        horizontalArrangement = Arrangement.spacedBy(Spacing.xxs),
        verticalAlignment = Alignment.CenterVertically,
    ) {
        Text("$value", style = AppTheme.type.xs, color = AppTheme.colors.foreground(0.7f))
        Text(title, style = AppTheme.type.xs, color = AppTheme.colors.foreground)
    }
}

@Composable
private fun NowListening(book: Book, onClick: () -> Unit) {
    val colors = AppTheme.colors
    val author = AppServices.repository.author(book.authorId)?.name.orEmpty()
    Row(
        Modifier
            .appear(Motion.STAGGER * 3)
            .fillMaxWidth()
            .height(32.dp)
            .pressable(onClick = onClick)
            .background(colors.card, CircleShape)
            .border(0.5.dp, colors.border, CircleShape)
            .padding(horizontal = Spacing.md),
        horizontalArrangement = Arrangement.spacedBy(Spacing.xs),
        verticalAlignment = Alignment.CenterVertically,
    ) {
        KitIcon("headphones", size = 12.dp, tint = colors.foreground(0.7f))
        Text(
            "Now Listening: “${book.title}” by $author",
            style = AppTheme.type.xs, color = colors.foreground(0.7f),
            maxLines = 1, overflow = TextOverflow.Ellipsis, modifier = Modifier.weight(1f),
        )
        KitIcon("chevron.right", size = 14.dp, tint = colors.foreground(0.7f))
    }
}

/** "Listen Together" call to action. */
@Composable
private fun ListenTogetherButton(onClick: () -> Unit) {
    Row(
        Modifier
            .height(34.dp)
            .pressable(onClick = onClick)
            .background(AppTheme.colors.primary, CircleShape)
            .padding(horizontal = Spacing.md),
        horizontalArrangement = Arrangement.spacedBy(Spacing.xs),
        verticalAlignment = Alignment.CenterVertically,
    ) {
        KitIcon("icon-users", size = 14.dp, tint = AppTheme.colors.primaryForeground)
        Text("Listen Together", style = AppTheme.type.smMedium, color = AppTheme.colors.primaryForeground)
    }
}

@Composable
private fun Bookshelf(books: List<Book>, onOpen: (String) -> Unit) {
    Column(verticalArrangement = Arrangement.spacedBy(Spacing.sm)) {
        books.chunked(3).forEach { row ->
            Row(horizontalArrangement = Arrangement.spacedBy(Spacing.sm)) {
                row.forEach { book ->
                    Box(Modifier.weight(1f).pressable { onOpen(book.id) }) { BookCover(book) }
                }
                repeat(3 - row.size) { Spacer(Modifier.weight(1f)) }
            }
        }
    }
}

@Composable
private fun Reviews(onOpen: (String) -> Unit) {
    val repo = AppServices.repository
    val colors = AppTheme.colors
    Column {
        repo.reviews.take(4).forEach { review ->
            Column(
                Modifier
                    .fillMaxWidth()
                    .pressable { onOpen(review.bookId) }
                    .padding(Spacing.md),
                verticalArrangement = Arrangement.spacedBy(Spacing.xs),
            ) {
                repo.book(review.bookId)?.let {
                    Text(it.title, style = AppTheme.type.baseMedium, color = colors.foreground)
                }
                RatingLabel(review.rating.toDouble(), review.likes)
                Text(
                    review.text, style = AppTheme.type.base, color = colors.foreground(0.75f),
                    maxLines = 3, overflow = TextOverflow.Ellipsis,
                )
            }
            HorizontalDivider(thickness = 0.5.dp, color = colors.border)
        }
    }
}
