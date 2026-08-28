package com.example.audiobook.feature.bookdetail

import androidx.compose.animation.animateContentSize
import androidx.compose.animation.core.Spring
import androidx.compose.animation.core.spring
import androidx.compose.foundation.Image
import androidx.compose.foundation.background
import androidx.compose.foundation.border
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
import androidx.compose.foundation.layout.heightIn
import androidx.compose.foundation.layout.navigationBars
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.requiredSize
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.statusBars
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.layout.windowInsetsPadding
import androidx.compose.foundation.lazy.LazyRow
import androidx.compose.foundation.lazy.items
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.verticalScroll
import androidx.compose.material3.HorizontalDivider
import androidx.compose.material3.IconButton
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.saveable.rememberSaveable
import androidx.compose.runtime.setValue
import androidx.compose.runtime.snapshots.SnapshotStateSet
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.blur
import androidx.compose.ui.draw.clip
import androidx.compose.ui.draw.drawWithContent
import androidx.compose.ui.draw.dropShadow
import androidx.compose.ui.graphics.BlendMode
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.CompositingStrategy
import androidx.compose.ui.graphics.TransformOrigin
import androidx.compose.ui.graphics.graphicsLayer
import androidx.compose.ui.graphics.shadow.Shadow
import androidx.compose.ui.hapticfeedback.HapticFeedbackType
import androidx.compose.ui.layout.ContentScale
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.platform.LocalDensity
import androidx.compose.ui.platform.LocalHapticFeedback
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.unit.DpOffset
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import com.example.audiobook.app.AuthorRoute
import com.example.audiobook.app.BookListRoute
import com.example.audiobook.app.BookRoute
import com.example.audiobook.app.CharacterChatRoute
import com.example.audiobook.app.CharactersRoute
import com.example.audiobook.app.LocalNavigator
import com.example.audiobook.app.NarratorRoute
import com.example.audiobook.app.ReviewsRoute
import com.example.audiobook.app.WriteReviewRoute
import com.example.audiobook.core.AppServices
import com.example.audiobook.core.Book
import com.example.audiobook.core.Review
import com.example.audiobook.designsystem.AppTheme
import com.example.audiobook.designsystem.KitIcon
import com.example.audiobook.designsystem.Radius
import com.example.audiobook.designsystem.Spacing
import com.example.audiobook.designsystem.appear
import com.example.audiobook.designsystem.components.BookCover
import com.example.audiobook.designsystem.components.Format
import com.example.audiobook.designsystem.components.LocalBottomInset
import com.example.audiobook.designsystem.components.kitPainter
import com.example.audiobook.designsystem.hexColor
import com.example.audiobook.designsystem.pressable
import com.example.audiobook.feature.reviews.ReviewAvatar
import com.example.audiobook.feature.reviews.SubmittedReviews
import com.example.audiobook.feature.reviews.oneDecimal
import com.example.audiobook.feature.share.bookLink
import com.example.audiobook.feature.share.shareText

/**
 * Book detail: cover on a softly blurred backdrop, key facts, description,
 * tags, character chat teaser, reviews and recommendations. A floating
 * action bar starts playback and opens the review composer.
 */
