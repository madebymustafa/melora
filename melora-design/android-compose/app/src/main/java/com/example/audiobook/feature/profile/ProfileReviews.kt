package com.example.audiobook.feature.profile

import androidx.compose.foundation.background
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.IntrinsicSize
import androidx.compose.foundation.layout.PaddingValues
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxHeight
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.itemsIndexed
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.mutableStateListOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.snapshots.SnapshotStateList
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.hapticfeedback.HapticFeedbackType
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.platform.LocalHapticFeedback
import androidx.compose.ui.unit.dp
import com.example.audiobook.app.BookRoute
import com.example.audiobook.app.LocalNavigator
import com.example.audiobook.app.ReviewsRoute
import com.example.audiobook.core.AppServices
import com.example.audiobook.core.Book
import com.example.audiobook.core.Review
import com.example.audiobook.designsystem.AppTheme
import com.example.audiobook.designsystem.KitIcon
import com.example.audiobook.designsystem.Spacing
import com.example.audiobook.designsystem.components.AppScreen
import com.example.audiobook.designsystem.components.KitImage
import com.example.audiobook.designsystem.components.TitleStyle
import com.example.audiobook.designsystem.pressable

/** The user's reviews: one per book, so the list spans different titles. */
private fun reviewEntries(): List<Pair<Review, Book>> {
    val repo = AppServices.repository
    val seen = HashSet<String>()
    return repo.reviews.filter { seen.add(it.bookId) }.take(6).mapNotNull { review ->
        repo.book(review.bookId)?.let { review to it }
    }
}

/** The reviews the user has written, with local like toggles (the profile's Reviews tab). */
@Composable
internal fun ProfileReviewsList() {
    val entries = remember { reviewEntries() }
    val liked = remember { mutableStateListOf<String>() }
    val bookmarked = remember { mutableStateListOf<String>() }
    if (entries.isEmpty()) {
        EmptyReviews()
        return
    }
    Column {
        entries.forEachIndexed { index, (review, book) ->
            ProfileReviewRow(review, book, liked, bookmarked)
            if (index < entries.lastIndex) InsetDivider(44.dp)
        }
    }
}

/** "My Reviews" opened from Account: the list in its own scrolling page. */
@Composable
fun ProfileReviewsScreen() {
    val entries = remember { reviewEntries() }
    val liked = remember { mutableStateListOf<String>() }
    val bookmarked = remember { mutableStateListOf<String>() }
    AppScreen(title = "My Reviews", titleStyle = TitleStyle.Inline) { padding ->
        if (entries.isEmpty()) {
            Box(
                Modifier
                    .fillMaxSize()
                    .padding(padding),
                contentAlignment = Alignment.Center,
            ) { EmptyReviews() }
        } else {
            LazyColumn(
                Modifier.fillMaxSize(),
                contentPadding = PaddingValues(
                    top = padding.calculateTopPadding(),
                    bottom = padding.calculateBottomPadding() + Spacing.xl,
                    start = Spacing.md,
                    end = Spacing.md,
                ),
            ) {
                itemsIndexed(entries, key = { _, e -> e.first.id }) { index, (review, book) ->
                    Column {
                        ProfileReviewRow(review, book, liked, bookmarked)
                        if (index < entries.lastIndex) InsetDivider(44.dp)
                    }
                }
            }
        }
    }
}

@Composable
private fun EmptyReviews() {
    Column(
        Modifier
            .fillMaxWidth()
            .padding(vertical = Spacing.xl),
        horizontalAlignment = Alignment.CenterHorizontally,
        verticalArrangement = Arrangement.spacedBy(Spacing.xs),
    ) {
        KitIcon("star.bubble", size = 40.dp, tint = AppTheme.colors.foregroundMuted)
        Text("No reviews yet", style = AppTheme.type.xlSemibold, color = AppTheme.colors.foreground)
    }
}

@Composable
private fun ProfileReviewRow(
    review: Review,
    book: Book,
    liked: SnapshotStateList<String>,
    bookmarked: SnapshotStateList<String>,
) {
    val nav = LocalNavigator.current
    val context = LocalContext.current
    val haptics = LocalHapticFeedback.current
    val colors = AppTheme.colors
    val isLiked = review.id in liked
    val isBookmarked = review.id in bookmarked
    Row(
        Modifier.padding(vertical = Spacing.md),
        horizontalArrangement = Arrangement.spacedBy(Spacing.sm),
    ) {
        KitImage(
            book.coverImage,
            Modifier
                .size(28.dp)
                .clip(CircleShape)
                .pressable { nav.push(BookRoute(book.id)) },
        )
        Column(Modifier.weight(1f), verticalArrangement = Arrangement.spacedBy(Spacing.xs)) {
            Row(verticalAlignment = Alignment.CenterVertically) {
                Row(Modifier.weight(1f), horizontalArrangement = Arrangement.spacedBy(2.dp)) {
                    for (star in 1..5) {
                        KitIcon(
                            "star.fill", size = 11.dp,
                            tint = if (star <= review.rating) colors.foreground else colors.foreground(0.2f),
                        )
                    }
                }
                Text(review.date, style = AppTheme.type.xs, color = colors.foregroundMuted)
            }
            Text(
                book.title,
                style = AppTheme.type.smMedium,
                color = colors.foreground,
                modifier = Modifier.pressable { nav.push(BookRoute(book.id)) },
            )
            Row(Modifier.height(IntrinsicSize.Min), horizontalArrangement = Arrangement.spacedBy(Spacing.xs)) {
                Box(
                    Modifier
                        .width(2.dp)
                        .fillMaxHeight()
                        .background(colors.foreground(0.3f)),
                )
                Text("“${review.text}”", style = AppTheme.type.xs, color = colors.foreground(0.7f))
            }
            if (review.tags.isNotEmpty()) {
                Text(review.tags.joinToString(", "), style = AppTheme.type.xs, color = colors.foregroundMuted)
            }
            ProfileActionsRow(
                comments = review.comments,
                likes = review.likes + if (isLiked) 1 else 0,
                isLiked = isLiked,
                bookmarks = if (isBookmarked) 1 else 0,
                isBookmarked = isBookmarked,
                onComment = { nav.push(ReviewsRoute(book.id)) },
                onLike = {
                    haptics.performHapticFeedback(HapticFeedbackType.ContextClick)
                    if (isLiked) liked.remove(review.id) else liked.add(review.id)
                },
                onBookmark = { if (isBookmarked) bookmarked.remove(review.id) else bookmarked.add(review.id) },
                onShare = { shareText(context, "My review of “${book.title}”: ${review.text}") },
                modifier = Modifier.padding(top = Spacing.xxs),
            )
        }
    }
}
