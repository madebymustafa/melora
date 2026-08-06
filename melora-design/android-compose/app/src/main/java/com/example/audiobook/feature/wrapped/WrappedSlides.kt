package com.example.audiobook.feature.wrapped

import android.content.Context
import android.content.Intent
import androidx.compose.foundation.Canvas
import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.WindowInsets
import androidx.compose.foundation.layout.aspectRatio
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.navigationBars
import androidx.compose.foundation.layout.offset
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.statusBars
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.layout.windowInsetsPadding
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material3.Icon
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.draw.scale
import androidx.compose.ui.draw.shadow
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.Path
import androidx.compose.ui.graphics.drawscope.Stroke
import androidx.compose.ui.layout.ContentScale
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.semantics.heading
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.text.TextStyle
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.unit.Dp
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import com.example.audiobook.designsystem.AppTheme
import com.example.audiobook.designsystem.KitIcon
import com.example.audiobook.designsystem.Motion
import com.example.audiobook.designsystem.Spacing
import com.example.audiobook.designsystem.appear
import com.example.audiobook.designsystem.components.KitImage
import com.example.audiobook.designsystem.components.kitPainter
import com.example.audiobook.designsystem.hexColor
import com.example.audiobook.designsystem.pressable
import kotlin.math.min

/** System-sized text in the kit's font. */
@Composable
internal fun wrappedFont(size: Int, weight: FontWeight = FontWeight.Normal): TextStyle =
    AppTheme.type.base.copy(fontSize = size.sp, fontWeight = weight, lineHeight = (size * 1.2f).sp)

/** Renders one Wrapped slide on its flat color, edge to edge. */
@Composable
internal fun WrappedSlideView(slide: WrappedSlide, stats: WrappedStats, modifier: Modifier = Modifier) {
    val palette = slide.palette
    Box(modifier.fillMaxSize().background(palette.background)) {
        when (slide) {
            WrappedSlide.Intro -> IntroSlide(stats, palette)
            WrappedSlide.TopShelf -> TopShelfSlide(stats, palette)
            WrappedSlide.Authors -> AuthorsSlide(stats, palette)
            WrappedSlide.Genres -> RankedSlide("Top Genres", WrappedContent.genres, stats, palette)
            WrappedSlide.Narrators -> RankedSlide("Top Narrators", WrappedContent.narrators, stats, palette)
            WrappedSlide.Badges -> BadgesSlide(stats, palette)
        }
    }
}

/** Shared layout: content area below the header with a footer pinned to the bottom, inside the safe area. */
@Composable
private fun SlideFrame(
    footer: (@Composable () -> Unit)?,
    content: @Composable () -> Unit,
) {
    Column(
        Modifier
            .fillMaxSize()
            .windowInsetsPadding(WindowInsets.statusBars)
            .windowInsetsPadding(WindowInsets.navigationBars)
            .padding(top = 70.dp),
    ) {
        Box(Modifier.fillMaxWidth().weight(1f)) { content() }
        if (footer != null) {
            Box(Modifier.padding(start = Spacing.lg, end = Spacing.lg, bottom = Spacing.md)) { footer() }
        }
    }
}

// region 1 · Intro

@Composable
private fun IntroSlide(stats: WrappedStats, palette: WrappedSlide.Palette) {
    SlideFrame(footer = null) {
        Column(
            Modifier
                .fillMaxSize()
                .padding(top = 130.dp)
                .padding(horizontal = Spacing.lg),
            verticalArrangement = Arrangement.spacedBy(Spacing.xs, Alignment.CenterVertically),
        ) {
            Text(stats.year.toString(), style = wrappedFont(88, FontWeight.ExtraBold), color = palette.accent, modifier = Modifier.appear(50))
            Box(Modifier.padding(bottom = Spacing.sm).appear(120)) {
                Text("wrapped", style = wrappedFont(56, FontWeight.Light), color = palette.accent)
                Box(Modifier.matchParentSize().offset(y = 4.dp)) {
                    WrappedWave(hexColor("#F9A8D4"), Modifier.align(Alignment.BottomStart).fillMaxWidth().height(6.dp))
                }
            }
            Text("A Year of Listening", style = AppTheme.type.title2, color = palette.ink, modifier = Modifier.appear(200))
            Text(
                "From epic adventures to timeless classics, here’s your ${stats.year} listening journey.",
                style = wrappedFont(18),
                color = palette.ink.copy(alpha = 0.95f),
                modifier = Modifier.appear(280),
            )
        }
    }
}