@Composable
fun BookDetailScreen(bookId: String) {
    val repo = AppServices.repository
    val book = repo.book(bookId) ?: return
    val colors = AppTheme.colors
    val nav = LocalNavigator.current
    val context = LocalContext.current
    val density = LocalDensity.current
    val scroll = rememberScrollState()
    var showMenu by remember { mutableStateOf(false) }
    val scrollDp = with(density) { scroll.value.toDp() }
    val bottomInset = LocalBottomInset.current

    Box(
        Modifier
            .fillMaxSize()
            .background(colors.background),
    ) {
        Backdrop(book, scrollDp.value)

        Column(
            Modifier
                .fillMaxSize()
                .verticalScroll(scroll)
                .windowInsetsPadding(WindowInsets.statusBars)
                .padding(top = 56.dp + Spacing.md),
            verticalArrangement = Arrangement.spacedBy(Spacing.lg),
        ) {
            Cover(book, progress = (scrollDp.value / 320f).coerceIn(0f, 1f))
            Info(book, Modifier.appear(100))
            Facts(book, Modifier.appear(150))
            Description(book, Modifier.appear(200))
            Tags(book, Modifier.appear(250))
            Hairline()
            Characters(book, Modifier.appear(300))
            Hairline()
            Reviews(book, Modifier.appear(350))
            Similar(book, Modifier.appear(400))
            Spacer(
                Modifier
                    .windowInsetsPadding(WindowInsets.navigationBars)
                    .height(Spacing.xl + 48.dp + Spacing.xs + Spacing.md + bottomInset),
            )
        }

        // Top bar: back, share and the "⋮" menu. Transparent over the cover, it
        // fades to the page background (with the title) once the content scrolls under it.
        val barAlpha = (scroll.value / 400f).coerceIn(0f, 1f)
        Row(
            Modifier
                .fillMaxWidth()
                .background(colors.background.copy(alpha = barAlpha * 0.96f))
                .windowInsetsPadding(WindowInsets.statusBars)
                .height(56.dp)
                .padding(horizontal = Spacing.xxs),
            verticalAlignment = Alignment.CenterVertically,
        ) {
            if (nav.canPop) {
                IconButton(onClick = { nav.pop() }) { KitIcon("chevron.left", size = 22.dp, tint = colors.foreground) }
            }
            Text(
                book.title,
                style = AppTheme.type.lgMedium,
                color = colors.foreground,
                maxLines = 1,
                overflow = TextOverflow.Ellipsis,
                modifier = Modifier.weight(1f).padding(horizontal = Spacing.xs).graphicsLayer { alpha = barAlpha },
            )
            IconButton(onClick = { context.shareText("${book.title}\n${bookLink(book.id)}", subject = book.title) }) {
                KitIcon("square.and.arrow.up", size = 20.dp, tint = colors.foreground)
            }
            IconButton(onClick = { showMenu = true }) {
                KitIcon("icon-ellipsis-vertical", size = 20.dp, tint = colors.foreground)
            }
        }

        ListenBar(
            book,
            Modifier
                .align(Alignment.BottomCenter)
                .appear(300),
        )
    }

    if (showMenu) {
        BookDetailMenuSheet(book, onDismiss = { showMenu = false })
    }
}

// Hero

/**
 * Blurred cover art behind the top of the page. It extends under the status
 * bar, scrolls away with the content and fades out long before the facts card.
 */
@Composable
private fun Backdrop(book: Book, scrollDp: Float) {
    val height = 760f
    Box(
        Modifier
            .fillMaxWidth()
            .height(height.dp)
            .graphicsLayer {
                translationY = (-83f - scrollDp.coerceAtLeast(0f)) * density
                compositingStrategy = CompositingStrategy.Offscreen
            }
            .drawWithContent {
                drawContent()
                drawRect(
                    Brush.verticalGradient(
                        0f to Color.Black,
                        300f / height to Color.Black,
                        620f / height to Color.Transparent,
                    ),
                    blendMode = BlendMode.DstIn,
                )
            },
        contentAlignment = Alignment.TopCenter,
    ) {
        Image(
            kitPainter(book.coverImage),
            contentDescription = null,
            contentScale = ContentScale.Crop,
            modifier = Modifier
                .requiredSize(width = 704.dp, height = height.dp)
                .blur(7.dp)
                .graphicsLayer { alpha = 0.3f },
        )
    }
}

/** The cover shrinks and fades a little as the page scrolls up. */
@Composable
private fun Cover(book: Book, progress: Float) {
    Box(Modifier.fillMaxWidth(), contentAlignment = Alignment.Center) {
        BookCover(
            book,
            width = 256.dp,
            cornerRadius = Radius.sm,
            modifier = Modifier
                .graphicsLayer {
                    val s = 1f - 0.45f * progress
                    scaleX = s; scaleY = s
                    alpha = 1f - 0.5f * progress
                    transformOrigin = TransformOrigin(0.5f, 1f)
                }
                .dropShadow(
                    RoundedCornerShape(Radius.sm),
                    Shadow(radius = 27.dp, color = Color.Black.copy(alpha = 0.33f), offset = DpOffset(0.dp, 34.dp)),
                )
                .tiltEffect(cornerRadius = Radius.sm),
        )
    }
}

