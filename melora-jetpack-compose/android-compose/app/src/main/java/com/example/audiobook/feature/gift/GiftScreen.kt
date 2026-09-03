package com.example.audiobook.feature.gift

import android.content.Intent
import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.offset
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.verticalScroll
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.rounded.Percent
import androidx.compose.material3.Icon
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.shadow
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.layout.ContentScale
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.unit.Dp
import androidx.compose.ui.unit.dp
import com.example.audiobook.core.AppServices
import com.example.audiobook.designsystem.AppTheme
import com.example.audiobook.designsystem.KitIcon
import com.example.audiobook.designsystem.Motion
import com.example.audiobook.designsystem.Radius
import com.example.audiobook.designsystem.Spacing
import com.example.audiobook.designsystem.appear
import com.example.audiobook.designsystem.components.AppScreen
import com.example.audiobook.designsystem.components.KitImage
import com.example.audiobook.designsystem.components.TitleStyle
import com.example.audiobook.designsystem.hexColor
import com.example.audiobook.designsystem.p3
import com.example.audiobook.designsystem.pressable

private class Perk(val icon: String, val dark: Color, val light: Color, val text: String)

private val perks = listOf(
    Perk("books.vertical", p3(0.45f, 0.55f, 1.0f), p3(0.3f, 0.42f, 0.95f), "7 days of unlimited listening for free"),
    Perk("percent", p3(0.2f, 0.8f, 0.5f), p3(0.05f, 0.65f, 0.4f), "Continue with 10% off their first month"),
    Perk("headphones", p3(1.0f, 0.45f, 0.4f), p3(0.92f, 0.32f, 0.3f), "Instant access to thousands of audiobooks"),
    Perk("bubble.left.and.bubble.right.fill", p3(0.75f, 0.45f, 1.0f), p3(0.6f, 0.32f, 0.92f), "Join you in discussing this book together"),
)

/** Gift a book (or a subscription when [bookId] is null): a short pitch, the perks and a share-link button. */
@Composable
fun GiftScreen(bookId: String?) {
    val context = LocalContext.current
    val book = bookId?.let { AppServices.repository.book(it) }
    val shareText = if (book != null) {
        "I'm gifting you \"${book.title}\". Join through my link and get a free trial with exclusive perks."
    } else {
        "Join through my link and get a free trial with exclusive perks."
    }
    val colors = AppTheme.colors

    AppScreen(title = "Gift", titleStyle = TitleStyle.None, backIcon = "xmark") { padding ->
        Column(
            Modifier
                .fillMaxSize()
                .padding(padding),
        ) {
            Column(
                Modifier
                    .weight(1f)
                    .verticalScroll(rememberScrollState())
                    .padding(start = Spacing.md, end = Spacing.md, bottom = Spacing.lg),
                horizontalAlignment = Alignment.CenterHorizontally,
                verticalArrangement = Arrangement.spacedBy(Spacing.lg),
            ) {
                BrandBadge(100.dp, Modifier.padding(top = Spacing.lg).appear())
                Column(
                    Modifier
                        .padding(top = Spacing.xs)
                        .appear(Motion.STAGGER),
                    horizontalAlignment = Alignment.CenterHorizontally,
                    verticalArrangement = Arrangement.spacedBy(Spacing.xs),
                ) {
                    Text(
                        "Gift a Story, Share the Experience",
                        style = AppTheme.type.xlSemibold,
                        color = colors.foreground,
                        textAlign = TextAlign.Center,
                    )
                    Text(
                        "Send this book to a friend, they’ll get a free trial and exclusive perks just for joining through your link.",
                        style = AppTheme.type.base,
                        color = colors.foreground(0.7f),
                        textAlign = TextAlign.Center,
                    )
                }
                PerksCard(Modifier.appear(Motion.STAGGER * 2))
            }

            Row(
                Modifier
                    .padding(start = Spacing.md, end = Spacing.md, bottom = Spacing.xs)
                    .fillMaxWidth()
                    .height(48.dp)
                    .pressable {
                        val send = Intent(Intent.ACTION_SEND).apply {
                            type = "text/plain"
                            putExtra(Intent.EXTRA_TEXT, shareText)
                        }
                        context.startActivity(Intent.createChooser(send, null))
                    }
                    .background(colors.primary, CircleShape),
                horizontalArrangement = Arrangement.spacedBy(Spacing.xs, Alignment.CenterHorizontally),
                verticalAlignment = Alignment.CenterVertically,
            ) {
                Text("Send Link", style = AppTheme.type.smMedium, color = colors.primaryForeground)
                KitIcon("lucide-send", size = 16.dp, tint = colors.primaryForeground)
            }
        }
    }
}

@Composable
private fun PerksCard(modifier: Modifier = Modifier) {
    val colors = AppTheme.colors
    val shape = RoundedCornerShape(Radius.lg)
    Column(
        modifier
            .fillMaxWidth()
            .background(colors.card, shape)
            .border(0.5.dp, colors.border, shape)
            .padding(Spacing.md),
        verticalArrangement = Arrangement.spacedBy(Spacing.md),
    ) {
        Text("What They’ll Get?", style = AppTheme.type.lgMedium, color = colors.foreground)
        Column(verticalArrangement = Arrangement.spacedBy(Spacing.sm)) {
            perks.forEach { perk ->
                val tint = if (colors.isDark) perk.dark else perk.light
                Row(verticalAlignment = Alignment.CenterVertically, horizontalArrangement = Arrangement.spacedBy(Spacing.xs)) {
                    Box(Modifier.width(22.dp), contentAlignment = Alignment.Center) {
                        if (perk.icon == "percent") {
                            Icon(Icons.Rounded.Percent, contentDescription = null, tint = tint, modifier = Modifier.size(15.dp))
                        } else {
                            KitIcon(perk.icon, size = 15.dp, tint = tint)
                        }
                    }
                    Text(perk.text, style = AppTheme.type.sm, color = colors.foreground(0.9f))
                }
            }
        }
        Box(Modifier.fillMaxWidth().height(0.5.dp).background(colors.border))
        Text(
            "No credit card required to start. After the free trial, subscription continues at \$4.49/month (10% discount applied).",
            style = AppTheme.type.xs,
            color = colors.foreground(0.7f),
        )
    }
}

/** The brand logo on a dark disc inside a purple-to-magenta ring. */
@Composable
private fun BrandBadge(size: Dp, modifier: Modifier = Modifier) {
    val glow = p3(0.62f, 0.18f, 0.55f)
    Box(
        modifier
            .size(size)
            .shadow(18.dp, CircleShape, ambientColor = glow.copy(alpha = 0.35f), spotColor = glow.copy(alpha = 0.35f)),
        contentAlignment = Alignment.Center,
    ) {
        Box(
            Modifier
                .size(size)
                .background(
                    Brush.sweepGradient(
                        listOf(p3(0.35f, 0.18f, 0.45f), p3(0.62f, 0.18f, 0.55f), p3(0.45f, 0.16f, 0.25f), p3(0.35f, 0.18f, 0.45f))
                    ),
                    CircleShape,
                )
                .border(0.75.dp, Color.White.copy(alpha = 0.25f), CircleShape),
        )
        Box(Modifier.size(size * 0.6f).background(hexColor("#121316"), CircleShape))
        KitImage(
            "logo-icon",
            Modifier
                .offset(x = size * 0.02f, y = -size * 0.04f)
                .height(size * 0.56f),
            contentScale = ContentScale.Fit,
        )
    }
}