/** A horizontal wavy line used as a decorative underline. */
@Composable
private fun WrappedWave(color: Color, modifier: Modifier = Modifier, wavelength: Dp = 8.dp) {
    Canvas(modifier) {
        val w = wavelength.toPx()
        val mid = size.height / 2
        val amp = size.height / 2
        val path = Path().apply {
            moveTo(0f, mid)
            var x = 0f
            var i = 0
            while (x < size.width) {
                val dy = if (i % 2 == 0) -amp else amp
                quadraticTo(x + w / 2, mid + dy * 2, min(x + w, size.width), mid)
                x += w
                i++
            }
        }
        drawPath(path, color, style = Stroke(2.dp.toPx()))
    }
}

// endregion

// region 2 · Top shelf

@Composable
private fun TopShelfSlide(stats: WrappedStats, palette: WrappedSlide.Palette) {
    SlideFrame(footer = { WrappedShareButton(stats.shareText) }) {
        Column(
            Modifier
                .fillMaxSize()
                .padding(bottom = 40.dp)
                .padding(horizontal = Spacing.lg + Spacing.xs),
            verticalArrangement = Arrangement.spacedBy(Spacing.md, Alignment.CenterVertically),
        ) {
            Column(verticalArrangement = Arrangement.spacedBy(8.dp)) {
              WrappedContent.covers.chunked(3).forEachIndexed { row, covers ->
                Row(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                    covers.forEachIndexed { column, cover ->
                        KitImage(
                            cover,
                            Modifier
                                .weight(1f)
                                .aspectRatio(0.73f)
                                .appear(50 + (row * 3 + column) * Motion.STAGGER)
                                .shadow(4.dp, RoundedCornerShape(6.dp), ambientColor = Color.Black.copy(alpha = 0.12f), spotColor = Color.Black.copy(alpha = 0.12f))
                                .clip(RoundedCornerShape(6.dp)),
                        )
                    }
                }
              }
            }
            Column(Modifier.appear(400), verticalArrangement = Arrangement.spacedBy(Spacing.xs)) {
                Text("Russian Classics Addict", style = wrappedFont(20, FontWeight.Bold), color = palette.ink)
                Text(
                    "You completed ${stats.completedCount} Russian novels this year. Heavy, deep, unforgettable.",
                    style = wrappedFont(18),
                    color = palette.ink.copy(alpha = 0.85f),
                )
            }
        }
    }
}

// endregion

// region 3 · Authors