@Composable
private fun Info(book: Book, modifier: Modifier) {
    val colors = AppTheme.colors
    val nav = LocalNavigator.current
    val author = AppServices.repository.author(book.authorId)
    Column(
        modifier
            .fillMaxWidth()
            .padding(horizontal = Spacing.md),
    ) {
        Text(
            book.title,
            fontSize = 18.sp,
            lineHeight = 28.sp,
            fontWeight = FontWeight.Medium,
            color = colors.foreground,
            modifier = Modifier.heightIn(min = 28.dp),
        )
        Text(
            author?.name.orEmpty(),
            style = AppTheme.type.xs,
            color = colors.foreground(0.6f),
            modifier = Modifier
                .heightIn(min = 16.dp)
                .pressable { author?.let { nav.push(AuthorRoute(it.id)) } },
        )
        Row(
            Modifier
                .padding(top = Spacing.xs)
                .pressable { nav.push(ReviewsRoute(book.id)) },
            verticalAlignment = Alignment.CenterVertically,
            horizontalArrangement = Arrangement.spacedBy(4.dp),
        ) {
            val tint = colors.foreground(0.7f)
            KitIcon("star.fill", size = 12.dp, tint = tint)
            Text("${oneDecimal(book.rating)} (${Format.compact(book.ratingCount)})", style = AppTheme.type.xs, color = tint)
            KitIcon("chevron.right", size = 12.dp, tint = tint)
        }
    }
}

@Composable
private fun Hairline() {
    HorizontalDivider(thickness = 0.5.dp, color = AppTheme.colors.border)
}

// Sections

@Composable
private fun Facts(book: Book, modifier: Modifier) {
    val colors = AppTheme.colors
    val nav = LocalNavigator.current
    val narrator = AppServices.repository.narrator(book.narratorId)
    val shape = RoundedCornerShape(Radius.lg)
    Column(
        modifier
            .padding(horizontal = Spacing.md)
            .fillMaxWidth()
            .heightIn(min = 120.dp)
            .background(colors.elevated, shape)
            .border(0.5.dp, colors.border, shape)
            .padding(Spacing.md),
        verticalArrangement = Arrangement.spacedBy(Spacing.lg),
    ) {
        Row(horizontalArrangement = Arrangement.spacedBy(Spacing.lg)) {
            Fact("clock", "Duration", Format.duration(book.durationSeconds), Modifier.weight(1f))
            Fact("globe", "Language", book.language, Modifier.weight(1f))
        }
        Row(horizontalArrangement = Arrangement.spacedBy(Spacing.lg)) {
            Fact("calendar", "Released", book.releaseYear.toString(), Modifier.weight(1f))
            Fact(
                "mic",
                "Narrator",
                narrator?.name.orEmpty(),
                Modifier
                    .weight(1f)
                    .pressable { narrator?.let { nav.push(NarratorRoute(it.id)) } },
            )
        }
    }
}

@Composable
private fun Fact(symbol: String, title: String, value: String, modifier: Modifier) {
    val colors = AppTheme.colors
    Row(modifier, horizontalArrangement = Arrangement.spacedBy(Spacing.xs)) {
        KitIcon(symbol, size = 16.dp, tint = colors.foreground(0.8f))
        Column {
            Text(title, style = AppTheme.type.xs, color = colors.foreground(0.6f))
            Text(value, style = AppTheme.type.xsMedium, color = colors.foreground(0.8f), maxLines = 1, overflow = TextOverflow.Ellipsis)
        }
    }
}

@Composable
private fun Description(book: Book, modifier: Modifier) {
    val colors = AppTheme.colors
    var expanded by rememberSaveable { mutableStateOf(false) }
    Column(
        modifier
            .fillMaxWidth()
            .padding(horizontal = Spacing.md)
            .animateContentSize(spring(dampingRatio = 0.85f, stiffness = Spring.StiffnessMediumLow)),
        verticalArrangement = Arrangement.spacedBy(Spacing.xs),
    ) {
        Text("Book Description", style = AppTheme.type.smMedium, color = colors.foreground(0.8f))
        Text(
            book.synopsis,
            style = AppTheme.type.sm,
            color = colors.foreground(0.7f),
            maxLines = if (expanded) Int.MAX_VALUE else 5,
            overflow = TextOverflow.Ellipsis,
        )
        Text(
            if (expanded) "See less" else "See more",
            style = AppTheme.type.xs,
            color = colors.foreground,
            modifier = Modifier.pressable { expanded = !expanded },
        )
    }
}

