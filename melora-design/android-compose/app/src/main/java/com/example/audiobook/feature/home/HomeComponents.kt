package com.example.audiobook.feature.home

import androidx.compose.animation.core.Animatable
import androidx.compose.animation.core.FastOutSlowInEasing
import androidx.compose.animation.core.LinearOutSlowInEasing
import androidx.compose.animation.core.Spring
import androidx.compose.animation.core.animateFloatAsState
import androidx.compose.animation.core.spring
import androidx.compose.animation.core.tween
import androidx.compose.foundation.Image
import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.BoxWithConstraints
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.heightIn
import androidx.compose.foundation.layout.offset
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.requiredSize
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.layout.wrapContentSize
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material3.CircularProgressIndicator
import androidx.compose.material3.LinearProgressIndicator
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.blur
import androidx.compose.ui.draw.clip
import androidx.compose.ui.draw.drawWithContent
import androidx.compose.ui.draw.shadow
import androidx.compose.ui.graphics.BlendMode
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.StrokeCap
import androidx.compose.ui.graphics.graphicsLayer
import androidx.compose.ui.graphics.CompositingStrategy
import androidx.compose.ui.graphics.drawscope.clipRect
import androidx.compose.ui.layout.ContentScale
import androidx.compose.ui.text.TextStyle
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.unit.Dp
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import com.example.audiobook.app.BookListRoute
import com.example.audiobook.app.BookRoute
import com.example.audiobook.app.LocalNavigator
import com.example.audiobook.core.AppServices
import com.example.audiobook.core.Book
import com.example.audiobook.designsystem.AppTheme
import com.example.audiobook.designsystem.KitIcon
import com.example.audiobook.designsystem.Radius
import com.example.audiobook.designsystem.Spacing
import com.example.audiobook.designsystem.components.BookCover
import com.example.audiobook.designsystem.components.Format
import com.example.audiobook.designsystem.components.PrimaryButton
import com.example.audiobook.designsystem.components.RatingLabel
import com.example.audiobook.designsystem.components.kitPainter
import com.example.audiobook.designsystem.p3
import com.example.audiobook.designsystem.pressable
import com.example.audiobook.designsystem.reduceMotion
import kotlinx.coroutines.delay
import kotlinx.coroutines.launch
import java.time.LocalDate
import java.time.format.TextStyle as DateTextStyle
import java.util.Locale

// MARK: Section header

/** Section title (18 semibold) with a trailing chevron and optional subtitle. */
@Composable
internal fun HomeSectionHeader(title: String, subtitle: String? = null, modifier: Modifier = Modifier) {
    val colors = AppTheme.colors
    Column(modifier.fillMaxWidth(), verticalArrangement = Arrangement.spacedBy(4.dp)) {
        Row(Modifier.fillMaxWidth().height(28.dp), verticalAlignment = Alignment.CenterVertically) {
            Text(
                title,
                style = AppTheme.type.xlSemibold,
                color = colors.foreground,
                maxLines = 1,
                overflow = TextOverflow.Ellipsis,
                modifier = Modifier.weight(1f),
            )
            KitIcon("chevron.right", size = 20.dp, tint = colors.foreground)
        }
        if (subtitle != null) {
            Text(subtitle, style = AppTheme.type.sm, color = colors.foreground(0.7f), modifier = Modifier.height(16.dp))
        }
    }
}

// MARK: Week goals

/** Seven day items: weekday letter above a 36 dp day circle with a progress ring. */
@Composable
internal fun WeekGoals(books: List<Book>) {
    // The window shows four past days, today and two upcoming days.
    val today = 4
    // Mock daily goal progress (1 = reached).
    val progress = listOf(0.87f, 1f, 1f, 0.25f, 0.97f, 0f, 0f)
    val now = remember { LocalDate.now() }
    val colors = AppTheme.colors

    Row(
        Modifier
            .fillMaxWidth()
            .padding(horizontal = Spacing.md + 4.dp, vertical = Spacing.xs),
        horizontalArrangement = Arrangement.SpaceBetween,
    ) {
        for (index in 0 until 7) {
            val date = now.plusDays((index - today).toLong())
            val value = progress[index]
            Column(horizontalAlignment = Alignment.CenterHorizontally, verticalArrangement = Arrangement.spacedBy(Spacing.sm)) {
                Text(
                    date.dayOfWeek.getDisplayName(DateTextStyle.NARROW, Locale.getDefault()),
                    style = AppTheme.type.xsMedium,
                    color = colors.foreground(0.5f),
                    modifier = Modifier.height(16.dp),
                )
                Box(Modifier.size(36.dp), contentAlignment = Alignment.Center) {
                    if (value > 0f && books.isNotEmpty()) {
                        Image(
                            kitPainter(books[index % books.size].coverImage),
                            contentDescription = null,
                            contentScale = ContentScale.Crop,
                            modifier = Modifier.size(36.dp).clip(CircleShape).graphicsLayer { alpha = 0.4f },
                        )
                    } else {
                        Box(Modifier.size(36.dp).background(colors.card, CircleShape))
                    }
                    if (value >= 1f) {
                        KitIcon("checkmark", size = 16.dp, tint = colors.foreground)
                    } else {
                        Text("${date.dayOfMonth}", style = AppTheme.type.smMedium, color = colors.foreground(0.6f))
                    }
                    // The ring sits just outside the 36 dp circle.
                    CircularProgressIndicator(
                        progress = { value },
                        modifier = Modifier.requiredSize(44.dp),
                        color = colors.foreground,
                        trackColor = colors.foreground(0.15f),
                        strokeWidth = 1.5.dp,
                        strokeCap = StrokeCap.Round,
                        gapSize = 0.dp,
                    )
                }
            }
        }
    }
}