@Composable
private fun AuthorsSlide(stats: WrappedStats, palette: WrappedSlide.Palette) {
    val sealInk = Color.Black.copy(alpha = 0.8f)
    SlideFrame(footer = { WrappedShareButton(stats.shareText) }) {
        Column(
            Modifier.fillMaxSize(),
            horizontalAlignment = Alignment.CenterHorizontally,
            verticalArrangement = Arrangement.spacedBy(Spacing.md + Spacing.xxs),
        ) {
            WrappedLaurelTitle("Top Authors", palette.ink, Modifier.padding(top = 40.dp))
            Column(
                Modifier.padding(top = Spacing.xs).appear(100),
                horizontalAlignment = Alignment.CenterHorizontally,
                verticalArrangement = Arrangement.spacedBy(Spacing.xs),
            ) {
                Box {
                    KitImage(
                        WrappedContent.topAuthor.image,
                        Modifier.size(112.dp).clip(CircleShape).border(2.dp, palette.ink, CircleShape),
                    )
                    WrappedRankSeal(
                        1, palette.accent, sealInk, 44.dp,
                        Modifier.align(Alignment.TopEnd).offset(x = 10.dp, y = (-8).dp),
                    )
                }
                Text(
                    WrappedContent.topAuthor.name,
                    style = wrappedFont(20, FontWeight.Bold),
                    color = palette.ink,
                    textAlign = TextAlign.Center,
                    modifier = Modifier.width(130.dp),
                )
            }
            Column(
                Modifier
                    .padding(horizontal = Spacing.md)
                    .fillMaxWidth()
                    .background(palette.surface, RoundedCornerShape(24.dp))
                    .padding(horizontal = Spacing.md, vertical = Spacing.lg),
                verticalArrangement = Arrangement.spacedBy(14.dp),
            ) {
                WrappedContent.authors.chunked(3).forEachIndexed { row, authors ->
                    Row(horizontalArrangement = Arrangement.spacedBy(12.dp)) {
                        authors.forEachIndexed { column, author ->
                            val index = row * 3 + column
                            Column(
                                Modifier.weight(1f).appear(250 + index * Motion.STAGGER),
                                horizontalAlignment = Alignment.CenterHorizontally,
                                verticalArrangement = Arrangement.spacedBy(Spacing.xs),
                            ) {
                                Box(contentAlignment = Alignment.BottomCenter) {
                                    KitImage(
                                        author.image,
                                        Modifier.size(64.dp).clip(CircleShape).border(1.5.dp, palette.ink, CircleShape),
                                    )
                                    WrappedRankSeal(index + 2, palette.accent, sealInk, 24.dp, Modifier.offset(y = 8.dp))
                                }
                                Text(
                                    author.name,
                                    style = wrappedFont(11),
                                    color = hexColor("#7C2D12"),
                                    textAlign = TextAlign.Center,
                                    maxLines = 2,
                                    modifier = Modifier.padding(top = Spacing.xxs),
                                )
                            }
                        }
                    }
                }
            }
        }
    }
}

// endregion

// region 4, 5 · Genres and narrators

@Composable
private fun RankedSlide(title: String, rows: List<WrappedContent.Ranked>, stats: WrappedStats, palette: WrappedSlide.Palette) {
    SlideFrame(footer = { WrappedShareButton(stats.shareText) }) {
        Column(
            Modifier.fillMaxSize(),
            horizontalAlignment = Alignment.CenterHorizontally,
            verticalArrangement = Arrangement.spacedBy(Spacing.xl),
        ) {
            WrappedLaurelTitle(title, palette.ink, Modifier.padding(top = 40.dp))
            WrappedRankedList(rows, palette, Modifier.padding(horizontal = Spacing.lg).padding(top = Spacing.md))
        }
    }
}

/** Ranked rows with dividers. */
@Composable
private fun WrappedRankedList(rows: List<WrappedContent.Ranked>, palette: WrappedSlide.Palette, modifier: Modifier = Modifier) {
    Column(modifier.fillMaxWidth()) {
        rows.forEachIndexed { index, row ->
            Column(Modifier.appear(100 + index * Motion.STAGGER)) {
                Row(
                    Modifier.fillMaxWidth().padding(vertical = Spacing.sm),
                    horizontalArrangement = Arrangement.spacedBy(Spacing.sm),
                    verticalAlignment = Alignment.CenterVertically,
                ) {
                    WrappedRankSeal(index + 1, palette.accent, Color.Black.copy(alpha = 0.8f), 32.dp)
                    Column(verticalArrangement = Arrangement.spacedBy(Spacing.xxs)) {
                        Text(row.name, style = AppTheme.type.baseMedium, color = palette.ink)
                        Text(row.detail, style = AppTheme.type.xs, color = palette.ink.copy(alpha = 0.6f))
                    }
                }
                if (index < rows.lastIndex) {
                    Box(
                        Modifier
                            .padding(start = 44.dp)
                            .fillMaxWidth()
                            .height(0.5.dp)
                            .background(palette.ink.copy(alpha = 0.18f)),
                    )
                }
            }
        }
    }
}

// endregion

// region 6 · Badges