@Composable
private fun Tags(book: Book, modifier: Modifier) {
    val colors = AppTheme.colors
    val chip = if (colors.isDark) hexColor("#26292D") else hexColor("#F5F5F5")
    LazyRow(
        modifier,
        contentPadding = PaddingValues(horizontal = Spacing.md),
        horizontalArrangement = Arrangement.spacedBy(Spacing.sm),
    ) {
        items(book.tags) { tag ->
            Text(
                tag,
                style = AppTheme.type.xsMedium,
                color = colors.foreground,
                modifier = Modifier
                    .background(chip, CircleShape)
                    .border(1.dp, colors.border, CircleShape)
                    .padding(horizontal = Spacing.xs, vertical = Spacing.xxs),
            )
        }
    }
}

/** Section title with a trailing chevron: "Rating & reviews  ›". */
@Composable
private fun SectionTitle(title: String, onClick: () -> Unit) {
    val colors = AppTheme.colors
    Row(
        Modifier
            .fillMaxWidth()
            .pressable(onClick = onClick)
            .padding(horizontal = Spacing.md),
        verticalAlignment = Alignment.CenterVertically,
    ) {
        Text(
            title,
            fontSize = 18.sp,
            lineHeight = 28.sp,
            fontWeight = FontWeight.SemiBold,
            color = colors.foreground,
            modifier = Modifier.weight(1f),
        )
        KitIcon("chevron.right", size = 20.dp, tint = colors.foreground)
    }
}

@Composable
private fun Characters(book: Book, modifier: Modifier) {
    val colors = AppTheme.colors
    val nav = LocalNavigator.current
    val characters = DetailCharacters.forBook(book.id).take(6)
    Column(modifier, verticalArrangement = Arrangement.spacedBy(Spacing.md)) {
        Row(
            Modifier
                .fillMaxWidth()
                .pressable { nav.push(CharactersRoute(book.id)) }
                .padding(horizontal = Spacing.md),
            verticalAlignment = Alignment.CenterVertically,
            horizontalArrangement = Arrangement.spacedBy(Spacing.xs),
        ) {
            Text(
                "Chat with Characters",
                fontSize = 18.sp,
                lineHeight = 28.sp,
                fontWeight = FontWeight.SemiBold,
                color = colors.foreground,
            )
            val dark = colors.isDark
            val chipForeground = if (dark) Color.White else hexColor("#4C1D95")
            Row(
                Modifier
                    .background(if (dark) hexColor("#5B3FD0") else hexColor("#EDE9FE"), CircleShape)
                    .border(1.dp, if (dark) hexColor("#7B61E8") else hexColor("#DDD6FE"), CircleShape)
                    .padding(horizontal = Spacing.xs, vertical = Spacing.xxs),
                verticalAlignment = Alignment.CenterVertically,
                horizontalArrangement = Arrangement.spacedBy(Spacing.xxs),
            ) {
                KitIcon("icon-sparkles", size = 14.dp, tint = chipForeground)
                Text("AI", style = AppTheme.type.xsMedium, color = chipForeground)
            }
            Spacer(Modifier.weight(1f))
            KitIcon("chevron.right", size = 20.dp, tint = colors.foreground)
        }

        LazyRow(
            contentPadding = PaddingValues(horizontal = Spacing.md),
            horizontalArrangement = Arrangement.spacedBy(Spacing.md),
        ) {
            items(characters, key = { it.id }) { character ->
                Image(
                    kitPainter(character.avatarImage),
                    contentDescription = "Chat with ${character.name}",
                    contentScale = ContentScale.Crop,
                    modifier = Modifier
                        .size(64.dp)
                        .pressable { nav.push(CharacterChatRoute(book.id, character.id)) }
                        .clip(CircleShape)
                        .border(2.dp, colors.background, CircleShape),
                )
            }
        }

        Column(
            Modifier
                .fillMaxWidth()
                .padding(top = Spacing.md),
            horizontalAlignment = Alignment.CenterHorizontally,
            verticalArrangement = Arrangement.spacedBy(Spacing.xs),
        ) {
            Row(
                Modifier
                    .height(40.dp)
                    .pressable { nav.push(CharactersRoute(book.id)) }
                    .background(colors.primary, CircleShape)
                    .padding(horizontal = 20.dp),
                verticalAlignment = Alignment.CenterVertically,
                horizontalArrangement = Arrangement.spacedBy(Spacing.xs),
            ) {
                KitIcon("icon-messages-square", size = 14.dp, tint = colors.primaryForeground)
                Text("Talk to a Character", style = AppTheme.type.smMedium, color = colors.primaryForeground)
            }
            Text(
                "Chat with iconic characters, brought to life by AI.",
                fontSize = 11.sp,
                lineHeight = 14.sp,
                fontWeight = FontWeight.Medium,
                color = colors.foreground(0.7f),
            )
        }
    }
}

