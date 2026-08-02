package com.example.audiobook.feature.reviews

import androidx.compose.animation.animateContentSize
import androidx.compose.animation.core.Spring
import androidx.compose.animation.core.animateFloatAsState
import androidx.compose.animation.core.spring
import androidx.compose.animation.core.tween
import androidx.compose.foundation.Canvas
import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.PaddingValues
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxHeight
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.imePadding
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.items
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material3.DropdownMenu
import androidx.compose.material3.DropdownMenuItem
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
import androidx.compose.runtime.saveable.rememberSaveable
import androidx.compose.runtime.setValue
import androidx.compose.runtime.snapshots.SnapshotStateSet
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.geometry.Size
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.StrokeCap
import androidx.compose.ui.hapticfeedback.HapticFeedbackType
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.platform.LocalHapticFeedback
import androidx.compose.ui.unit.dp
import com.example.audiobook.core.AppServices
import com.example.audiobook.core.Book
import com.example.audiobook.core.Review
import com.example.audiobook.designsystem.AppTheme
import com.example.audiobook.designsystem.KitIcon
import com.example.audiobook.designsystem.Radius
import com.example.audiobook.designsystem.Spacing
import com.example.audiobook.designsystem.appear
import com.example.audiobook.designsystem.components.AppScreen
import com.example.audiobook.designsystem.components.TitleStyle
import com.example.audiobook.designsystem.components.ToolbarIcon
import com.example.audiobook.designsystem.hexColor
import com.example.audiobook.designsystem.pressable
import com.example.audiobook.feature.share.shareText

private enum class ReviewSort(val label: String) { Recent("Most Recent"), Liked("Most Liked") }

/** "Rating & Reviews": average score, top reaction tags and the review list. */
@OptIn(ExperimentalMaterial3Api::class)
@Composable
fun RatingReviewsScreen(bookId: String) {
    val repo = AppServices.repository
    val book = repo.book(bookId) ?: return
    val colors = AppTheme.colors
    var sort by rememberSaveable { mutableStateOf(ReviewSort.Recent) }
    var sortMenu by remember { mutableStateOf(false) }
    var showWriteReview by remember { mutableStateOf(false) }
    val liked = remember { SnapshotStateSet<String>() }
    val saved = remember { SnapshotStateSet<String>() }

    val allReviews = SubmittedReviews.forBook(book.id) + repo.reviews(book.id)
    val visible = if (sort == ReviewSort.Liked) allReviews.sortedByDescending { it.likes } else allReviews

    AppScreen(
        title = book.title,
        titleStyle = TitleStyle.Inline,
        actions = {
            Box {
                ToolbarIcon("arrow.up.arrow.down", contentDescription = "Sort", size = 20.dp) { sortMenu = true }
                DropdownMenu(
                    expanded = sortMenu,
                    onDismissRequest = { sortMenu = false },
                    containerColor = colors.elevated,
                ) {
                    ReviewSort.entries.forEach { option ->
                        DropdownMenuItem(
                            text = { Text(option.label, style = AppTheme.type.base, color = colors.foreground) },
                            leadingIcon = {
                                Box(Modifier.size(18.dp)) {
                                    if (option == sort) KitIcon("checkmark", size = 18.dp, tint = colors.foreground)
                                }
                            },
                            onClick = {
                                sort = option
                                sortMenu = false
                            },
                        )
                    }
                }
            }
        },
    ) { padding ->
        Box(Modifier.fillMaxSize()) {
            LazyColumn(
                contentPadding = PaddingValues(
                    start = Spacing.md,
                    end = Spacing.md,
                    top = padding.calculateTopPadding() + Spacing.xs,
                    bottom = padding.calculateBottomPadding() + 110.dp,
                ),
                verticalArrangement = Arrangement.spacedBy(Spacing.md),
            ) {
                item(key = "summary") {
                    RatingSummaryCard(book, allReviews, Modifier.appear())
                }
                item(key = "title") {
                    Text(
                        sort.label,
                        style = AppTheme.type.lgMedium,
                        color = colors.foreground,
                        modifier = Modifier.padding(top = Spacing.xs + Spacing.xs),
                    )
                }
                items(visible, key = { it.id }) { review ->
                    ReviewCard(
                        review = review,
                        isLiked = review.id in liked,
                        isSaved = review.id in saved,
                        onToggleLike = { if (!liked.add(review.id)) liked.remove(review.id) },
                        onToggleSave = { if (!saved.add(review.id)) saved.remove(review.id) },
                        onComment = { showWriteReview = true },
                        modifier = Modifier.animateItem(),
                    )
                }
            }

            Row(
                Modifier
                    .align(Alignment.BottomCenter)
                    .padding(bottom = padding.calculateBottomPadding() + Spacing.sm)
                    .appear(400)
                    .height(48.dp)
                    .pressable { showWriteReview = true }
                    .background(colors.primary, CircleShape)
                    .padding(horizontal = Spacing.lg),
                verticalAlignment = Alignment.CenterVertically,
                horizontalArrangement = Arrangement.spacedBy(Spacing.xs),
            ) {
                KitIcon("icon-feather-plus", size = 16.dp, tint = colors.primaryForeground)
                Text("Write Review", style = AppTheme.type.baseMedium, color = colors.primaryForeground)
            }
        }
    }

    if (showWriteReview) {
        val sheetState = rememberModalBottomSheetState(skipPartiallyExpanded = true)
        ModalBottomSheet(
            onDismissRequest = { showWriteReview = false },
            sheetState = sheetState,
            containerColor = colors.background,
        ) {
            WriteReviewFlow(
                book = book,
                onFinish = { showWriteReview = false },
                modifier = Modifier
                    .fillMaxWidth()
                    .fillMaxHeight(0.92f)
                    .imePadding(),
            )
        }
    }
}