// MARK: Laurel

/**
 * A laurel branch that draws itself in from the stem when it appears,
 * followed by a single shine sweeping up the branch.
 */
@Composable
internal fun AnimatedLaurel(
    leading: Boolean,
    height: Dp,
    color: Color = AppTheme.colors.warning,
    delayMillis: Int = 0,
) {
    val reduce = reduceMotion()
    val reveal = remember { Animatable(if (reduce) 1f else 0f) }
    val shine = remember { Animatable(-1f) }
    LaunchedEffect(Unit) {
        if (reduce) return@LaunchedEffect
        launch { delay(delayMillis.toLong()); reveal.animateTo(1f, tween(900, easing = LinearOutSlowInEasing)) }
        launch { delay(delayMillis + 1000L); shine.animateTo(1f, tween(900, easing = FastOutSlowInEasing)) }
    }
    Box(Modifier.width(height * 0.6f).height(height), contentAlignment = Alignment.Center) {
        Image(
            kitPainter("wrapped-laurel"),
            contentDescription = null,
            colorFilter = androidx.compose.ui.graphics.ColorFilter.tint(color),
            contentScale = ContentScale.Fit,
            modifier = Modifier
                .height(height * 0.85f)
                .graphicsLayer {
                    scaleX = if (leading) 1f else -1f
                    compositingStrategy = CompositingStrategy.Offscreen
                }
                .drawWithContent {
                    val h = size.height
                    clipRect(top = h * (1f - reveal.value)) { this@drawWithContent.drawContent() }
                    val s = shine.value
                    if (s > -1f && s < 1f) {
                        val center = h / 2f - s * h
                        val band = h * 0.2f
                        drawRect(
                            Brush.verticalGradient(
                                listOf(Color.Transparent, Color.White.copy(alpha = 0.9f), Color.Transparent),
                                startY = center - band,
                                endY = center + band,
                            ),
                            blendMode = BlendMode.SrcAtop,
                        )
                    }
                },
        )
    }
}

// MARK: Wrapped entry

/** Entry card for the yearly "Wrapped" story, styled like its first slide. */
@Composable
internal fun WrappedBanner(books: List<Book>, modifier: Modifier = Modifier, onClick: () -> Unit) {
    val teal = p3(0.05f, 0.47f, 0.42f)
    val yellow = p3(1.0f, 0.86f, 0.25f)
    val shape = RoundedCornerShape(Radius.lg)
    val reduce = reduceMotion()
    Row(
        modifier
            .fillMaxWidth()
            .heightIn(min = 112.dp)
            .pressable(onClick = onClick)
            .background(Brush.linearGradient(listOf(teal, teal.copy(alpha = 0.82f))), shape)
            .padding(Spacing.md),
        verticalAlignment = Alignment.CenterVertically,
    ) {
        Column(Modifier.weight(1f), verticalArrangement = Arrangement.spacedBy(2.dp)) {
            Text(
                LocalDate.now().year.toString(),
                style = TextStyle(fontSize = 34.sp, fontWeight = FontWeight.ExtraBold, lineHeight = 36.sp),
                color = yellow,
            )
            Text("wrapped", style = TextStyle(fontSize = 22.sp, fontWeight = FontWeight.Light, lineHeight = 24.sp), color = yellow)
            Text("A Year of Listening", style = AppTheme.type.smMedium, color = Color.White, modifier = Modifier.padding(top = Spacing.xxs))
        }
        // Fanned covers that rise into place one after another.
        Box(Modifier.width(130.dp).padding(end = Spacing.xs), contentAlignment = Alignment.Center) {
            books.forEachIndexed { index, book ->
                val rise = remember { Animatable(if (reduce) 1f else 0f) }
                LaunchedEffect(Unit) {
                    if (!reduce) {
                        delay(150L + index * 120L)
                        rise.animateTo(1f, spring(dampingRatio = 0.75f, stiffness = Spring.StiffnessLow))
                    }
                }
                val baseY = if (index == 1) -6f else 4f
                BookCover(
                    book,
                    width = 58.dp,
                    cornerRadius = 6.dp,
                    modifier = Modifier
                        .offset(x = ((index - 1) * 26).dp, y = (baseY + (1f - rise.value) * 36f).dp)
                        .graphicsLayer {
                            rotationZ = (index - 1) * 10f
                            alpha = rise.value.coerceIn(0f, 1f)
                        }
                        .shadow(6.dp, RoundedCornerShape(6.dp), clip = false),
                )
            }
        }
    }
}