@Composable
private fun Reviews(book: Book, modifier: Modifier) {
    val nav = LocalNavigator.current
    val liked = remember { SnapshotStateSet<String>() }
    val saved = remember { SnapshotStateSet<String>() }
    val reviews = SubmittedReviews.forBook(book.id) + AppServices.repository.reviews(book.id)
    Column(modifier, verticalArrangement = Arrangement.spacedBy(Spacing.sm)) {
        SectionTitle("Rating & reviews") { nav.push(ReviewsRoute(book.id)) }
        LazyRow(
            contentPadding = PaddingValues(horizontal = Spacing.md),
            horizontalArrangement = Arrangement.spacedBy(Spacing.md),
            verticalAlignment = Alignment.Top,
        ) {
            items(reviews, key = { it.id }) { review ->
                ReviewCard(
                    book = book,
                    review = review,
                    liked = review.id in liked,
                    saved = review.id in saved,
                    onLike = { if (!liked.add(review.id)) liked.remove(review.id) },
                    onSave = { if (!saved.add(review.id)) saved.remove(review.id) },
                )
            }
        }
    }
}

@Composable
private fun ReviewCard(
    book: Book,
    review: Review,
    liked: Boolean,
    saved: Boolean,
    onLike: () -> Unit,
    onSave: () -> Unit,
) {
    val colors = AppTheme.colors
    val nav = LocalNavigator.current
    val context = LocalContext.current
    val haptics = LocalHapticFeedback.current
    Column(
        Modifier
            .width(330.dp)
            .background(colors.card, RoundedCornerShape(Radius.md))
            .padding(Spacing.md),
        verticalArrangement = Arrangement.spacedBy(Spacing.xxs),
    ) {
        Row(verticalAlignment = Alignment.CenterVertically, horizontalArrangement = Arrangement.spacedBy(Spacing.sm)) {
            ReviewAvatar(review.userName, size = 32.dp)
            Column(verticalArrangement = Arrangement.spacedBy(2.dp)) {
                Row(horizontalArrangement = Arrangement.spacedBy(2.dp)) {
                    repeat(review.rating) { KitIcon("star.fill", size = 12.dp, tint = colors.foreground) }
                }
                Row(verticalAlignment = Alignment.CenterVertically, horizontalArrangement = Arrangement.spacedBy(Spacing.xxs)) {
                    Text(review.userName, style = AppTheme.type.baseMedium, color = colors.foreground)
                    Box(Modifier.size(18.dp)) {
                        KitIcon("icon-badge-check", size = 18.dp, tint = colors.foreground)
                        KitIcon("icon-badge-check-mark", size = 18.dp, tint = colors.primaryForeground)
                    }
                }
            }
        }
        Column(Modifier.padding(start = 36.dp), verticalArrangement = Arrangement.spacedBy(Spacing.md)) {
            Column(
                Modifier.padding(top = Spacing.xs, start = Spacing.xs),
                verticalArrangement = Arrangement.spacedBy(16.dp),
            ) {
                Text(review.text, style = AppTheme.type.sm, color = colors.foreground(0.8f))
                if (review.tags.isNotEmpty()) {
                    Text(review.tags.joinToString(" ") { "#$it" }, style = AppTheme.type.smMedium, color = colors.foreground(0.8f))
                }
            }
            Row(Modifier.padding(start = Spacing.xs), verticalAlignment = Alignment.CenterVertically) {
                ReviewAction("icon-message-circle", review.comments, null, Modifier.weight(1f)) {
                    nav.push(ReviewsRoute(book.id))
                }
                ReviewAction(
                    if (liked) "icon-heart-filled" else "icon-heart-small",
                    review.likes + if (liked) 1 else 0,
                    if (liked) colors.destructive else null,
                    Modifier.weight(1f),
                ) {
                    haptics.performHapticFeedback(HapticFeedbackType.ContextClick)
                    onLike()
                }
                ReviewAction(
                    if (saved) "icon-bookmark-filled" else "icon-bookmark-small",
                    review.likes / 6 + if (saved) 1 else 0,
                    null,
                    Modifier.weight(1f),
                    onSave,
                )
                Box(
                    Modifier.pressable {
                        context.shareText("“${review.text}” — ${review.userName} on ${book.title}")
                    },
                ) {
                    KitIcon("icon-share-small", size = 16.dp, tint = colors.foreground(0.6f))
                }
            }
        }
    }
}