// Summary card

private val barFractions = listOf(0.73f, 0.55f, 0.35f)

/** "PageTurner" → "Page Turner". */
private fun humanize(tag: String): String = buildString {
    tag.forEachIndexed { index, c ->
        if (index > 0 && c.isUpperCase()) append(' ')
        append(c)
    }
}

@Composable
private fun RatingSummaryCard(book: Book, reviews: List<Review>, modifier: Modifier = Modifier) {
    val colors = AppTheme.colors
    val topTags = reviews.flatMap { it.tags }
        .groupingBy { it }.eachCount()
        .entries.sortedWith(compareByDescending<Map.Entry<String, Int>> { it.value }.thenBy { it.key })
        .take(3).map { humanize(it.key) }
    var started by remember { mutableStateOf(false) }
    LaunchedEffect(Unit) { started = true }
    val shape = RoundedCornerShape(Radius.lg)

    Column(
        modifier
            .fillMaxWidth()
            .background(colors.elevated, shape)
            .border(0.5.dp, colors.border, shape)
            .padding(Spacing.md),
        verticalArrangement = Arrangement.spacedBy(Spacing.md),
    ) {
        Row(verticalAlignment = Alignment.CenterVertically, horizontalArrangement = Arrangement.spacedBy(Spacing.sm)) {
            RatingBadge(book.rating)
            Column(verticalArrangement = Arrangement.spacedBy(2.dp)) {
                StarRatingDisplay(book.rating, size = 16.dp, spacing = 2.dp)
                Text(
                    "Based on ${compactCount(book.ratingCount)} ratings",
                    style = AppTheme.type.xs,
                    color = colors.foreground(0.8f),
                )
            }
        }
        topTags.forEachIndexed { offset, tag ->
            val progress by animateFloatAsState(
                if (started) barFractions[offset] else 0f,
                spring(dampingRatio = 0.8f, stiffness = Spring.StiffnessLow),
                label = "bar$offset",
            )
            Column(verticalArrangement = Arrangement.spacedBy(10.dp)) {
                Text(tag, style = AppTheme.type.xs, color = colors.foreground(0.8f))
                LinearProgressIndicator(
                    progress = { progress },
                    modifier = Modifier.fillMaxWidth(),
                    color = colors.primary,
                    trackColor = colors.foreground(0.12f),
                    strokeCap = StrokeCap.Round,
                    gapSize = 0.dp,
                    drawStopIndicator = {},
                )
            }
        }
    }
}

