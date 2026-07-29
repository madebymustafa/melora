package com.example.audiobook.feature.playerextras

import com.example.audiobook.designsystem.components.LightSystemBarIcons
import androidx.compose.foundation.Image
import androidx.compose.foundation.background
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.offset
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.statusBarsPadding
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.layout.ContentScale
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.unit.dp
import com.example.audiobook.app.LocalNavigator
import com.example.audiobook.app.ReviewsRoute
import com.example.audiobook.core.AppServices
import com.example.audiobook.designsystem.AppTheme
import com.example.audiobook.designsystem.AudiobookTheme
import com.example.audiobook.designsystem.KitIcon
import com.example.audiobook.designsystem.Radius
import com.example.audiobook.designsystem.Spacing
import com.example.audiobook.designsystem.appear
import com.example.audiobook.designsystem.components.BookCover
import com.example.audiobook.designsystem.components.Format
import com.example.audiobook.designsystem.components.PrimaryButton
import com.example.audiobook.designsystem.components.kitPainter
import com.example.audiobook.designsystem.hexColor
import com.example.audiobook.designsystem.pressable
import com.example.audiobook.feature.share.ShareBookSheet

/** Shows the bookmarks sheet right away (with mock bookmarks, or empty). */
@Composable
fun BookmarksDemoScreen(startEmpty: Boolean) {
    var showSheet by remember { mutableStateOf(true) }
    Box(
        Modifier.fillMaxSize().background(AppTheme.colors.background).padding(Spacing.md),
        contentAlignment = Alignment.Center,
    ) {
        PrimaryButton("Show Bookmarks", icon = "bookmark") { showSheet = true }
    }
    if (showSheet) BookmarksSheet(startEmpty = startEmpty, onDismiss = { showSheet = false })
}

/**
 * Celebration card shown when a book ends: cover, a short summary and three
 * follow-up actions over a cover-tinted backdrop.
 */
@Composable
fun FinishedListeningScreen(bookId: String, onClose: () -> Unit) {
    val book = AppServices.repository.book(bookId) ?: return
    val nav = LocalNavigator.current
    var showShare by remember { mutableStateOf(false) }

    // The card floats over the always-dark player and the confetti art is drawn on dark.
    AudiobookTheme(darkTheme = true) {
        LightSystemBarIcons()
        val colors = AppTheme.colors
        Box(
            Modifier
                .fillMaxSize()
                .background(Color.Black)
                .background(hexColor(book.coverColor).copy(alpha = 0.55f))
                .background(Color.Black.copy(alpha = 0.7f))
                .statusBarsPadding(),
            contentAlignment = Alignment.Center,
        ) {
            val shape = RoundedCornerShape(Radius.xxl)
            Box(
                Modifier
                    .padding(horizontal = Spacing.md)
                    .fillMaxWidth()
                    .clip(shape)
                    .background(colors.elevated, shape),
            ) {
                Image(
                    kitPainter("finished-confetti"),
                    contentDescription = null,
                    contentScale = ContentScale.FillWidth,
                    modifier = Modifier.fillMaxWidth().align(Alignment.TopCenter).offset(y = (-5).dp),
                )
                Column(
                    Modifier
                        .fillMaxWidth()
                        .padding(Spacing.md)
                        .padding(top = Spacing.xl + Spacing.xs, bottom = Spacing.xs),
                    horizontalAlignment = Alignment.CenterHorizontally,
                    verticalArrangement = Arrangement.spacedBy(Spacing.lg),
                ) {
                    BookCover(book, width = 128.dp, cornerRadius = Radius.sm, modifier = Modifier.appear(100))
                    Column(
                        Modifier.padding(horizontal = Spacing.md),
                        horizontalAlignment = Alignment.CenterHorizontally,
                        verticalArrangement = Arrangement.spacedBy(Spacing.xs),
                    ) {
                        Text(
                            "You’ve finished ${book.title}!",
                            style = AppTheme.type.lgMedium,
                            color = colors.foreground,
                            textAlign = TextAlign.Center,
                        )
                        Text(
                            "${Format.duration(book.durationSeconds)} well spent. Ready to share your thoughts?",
                            style = AppTheme.type.base,
                            color = colors.foreground(0.7f),
                            textAlign = TextAlign.Center,
                        )
                    }
                    Column(verticalArrangement = Arrangement.spacedBy(Spacing.sm)) {
                        Row(
                            Modifier
                                .fillMaxWidth()
                                .height(48.dp)
                                .pressable {
                                    onClose()
                                    nav.push(ReviewsRoute(book.id))
                                }
                                .background(colors.primary, CircleShape),
                            horizontalArrangement = Arrangement.spacedBy(Spacing.xs, Alignment.CenterHorizontally),
                            verticalAlignment = Alignment.CenterVertically,
                        ) {
                            KitIcon("icon-star", size = 16.dp, tint = colors.primaryForeground)
                            Text("Rate & Review", style = AppTheme.type.baseMedium, color = colors.primaryForeground)
                        }
                        Row(
                            Modifier.fillMaxWidth().height(48.dp).pressable { showShare = true },
                            horizontalArrangement = Arrangement.spacedBy(Spacing.xs, Alignment.CenterHorizontally),
                            verticalAlignment = Alignment.CenterVertically,
                        ) {
                            KitIcon("square.and.arrow.up", size = 16.dp, tint = colors.foreground)
                            Text("Share Progress", style = AppTheme.type.baseMedium, color = colors.foreground)
                        }
                        Box(
                            Modifier.fillMaxWidth().height(48.dp).pressable(onClick = onClose),
                            contentAlignment = Alignment.Center,
                        ) {
                            Text("Discover What’s Next", style = AppTheme.type.baseMedium, color = colors.foreground)
                        }
                    }
                }
            }
        }
        if (showShare) ShareBookSheet(book.id, onDismiss = { showShare = false })
    }
}