@Composable
private fun ReviewAction(icon: String, count: Int, tint: Color?, modifier: Modifier, onClick: () -> Unit) {
    val color = tint ?: AppTheme.colors.foreground(0.6f)
    Box(modifier) {
        Row(
            Modifier.pressable(onClick = onClick),
            verticalAlignment = Alignment.CenterVertically,
            horizontalArrangement = Arrangement.spacedBy(Spacing.xxs),
        ) {
            KitIcon(icon, size = 16.dp, tint = color)
            Text("$count", fontSize = 11.sp, lineHeight = 14.sp, fontWeight = FontWeight.Medium, color = color)
        }
    }
}

@Composable
private fun Similar(book: Book, modifier: Modifier) {
    val colors = AppTheme.colors
    val nav = LocalNavigator.current
    val repo = AppServices.repository
    val others = repo.books.filter { it.id != book.id }
    Column(modifier, verticalArrangement = Arrangement.spacedBy(Spacing.sm)) {
        SectionTitle("You May Also Like") { nav.push(BookListRoute("You May Also Like", others.map { it.id })) }
        LazyRow(
            contentPadding = PaddingValues(horizontal = Spacing.md),
            horizontalArrangement = Arrangement.spacedBy(Spacing.md),
            verticalAlignment = Alignment.Top,
        ) {
            items(others, key = { it.id }) { other ->
                Column(
                    Modifier
                        .width(158.dp)
                        .pressable { nav.push(BookRoute(other.id)) },
                    verticalArrangement = Arrangement.spacedBy(Spacing.xs),
                ) {
                    BookCover(other, width = 158.dp)
                    Column(verticalArrangement = Arrangement.spacedBy(Spacing.xxs)) {
                        Text(other.title, style = AppTheme.type.smMedium, color = colors.foreground, maxLines = 1, overflow = TextOverflow.Ellipsis)
                        Text(
                            repo.author(other.authorId)?.name.orEmpty(),
                            style = AppTheme.type.xs,
                            color = colors.foreground(0.6f),
                            maxLines = 1,
                            overflow = TextOverflow.Ellipsis,
                        )
                    }
                }
            }
        }
    }
}

// Floating action bar

@Composable
private fun ListenBar(book: Book, modifier: Modifier) {
    val colors = AppTheme.colors
    val nav = LocalNavigator.current
    val player = AppServices.player
    val isCurrent = player.book?.id == book.id
    val nowPlaying = isCurrent && player.isPlaying
    val reviewed = SubmittedReviews.forBook(book.id).isNotEmpty()

    Box(
        modifier
            .fillMaxWidth()
            .background(Brush.verticalGradient(listOf(colors.background.copy(alpha = 0f), colors.background.copy(alpha = 0.92f))))
            .windowInsetsPadding(WindowInsets.navigationBars)
            .padding(bottom = LocalBottomInset.current)
            .padding(start = Spacing.md, end = Spacing.md, top = Spacing.xs, bottom = Spacing.md),
    ) {
        Row(
            Modifier
                .align(Alignment.Center)
                .height(48.dp)
                .pressable {
                    if (!isCurrent) player.play(book) else player.resume()
                    player.isExpanded = true
                }
                .background(colors.primary, CircleShape)
                .padding(horizontal = 28.dp),
            verticalAlignment = Alignment.CenterVertically,
            horizontalArrangement = Arrangement.spacedBy(Spacing.xs),
        ) {
            KitIcon(if (nowPlaying) "icon-pause-solid" else "icon-play-solid", size = 16.dp, tint = colors.primaryForeground)
            Text(if (nowPlaying) "Now Playing" else "Listen", style = AppTheme.type.baseMedium, color = colors.primaryForeground)
        }
        // Write a review; shows a check once one was submitted.
        Box(
            Modifier
                .align(Alignment.CenterEnd)
                .size(48.dp)
                .pressable { nav.present(WriteReviewRoute(book.id)) }
                .background(colors.primary, CircleShape),
            contentAlignment = Alignment.Center,
        ) {
            KitIcon(if (reviewed) "checkmark" else "icon-feather-plus", size = 16.dp, tint = colors.primaryForeground)
        }
    }
}