// MARK: Editor's pick card

/** The full Editor's Pick shelf from the mock data, shown by "Show All". */
private val allPicks = listOf(
    "book-sapiens", "book-the-antidote-for-everything", "book-the-burning-island",
    "book-1984", "book-the-art-of-war", "book-the-queen-of-hearts", "book-ikigai",
)

@Composable
internal fun EditorsPickCard(books: List<Book>, modifier: Modifier = Modifier) {
    val repo = AppServices.repository
    val nav = LocalNavigator.current
    val colors = AppTheme.colors
    val shape = RoundedCornerShape(Radius.lg)
    Column(
        modifier
            .fillMaxWidth()
            .background(colors.elevated, shape)
            .border(0.5.dp, colors.border, shape)
            .padding(Spacing.md),
        verticalArrangement = Arrangement.spacedBy(Spacing.lg),
        horizontalAlignment = Alignment.CenterHorizontally,
    ) {
        Row(horizontalArrangement = Arrangement.spacedBy(Spacing.md), verticalAlignment = Alignment.CenterVertically) {
            AnimatedLaurel(leading = true, height = 68.4.dp, delayMillis = 250)
            Column(horizontalAlignment = Alignment.CenterHorizontally, verticalArrangement = Arrangement.spacedBy(4.dp)) {
                Text("Editor's Pick", style = AppTheme.type.lgMedium, color = colors.foreground(0.9f))
                Text(
                    "Peaceful, immersive stories for\nyour quiet time.",
                    style = AppTheme.type.xs,
                    color = colors.foreground(0.7f),
                    textAlign = TextAlign.Center,
                )
            }
            AnimatedLaurel(leading = false, height = 68.4.dp, delayMillis = 250)
        }

        Column(Modifier.fillMaxWidth(), verticalArrangement = Arrangement.spacedBy(10.dp)) {
            books.forEach { book ->
                Row(
                    Modifier.fillMaxWidth().pressable { nav.push(BookRoute(book.id)) },
                    horizontalArrangement = Arrangement.spacedBy(Spacing.md),
                    verticalAlignment = Alignment.CenterVertically,
                ) {
                    BookCover(book, width = 44.dp, cornerRadius = Radius.sm)
                    Column(Modifier.weight(1f), verticalArrangement = Arrangement.spacedBy(4.dp)) {
                        Text(book.title, style = AppTheme.type.smMedium, color = colors.foreground, maxLines = 1, overflow = TextOverflow.Ellipsis)
                        Text(repo.author(book.authorId)?.name ?: "", style = AppTheme.type.sm, color = colors.foreground(0.7f), maxLines = 1, overflow = TextOverflow.Ellipsis)
                    }
                }
                Box(Modifier.fillMaxWidth().padding(start = 60.dp).height(0.5.dp).background(colors.border))
            }
            Text(
                "Show All",
                style = AppTheme.type.sm,
                color = colors.foreground(0.7f),
                textAlign = TextAlign.Center,
                modifier = Modifier
                    .fillMaxWidth()
                    .pressable { nav.push(BookListRoute("Editor's Pick", allPicks)) }
                    .padding(top = Spacing.xs),
            )
        }
    }
}

// MARK: Shelf items

