package com.example.audiobook.feature.series

import com.example.audiobook.R

import androidx.compose.animation.core.Animatable
import androidx.compose.animation.core.Spring
import androidx.compose.animation.core.spring
import androidx.compose.foundation.Image
import androidx.compose.foundation.background
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.BoxWithConstraints
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.WindowInsets
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.heightIn
import androidx.compose.foundation.layout.navigationBars
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.statusBars
import androidx.compose.foundation.layout.windowInsetsPadding
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.verticalScroll
import androidx.compose.material3.IconButton
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.saveable.rememberSaveable
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.graphicsLayer
import androidx.compose.ui.hapticfeedback.HapticFeedbackType
import androidx.compose.ui.layout.ContentScale
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.platform.LocalHapticFeedback
import androidx.compose.ui.text.font.Font
import androidx.compose.ui.text.font.FontFamily
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import com.example.audiobook.app.BookDetailRoute
import com.example.audiobook.app.LocalNavigator
import com.example.audiobook.core.AppServices
import com.example.audiobook.designsystem.AppTheme
import com.example.audiobook.designsystem.KitIcon
import com.example.audiobook.designsystem.Spacing
import com.example.audiobook.designsystem.appear
import com.example.audiobook.designsystem.components.KitImage
import com.example.audiobook.designsystem.components.LocalBottomInset
import com.example.audiobook.designsystem.components.kitPainter
import com.example.audiobook.designsystem.hexColor
import com.example.audiobook.designsystem.pressable
import com.example.audiobook.feature.reviews.compactCount
import com.example.audiobook.feature.reviews.oneDecimal
import com.example.audiobook.feature.share.shareText

/** Dedicated key art and hero image per series; others use their lead cover as key art. */
private data class SeriesArt(val background: String, val hero: String?)

private val seriesArtwork = mapOf(
    "series-lotr" to SeriesArt("lotr-hero-bg", "lotr-hero-ring"),
    "series-dune" to SeriesArt("series-dune-keyart", null),
)

/** "A, B and C". */
private fun listFormatted(items: List<String>): String = when (items.size) {
    0 -> ""
    1 -> items[0]
    2 -> "${items[0]} and ${items[1]}"
    else -> items.dropLast(1).joinToString(", ") + ", and " + items.last()
}

/**
 * Series page: full-bleed artwork, title, book names, rating, tags and a
 * "Listen" call to action that continues to the first book.
 */