/** 68 dp disc with soft colored glows and the average score in an inner circle. */
@Composable
private fun RatingBadge(rating: Double) {
    val colors = AppTheme.colors
    Box(
        Modifier
            .size(68.dp)
            .clip(CircleShape)
            .background(Color.White.copy(alpha = 0.1f)),
        contentAlignment = Alignment.Center,
    ) {
        Canvas(Modifier.fillMaxSize()) {
            fun glow(color: Color, alpha: Float, x: Float, y: Float) {
                val w = 115.6.dp.toPx()
                val h = 95.dp.toPx()
                val center = Offset(x.dp.toPx() + w / 2, y.dp.toPx() + h / 2)
                drawOval(
                    brush = Brush.radialGradient(
                        listOf(color.copy(alpha = alpha), color.copy(alpha = alpha * 0.5f), Color.Transparent),
                        center = center,
                        radius = w / 2,
                    ),
                    topLeft = Offset(center.x - w / 2, center.y - h / 2),
                    size = Size(w, h),
                )
            }
            glow(hexColor("#FF1B58"), 0.4f, 2f, 1.5f)
            glow(hexColor("#AF3EFF"), 0.3f, -18f, 31.5f)
            glow(hexColor("#D52062"), 0.3f, -58f, -32.5f)
        }
        Box(
            Modifier
                .size(50.dp)
                .background(Brush.verticalGradient(listOf(colors.elevated, colors.background)), CircleShape),
            contentAlignment = Alignment.Center,
        ) {
            Text(oneDecimal(rating), style = AppTheme.type.xl, color = colors.foreground)
        }
    }
}

// Review card

@Composable
private fun ReviewCard(
    review: Review,
    isLiked: Boolean,
    isSaved: Boolean,
    onToggleLike: () -> Unit,
    onToggleSave: () -> Unit,
    onComment: () -> Unit,
    modifier: Modifier = Modifier,
) {
    val colors = AppTheme.colors
    val context = LocalContext.current
    val haptics = LocalHapticFeedback.current
    val baseSaves = review.id.sumOf { it.code } % 3
    val shape = RoundedCornerShape(Radius.lg)
    Column(
        modifier
            .fillMaxWidth()
            .background(colors.elevated, shape)
            .border(0.5.dp, colors.border, shape)
            .padding(Spacing.md),
        verticalArrangement = Arrangement.spacedBy(Spacing.md + Spacing.xxs),
    ) {
        Row(verticalAlignment = Alignment.CenterVertically, horizontalArrangement = Arrangement.spacedBy(Spacing.sm)) {
            ReviewAvatar(review.userName, size = 32.dp)
            Column(verticalArrangement = Arrangement.spacedBy(2.dp)) {
                StarRatingDisplay(review.rating.toDouble(), size = 12.dp)
                Row(verticalAlignment = Alignment.CenterVertically, horizontalArrangement = Arrangement.spacedBy(Spacing.xxs)) {
                    Text(review.userName, style = AppTheme.type.baseMedium, color = colors.foreground)
                    PersonVerifiedBadge()
                }
            }
        }
        Column(Modifier.padding(start = 44.dp), verticalArrangement = Arrangement.spacedBy(Spacing.md)) {
            Column(verticalArrangement = Arrangement.spacedBy(Spacing.sm)) {
                Text(review.text, style = AppTheme.type.sm, color = colors.foreground(0.9f))
                if (review.tags.isNotEmpty()) {
                    Text(review.tags.joinToString(" ") { "#$it" }, style = AppTheme.type.sm, color = colors.foreground(0.9f))
                }
            }
            Row(Modifier.padding(start = Spacing.xs).animateContentSize(tween(200)), verticalAlignment = Alignment.CenterVertically) {
                ReviewAction("icon-chat", review.comments, colors.foreground(0.7f), Modifier.weight(1f), onComment)
                ReviewAction(
                    if (isLiked) "icon-heart-filled" else "icon-heart",
                    review.likes + if (isLiked) 1 else 0,
                    if (isLiked) colors.destructive else colors.foreground(0.7f),
                    Modifier.weight(1f),
                ) {
                    haptics.performHapticFeedback(HapticFeedbackType.ContextClick)
                    onToggleLike()
                }
                ReviewAction(
                    if (isSaved) "icon-bookmark-filled" else "icon-bookmark",
                    baseSaves + if (isSaved) 1 else 0,
                    colors.foreground(0.7f),
                    Modifier.weight(1f),
                    onToggleSave,
                )
                Box(Modifier.pressable { context.shareText(review.text) }) {
                    KitIcon("icon-share", size = 16.dp, tint = colors.foreground(0.7f))
                }
            }
        }
    }
}

@Composable
private fun ReviewAction(icon: String, count: Int, tint: Color, modifier: Modifier, onClick: () -> Unit) {
    Box(modifier) {
        Row(
            Modifier.pressable(onClick = onClick),
            verticalAlignment = Alignment.CenterVertically,
            horizontalArrangement = Arrangement.spacedBy(Spacing.xxs),
        ) {
            KitIcon(icon, size = 16.dp, tint = tint)
            Text("$count", style = AppTheme.type.xs, color = tint)
        }
    }
}