/** 158 dp cover with title and author. */
@Composable
internal fun CoverItem(book: Book) {
    val colors = AppTheme.colors
    Column(Modifier.width(158.dp), verticalArrangement = Arrangement.spacedBy(Spacing.xs)) {
        BookCover(book, width = 158.dp, cornerRadius = Radius.sm)
        Column(verticalArrangement = Arrangement.spacedBy(4.dp)) {
            Text(book.title, style = AppTheme.type.smMedium, color = colors.foreground, maxLines = 1, overflow = TextOverflow.Ellipsis)
            Text(
                AppServices.repository.author(book.authorId)?.name ?: "",
                style = AppTheme.type.xs,
                color = colors.foreground(0.6f),
                maxLines = 1,
                overflow = TextOverflow.Ellipsis,
            )
        }
    }
}

/** Cover, thin progress bar, time left and title. */
@Composable
internal fun KeepListeningItem(book: Book, fraction: Float) {
    val colors = AppTheme.colors
    var target by remember { mutableStateOf(0f) }
    val shown by animateFloatAsState(target, tween(900, delayMillis = 300, easing = LinearOutSlowInEasing), label = "progress")
    LaunchedEffect(Unit) { target = fraction }
    Column(Modifier.width(158.dp), verticalArrangement = Arrangement.spacedBy(Spacing.xs)) {
        BookCover(book, width = 158.dp, cornerRadius = Radius.sm)
        LinearProgressIndicator(
            progress = { shown },
            modifier = Modifier.fillMaxWidth(),
            color = colors.primary,
            trackColor = colors.foreground(0.15f),
            strokeCap = StrokeCap.Round,
            gapSize = 0.dp,
            drawStopIndicator = {},
        )
        Text(
            "${Format.duration((book.durationSeconds * (1 - fraction)).toInt())} left",
            style = AppTheme.type.xs,
            color = colors.foreground(0.6f),
            maxLines = 1,
            modifier = Modifier.height(16.dp),
        )
        Text(book.title, style = AppTheme.type.smMedium, color = colors.foreground, maxLines = 1, overflow = TextOverflow.Ellipsis, modifier = Modifier.height(16.dp))
    }
}

/** Big rank number that tucks behind the cover's lower-left corner, title and author below. */
@Composable
internal fun RankedItem(book: Book, rank: Int) {
    val colors = AppTheme.colors
    Column(verticalArrangement = Arrangement.spacedBy(Spacing.xs)) {
        Box(Modifier.height(150.dp), contentAlignment = Alignment.BottomStart) {
            Row(verticalAlignment = Alignment.Bottom, horizontalArrangement = Arrangement.spacedBy((-18).dp)) {
                Text(
                    "$rank",
                    style = TextStyle(
                        fontSize = 120.sp,
                        fontWeight = FontWeight.Black,
                        lineHeight = 120.sp,
                        brush = Brush.verticalGradient(listOf(colors.foreground(0.4f), colors.foreground(0.06f))),
                    ),
                    modifier = Modifier.offset(y = 22.dp),
                )
                BookCover(
                    book,
                    width = 120.dp,
                    cornerRadius = Radius.sm,
                    modifier = Modifier.shadow(10.dp, RoundedCornerShape(Radius.sm), clip = false, ambientColor = Color.Black.copy(alpha = 0.25f), spotColor = Color.Black.copy(alpha = 0.25f)),
                )
            }
        }
        Column(Modifier.padding(start = 56.dp).width(120.dp), verticalArrangement = Arrangement.spacedBy(2.dp)) {
            Text(book.title, style = AppTheme.type.smMedium, color = colors.foreground, maxLines = 1, overflow = TextOverflow.Ellipsis)
            Text(
                AppServices.repository.author(book.authorId)?.name ?: "",
                style = AppTheme.type.xs,
                color = colors.foreground(0.6f),
                maxLines = 1,
                overflow = TextOverflow.Ellipsis,
            )
        }
    }
}

// MARK: Featured card