@Composable
private fun BadgesSlide(stats: WrappedStats, palette: WrappedSlide.Palette) {
    val all = WrappedContent.badges
    val rows = listOf(all.subList(0, 2), all.subList(2, 4), all.subList(4, all.size))
    SlideFrame(footer = { WrappedShareButton(stats.shareText) }) {
        Column(
            Modifier.fillMaxSize(),
            horizontalAlignment = Alignment.CenterHorizontally,
            verticalArrangement = Arrangement.spacedBy(Spacing.lg),
        ) {
            WrappedLaurelTitle("Badges Unlocked", palette.ink, Modifier.padding(top = 40.dp))
            Column(
                Modifier.padding(top = Spacing.lg),
                horizontalAlignment = Alignment.CenterHorizontally,
                verticalArrangement = Arrangement.spacedBy(Spacing.md),
            ) {
                rows.forEachIndexed { rowIndex, row ->
                    Row(horizontalArrangement = Arrangement.spacedBy(Spacing.xl + Spacing.md)) {
                        row.forEachIndexed { index, badge ->
                            Column(
                                Modifier.appear(100 + (rowIndex * 2 + index) * Motion.STAGGER),
                                horizontalAlignment = Alignment.CenterHorizontally,
                                verticalArrangement = Arrangement.spacedBy(Spacing.xxs),
                            ) {
                                KitImage(badge.image, Modifier.size(88.dp), contentScale = ContentScale.Fit)
                                Text(
                                    badge.name,
                                    style = wrappedFont(11, FontWeight.Medium),
                                    color = Color.White,
                                    modifier = Modifier
                                        .background(hexColor("#E9B79F"), CircleShape)
                                        .padding(horizontal = Spacing.xs, vertical = 2.dp),
                                )
                            }
                        }
                    }
                }
            }
        }
    }
}

// endregion

// region Shared pieces

/** Title flanked by laurel branches. */
@Composable
private fun WrappedLaurelTitle(title: String, ink: Color, modifier: Modifier = Modifier) {
    Row(
        modifier.fillMaxWidth().padding(horizontal = 46.dp).semantics { heading() },
        verticalAlignment = Alignment.CenterVertically,
    ) {
        Icon(kitPainter("wrapped-laurel"), null, Modifier.size(28.7.dp, 51.3.dp), tint = ink)
        Text(
            title,
            style = wrappedFont(20, FontWeight.SemiBold),
            color = ink,
            textAlign = TextAlign.Center,
            modifier = Modifier.weight(1f).padding(horizontal = Spacing.sm),
        )
        Icon(kitPainter("wrapped-laurel"), null, Modifier.size(28.7.dp, 51.3.dp).scale(scaleX = -1f, scaleY = 1f), tint = ink)
    }
}

/** Scalloped rank seal such as "#1". */
@Composable
private fun WrappedRankSeal(rank: Int, fill: Color, ink: Color, size: Dp, modifier: Modifier = Modifier) {
    Box(modifier.size(size), contentAlignment = Alignment.Center) {
        Icon(kitPainter("wrapped-seal"), null, Modifier.size(size), tint = fill)
        Text("#$rank", style = wrappedFont(0, FontWeight.SemiBold).copy(fontSize = (size.value * 0.4f).sp, lineHeight = (size.value * 0.5f).sp), color = ink)
    }
}

/** White capsule share button that sends the Wrapped summary. */
@Composable
private fun WrappedShareButton(text: String) {
    val context = LocalContext.current
    Row(
        Modifier
            .fillMaxWidth()
            .height(40.dp)
            .pressable { shareText(context, text) }
            .background(Color.White, CircleShape),
        horizontalArrangement = Arrangement.spacedBy(Spacing.xs, Alignment.CenterHorizontally),
        verticalAlignment = Alignment.CenterVertically,
    ) {
        KitIcon("square.and.arrow.up", size = 16.dp, tint = Color.Black)
        Text("Share", style = AppTheme.type.smMedium, color = Color.Black)
    }
}

/** Opens the Android share sheet with plain text. */
internal fun shareText(context: Context, text: String) {
    val send = Intent(Intent.ACTION_SEND).apply {
        type = "text/plain"
        putExtra(Intent.EXTRA_TEXT, text)
    }
    context.startActivity(Intent.createChooser(send, null))
}

// endregion