@Composable
fun SeriesDetailScreen(seriesId: String) {
    val repo = AppServices.repository
    val series = repo.series.firstOrNull { it.id == seriesId } ?: return
    val nav = LocalNavigator.current
    val context = LocalContext.current
    val haptics = LocalHapticFeedback.current
    var isSaved by rememberSaveable { mutableStateOf(false) }

    val books = repo.books(series.bookIds)
    val averageRating = if (books.isEmpty()) 0.0 else books.sumOf { it.rating } / books.size
    val ratingCount = books.sumOf { it.ratingCount }
    val topTags = books.flatMap { it.categoryIds }.mapNotNull { repo.category(it)?.name }.distinct().take(3)
    val art = seriesArtwork[series.id]
    val keyArt = art?.background ?: books.firstOrNull()?.coverImage

    BoxWithConstraints(
        Modifier
            .fillMaxSize()
            .background(Color.Black),
    ) {
        val screenHeight = maxHeight
        val screenWidth = maxWidth
        // Backdrop
        if (keyArt != null) {
            if (art?.hero != null) {
                Image(
                    kitPainter(keyArt),
                    contentDescription = null,
                    contentScale = ContentScale.Crop,
                    alignment = Alignment.TopCenter,
                    modifier = Modifier
                        .fillMaxWidth()
                        .height(screenWidth * 793f / 401f),
                )
            } else {
                KitImage(keyArt, Modifier.fillMaxSize())
            }
        }
        Box(
            Modifier
                .fillMaxSize()
                .background(
                    Brush.verticalGradient(
                        0f to Color.Black.copy(alpha = 0.35f),
                        0.5f to Color.Black.copy(alpha = 0.25f),
                        0.95f to Color.Black,
                    ),
                ),
        )

        Column(
            Modifier
                .fillMaxSize()
                .verticalScroll(rememberScrollState()),
        ) {
            Column(
                Modifier
                    .fillMaxWidth()
                    .heightIn(min = screenHeight)
                    .windowInsetsPadding(WindowInsets.statusBars)
                    .padding(top = 56.dp + Spacing.md),
                horizontalAlignment = Alignment.CenterHorizontally,
                verticalArrangement = Arrangement.SpaceBetween,
            ) {
                Column(horizontalAlignment = Alignment.CenterHorizontally) {
                    HeroImage(art?.hero)
                    Column(
                        Modifier.padding(top = Spacing.xs + Spacing.xxs, start = Spacing.md, end = Spacing.md),
                        horizontalAlignment = Alignment.CenterHorizontally,
                        verticalArrangement = Arrangement.spacedBy(Spacing.sm),
                    ) {
                        Text(
                            series.title,
                            fontFamily = FontFamily(Font(R.font.cinzel)),
                            fontWeight = FontWeight.Medium,
                            fontSize = 30.sp,
                            lineHeight = 42.sp,
                            color = Color.White,
                            textAlign = TextAlign.Center,
                            modifier = Modifier
                                .heightIn(min = 72.dp)
                                .appear(100),
                        )
                        Text(
                            listFormatted(books.map { it.title }),
                            style = AppTheme.type.sm,
                            color = Color.White.copy(alpha = 0.9f),
                            textAlign = TextAlign.Center,
                            maxLines = 2,
                            modifier = Modifier
                                .padding(horizontal = Spacing.xl + Spacing.xxs)
                                .appear(150),
                        )
                        Row(
                            Modifier.appear(200),
                            verticalAlignment = Alignment.CenterVertically,
                            horizontalArrangement = Arrangement.spacedBy(Spacing.xxs),
                        ) {
                            KitIcon("icon-star-filled", size = 12.dp, tint = Color.White)
                            Text(
                                "${oneDecimal(averageRating)} (${compactCount(ratingCount)})",
                                style = AppTheme.type.xs,
                                color = Color.White.copy(alpha = 0.9f),
                            )
                        }
                        Text(
                            topTags.joinToString(" • "),
                            style = AppTheme.type.xs,
                            color = Color.White.copy(alpha = 0.7f),
                            modifier = Modifier.appear(250),
                        )
                    }
                }
                Column(horizontalAlignment = Alignment.CenterHorizontally) {
                    Row(
                        Modifier
                            .padding(top = Spacing.lg)
                            .appear(350)
                            .height(48.dp)
                            .pressable {
                                books.firstOrNull()?.let { first ->
                                    nav.push(BookDetailRoute(first.id))
                                    AppServices.player.play(first)
                                }
                            }
                            .background(hexColor("#F3F3F3"), CircleShape)
                            .padding(horizontal = Spacing.lg),
                        verticalAlignment = Alignment.CenterVertically,
                        horizontalArrangement = Arrangement.spacedBy(Spacing.xs),
                    ) {
                        KitIcon("icon-play", size = 16.dp, tint = Color.Black)
                        Text("Listen", style = AppTheme.type.lgMedium, color = Color.Black)
                    }
                    Spacer(
                        Modifier
                            .windowInsetsPadding(WindowInsets.navigationBars)
                            .height(Spacing.lg + Spacing.md + LocalBottomInset.current),
                    )
                }
            }
        }

        // Top bar (light content on dark art)
        Row(
            Modifier
                .fillMaxWidth()
                .windowInsetsPadding(WindowInsets.statusBars)
                .height(56.dp)
                .padding(horizontal = Spacing.xxs),
            verticalAlignment = Alignment.CenterVertically,
        ) {
            if (nav.canPop) {
                IconButton(onClick = { nav.pop() }) { KitIcon("chevron.left", size = 22.dp, tint = Color.White) }
            }
            Spacer(Modifier.weight(1f))
            IconButton(onClick = {
                haptics.performHapticFeedback(if (isSaved) HapticFeedbackType.ToggleOff else HapticFeedbackType.ToggleOn)
                isSaved = !isSaved
            }) {
                KitIcon(if (isSaved) "heart.fill" else "heart", size = 22.dp, tint = Color.White)
            }
            IconButton(onClick = { context.shareText(series.title) }) {
                KitIcon("square.and.arrow.up", size = 20.dp, tint = Color.White)
            }
        }
    }
}

@Composable
private fun HeroImage(hero: String?) {
    val scale = remember { Animatable(0.9f) }
    val alpha = remember { Animatable(0f) }
    LaunchedEffect(Unit) {
        alpha.animateTo(1f, spring(stiffness = Spring.StiffnessMediumLow))
    }
    LaunchedEffect(Unit) {
        scale.animateTo(1f, spring(dampingRatio = 0.6f, stiffness = Spring.StiffnessMediumLow))
    }
    Box(
        Modifier
            .fillMaxWidth()
            .height(209.dp)
            .graphicsLayer {
                scaleX = scale.value; scaleY = scale.value
                this.alpha = alpha.value
            },
        contentAlignment = Alignment.Center,
    ) {
        if (hero != null) {
            Image(kitPainter(hero), contentDescription = null, contentScale = ContentScale.Fit, modifier = Modifier.fillMaxSize())
        }
    }
}