/** Large card with cover, synopsis, rating and a Listen button. */
@Composable
internal fun FeaturedBookCard(book: Book) {
    val nav = LocalNavigator.current
    val player = AppServices.player
    val colors = AppTheme.colors
    val shape = RoundedCornerShape(Radius.xl)
    // Violet laurel used for the weekly pick.
    val laurel = if (colors.isDark) p3(0.68f, 0.55f, 1.0f) else p3(0.55f, 0.38f, 0.95f)

    Box(
        Modifier
            .fillMaxWidth()
            .clip(shape)
            .pressable { nav.push(BookRoute(book.id)) },
    ) {
        // The cover art as a faint texture behind the whole card.
        Box(Modifier.matchParentSize().background(colors.elevated)) {
            Image(
                kitPainter(book.coverImage),
                contentDescription = null,
                contentScale = ContentScale.Crop,
                modifier = Modifier.matchParentSize().graphicsLayer { alpha = 0.18f }.blur(2.dp),
            )
            Box(Modifier.matchParentSize().background(Brush.verticalGradient(listOf(Color.Transparent, colors.elevated.copy(alpha = 0.85f)))))
        }
        Column(
            Modifier.fillMaxWidth().padding(Spacing.md),
            verticalArrangement = Arrangement.spacedBy(Spacing.sm),
        ) {
            // Cover flanked by laurel branches at its lower corners.
            Box(
                Modifier.fillMaxWidth().padding(top = Spacing.xs, bottom = Spacing.xxs),
                contentAlignment = Alignment.Center,
            ) {
                Box {
                    BookCover(
                        book,
                        width = 128.dp,
                        cornerRadius = Radius.md,
                        modifier = Modifier.shadow(16.dp, RoundedCornerShape(Radius.md), clip = false, ambientColor = Color.Black.copy(alpha = 0.4f), spotColor = Color.Black.copy(alpha = 0.4f)),
                    )
                    Box(Modifier.align(Alignment.BottomStart).offset(x = (-26).dp, y = 6.dp)) {
                        AnimatedLaurel(leading = true, height = 52.dp, color = laurel, delayMillis = 200)
                    }
                    Box(Modifier.align(Alignment.BottomEnd).offset(x = 26.dp, y = 6.dp)) {
                        AnimatedLaurel(leading = false, height = 52.dp, color = laurel, delayMillis = 200)
                    }
                }
            }
            Text(book.title, style = AppTheme.type.lgMedium, color = colors.foreground)
            Text(book.synopsis, style = AppTheme.type.sm, color = colors.foreground(0.7f), maxLines = 4, overflow = TextOverflow.Ellipsis)
            Row(horizontalArrangement = Arrangement.spacedBy(Spacing.sm), verticalAlignment = Alignment.CenterVertically) {
                RatingLabel(book.rating, book.ratingCount)
                Text("·", style = AppTheme.type.sm, color = colors.foreground(0.4f))
                Row(horizontalArrangement = Arrangement.spacedBy(4.dp), verticalAlignment = Alignment.CenterVertically) {
                    KitIcon("clock", size = 12.dp, tint = colors.foreground(0.6f))
                    Text(Format.duration(book.durationSeconds), style = AppTheme.type.xs, color = colors.foreground(0.6f))
                }
            }
            PrimaryButton("Listen", icon = "play.fill", modifier = Modifier.padding(top = Spacing.xxs)) {
                nav.push(BookRoute(book.id))
                player.play(book)
            }
        }
        Box(Modifier.matchParentSize().border(0.5.dp, colors.border, shape))
    }
}

// MARK: Category art tiles

/** Crop of a shared art texture, in fractions of the tile size (negative size mirrors it). */
internal data class ArtCrop(
    val art: String,
    val width: Float,
    val height: Float,
    val left: Float,
    val top: Float,
    val opacity: Float,
)

/** A 52 dp category chip with a faint art texture behind the name. */
@Composable
internal fun CategoryArtChip(name: String, crop: ArtCrop, modifier: Modifier = Modifier) {
    val colors = AppTheme.colors
    val shape = RoundedCornerShape(Radius.lg)
    Box(
        modifier
            .height(52.dp)
            .clip(shape)
            .background(colors.elevated)
            .border(0.5.dp, colors.border, shape),
        contentAlignment = Alignment.CenterStart,
    ) {
        BoxWithConstraints(Modifier.matchParentSize()) {
            val w = maxWidth * kotlin.math.abs(crop.width)
            val h = maxHeight * kotlin.math.abs(crop.height)
            val x = maxWidth * minOf(crop.left, crop.left + crop.width)
            val y = maxHeight * minOf(crop.top, crop.top + crop.height)
            Image(
                kitPainter(crop.art),
                contentDescription = null,
                contentScale = ContentScale.FillBounds,
                modifier = Modifier
                    .wrapContentSize(Alignment.TopStart, unbounded = true)
                    .offset(x, y)
                    .requiredSize(w, h)
                    .graphicsLayer {
                        scaleX = if (crop.width < 0) -1f else 1f
                        scaleY = if (crop.height < 0) -1f else 1f
                        alpha = crop.opacity
                    },
            )
        }
        Text(
            name,
            style = AppTheme.type.baseMedium,
            color = colors.foreground(0.9f),
            maxLines = 1,
            overflow = TextOverflow.Ellipsis,
            modifier = Modifier.padding(horizontal = Spacing.md),
        )
    }
}
