package com.example.audiobook.feature.offline

import androidx.compose.foundation.background
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.PaddingValues
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.itemsIndexed
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.unit.dp
import com.example.audiobook.app.BookRoute
import com.example.audiobook.app.LocalNavigator
import com.example.audiobook.core.AppServices
import com.example.audiobook.core.Book
import com.example.audiobook.designsystem.AppTheme
import com.example.audiobook.designsystem.KitIcon
import com.example.audiobook.designsystem.Radius
import com.example.audiobook.designsystem.Spacing
import com.example.audiobook.designsystem.appear
import com.example.audiobook.designsystem.components.AppScreen
import com.example.audiobook.designsystem.components.BookCover
import com.example.audiobook.designsystem.components.Format
import com.example.audiobook.designsystem.components.TitleStyle
import com.example.audiobook.designsystem.p3
import com.example.audiobook.designsystem.pressable
import com.example.audiobook.feature.explore.ExploreProgressBar

/** "No connection" state with a shortcut to downloaded books. */
@Composable
fun OfflineScreen() {
    val repo = AppServices.repository
    // Mock data: the first three books are available offline.
    val downloads = repo.books.take(3)

    AppScreen(title = "Offline", titleStyle = TitleStyle.Inline) { padding ->
        LazyColumn(
            Modifier.fillMaxSize(),
            contentPadding = PaddingValues(
                top = padding.calculateTopPadding(),
                bottom = padding.calculateBottomPadding() + Spacing.xl,
            ),
        ) {
            item(key = "banner") { OfflineBanner(Modifier.appear(50)) }
            if (downloads.isNotEmpty()) {
                item(key = "downloads-title") {
                    Text(
                        "Downloads",
                        style = AppTheme.type.lgMedium,
                        color = AppTheme.colors.foreground,
                        modifier = Modifier
                            .padding(horizontal = Spacing.md)
                            .padding(top = Spacing.lg, bottom = Spacing.md)
                            .appear(150),
                    )
                }
                itemsIndexed(downloads, key = { _, b -> b.id }) { index, book ->
                    DownloadRow(
                        book, index,
                        Modifier
                            .padding(horizontal = Spacing.md)
                            .padding(bottom = if (index < downloads.lastIndex) Spacing.md else 0.dp)
                            .appear(150),
                    )
                }
            }
        }
    }
}

/** Red connectivity banner. */
@Composable
private fun OfflineBanner(modifier: Modifier = Modifier) {
    Row(
        modifier
            .fillMaxWidth()
            .background(p3(0.86f, 0.15f, 0.15f))
            .padding(Spacing.md),
        horizontalArrangement = Arrangement.spacedBy(Spacing.xs),
    ) {
        KitIcon("lucide-wifi-off", size = 16.dp, tint = Color.White, modifier = Modifier.padding(top = 4.dp))
        Column(verticalArrangement = Arrangement.spacedBy(Spacing.xxs)) {
            Text("You're Offline", style = AppTheme.type.lgMedium, color = Color.White)
            Text(
                "No internet connection right now. Don't worry, you can still enjoy your downloads.",
                style = AppTheme.type.sm,
                color = Color.White,
            )
        }
    }
}

@Composable
private fun DownloadRow(book: Book, index: Int, modifier: Modifier = Modifier) {
    val repo = AppServices.repository
    val player = AppServices.player
    val navigator = LocalNavigator.current
    val colors = AppTheme.colors
    val accent = if (colors.isDark) p3(0.95f, 0.25f, 0.3f) else p3(0.86f, 0.15f, 0.15f)
    Row(
        modifier.fillMaxWidth().pressable { navigator.push(BookRoute(book.id)) },
        horizontalArrangement = Arrangement.spacedBy(Spacing.sm),
        verticalAlignment = Alignment.Top,
    ) {
        BookCover(book, width = 64.dp, cornerRadius = Radius.sm)
        Column(Modifier.weight(1f), verticalArrangement = Arrangement.spacedBy(Spacing.xxs)) {
            Text(book.title, style = AppTheme.type.smMedium, color = colors.foreground, maxLines = 1, overflow = TextOverflow.Ellipsis)
            Text(
                repo.author(book.authorId)?.name.orEmpty(), style = AppTheme.type.xs, color = colors.foregroundMuted,
                maxLines = 1, overflow = TextOverflow.Ellipsis,
            )
            ExploreProgressBar(0.2f + 0.3f * index, Modifier.padding(top = Spacing.xxs))
            Text("${Format.duration(book.durationSeconds)} left", style = AppTheme.type.xs, color = colors.foreground(0.7f))
        }
        KitIcon(
            "lucide-download", size = 16.dp, tint = accent,
            modifier = Modifier.pressable { player.play(book) },
        )
    }
}
