package com.example.audiobook.widget

import android.content.Context
import android.content.Intent
import android.net.Uri
import androidx.compose.runtime.Composable
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.unit.DpSize
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import androidx.glance.ColorFilter
import androidx.glance.GlanceId
import androidx.glance.GlanceModifier
import androidx.glance.Image
import androidx.glance.ImageProvider
import androidx.glance.LocalSize
import androidx.glance.action.clickable
import androidx.glance.appwidget.GlanceAppWidget
import androidx.glance.appwidget.GlanceAppWidgetReceiver
import androidx.glance.appwidget.LinearProgressIndicator
import androidx.glance.appwidget.SizeMode
import androidx.glance.appwidget.action.actionStartActivity
import androidx.glance.appwidget.cornerRadius
import androidx.glance.appwidget.provideContent
import androidx.glance.background
import androidx.glance.layout.Alignment
import androidx.glance.layout.Box
import androidx.glance.layout.Column
import androidx.glance.layout.ContentScale
import androidx.glance.layout.Row
import androidx.glance.layout.Spacer
import androidx.glance.layout.fillMaxSize
import androidx.glance.layout.fillMaxWidth
import androidx.glance.layout.height
import androidx.glance.layout.padding
import androidx.glance.layout.size
import androidx.glance.layout.width
import androidx.glance.text.FontWeight
import androidx.glance.text.Text
import androidx.glance.text.TextAlign
import androidx.glance.text.TextStyle
import androidx.glance.unit.ColorProvider
import com.example.audiobook.MainActivity
import com.example.audiobook.R
import com.example.audiobook.SharedDrawables
import com.example.audiobook.core.AppServices
import com.example.audiobook.core.Book

/**
 * Home screen widget: the book in progress with cover, title, time left,
 * progress and a Listen button. Tapping opens the player; Listen starts playback.
 *
 * Small (2×2): full-bleed cover with a dark fade. Medium (4×2): cover on the
 * left, details and Listen on the right.
 */
class ContinueListeningWidget : GlanceAppWidget() {

    override val sizeMode = SizeMode.Responsive(setOf(SMALL, MEDIUM))

    override suspend fun provideGlance(context: Context, id: GlanceId) {
        AppServices.init(context)
        val snapshot = WidgetUpdater.load(context) ?: defaultSnapshot()
        val book = snapshot?.let { AppServices.repository.book(it.bookId) }
        val author = book?.let { AppServices.repository.author(it.authorId)?.name }.orEmpty()
        provideContent {
            if (book == null || snapshot == null) Empty()
            else if (LocalSize.current.width >= MEDIUM.width) Medium(book, author, snapshot)
            else Small(book, snapshot)
        }
    }

    /** Before anything has played, show the user's most recent book (mock progress). */
    private fun defaultSnapshot(): WidgetSnapshot? {
        val repo = AppServices.repository
        val id = repo.user.progress.keys.sorted().firstOrNull() ?: return null
        val book = repo.book(id) ?: return null
        val listened = repo.user.progress[id] ?: 0
        val progress = (listened.toFloat() / book.durationSeconds).coerceIn(0f, 1f)
        return WidgetSnapshot(id, book.chapters.firstOrNull()?.title.orEmpty(), progress, book.durationSeconds - listened, false)
    }

    companion object {
        val SMALL = DpSize(110.dp, 110.dp)
        val MEDIUM = DpSize(250.dp, 110.dp)
    }
}

class ContinueListeningWidgetReceiver : GlanceAppWidgetReceiver() {
    override val glanceAppWidget: GlanceAppWidget = ContinueListeningWidget()
}

private val white = ColorProvider(Color.White)
private val whiteMuted = ColorProvider(Color.White.copy(alpha = 0.72f))

private fun link(context: Context, host: String) =
    Intent(Intent.ACTION_VIEW, Uri.parse("audiobook://$host"), context, MainActivity::class.java)

@Composable
private fun Small(book: Book, s: WidgetSnapshot) {
    val context = androidx.glance.LocalContext.current
    Box(
        GlanceModifier.fillMaxSize().cornerRadius(22.dp).background(Color(0xFF121316))
            .clickable(actionStartActivity(link(context, "player"))),
    ) {
        Image(
            ImageProvider(SharedDrawables.byName[book.coverImage] ?: R.drawable.logo_icon),
            contentDescription = null,
            contentScale = ContentScale.Crop,
            modifier = GlanceModifier.fillMaxSize(),
        )
        Image(
            ImageProvider(R.drawable.widget_fade),
            contentDescription = null,
            contentScale = ContentScale.FillBounds,
            modifier = GlanceModifier.fillMaxSize(),
        )
        Column(GlanceModifier.fillMaxSize().padding(12.dp)) {
            Row(GlanceModifier.fillMaxWidth(), horizontalAlignment = Alignment.End) {
                PlayButton(s.isPlaying, 32)
            }
            Spacer(GlanceModifier.defaultWeight())
            Text(book.title, maxLines = 1, style = TextStyle(color = white, fontSize = 14.sp, fontWeight = FontWeight.Medium))
            Text(timeLeft(s.secondsLeft), maxLines = 1, style = TextStyle(color = whiteMuted, fontSize = 11.sp))
            Spacer(GlanceModifier.height(6.dp))
            Progress(s.progress)
        }
    }
}

@Composable
private fun Medium(book: Book, author: String, s: WidgetSnapshot) {
    val context = androidx.glance.LocalContext.current
    Row(
        GlanceModifier.fillMaxSize().cornerRadius(22.dp).background(Color(0xFF1C1D20)).padding(12.dp)
            .clickable(actionStartActivity(link(context, "player"))),
        verticalAlignment = Alignment.CenterVertically,
    ) {
        Image(
            ImageProvider(SharedDrawables.byName[book.coverImage] ?: R.drawable.logo_icon),
            contentDescription = null,
            contentScale = ContentScale.Crop,
            modifier = GlanceModifier.size(110.dp).cornerRadius(12.dp),
        )
        Spacer(GlanceModifier.width(14.dp))
        Column(GlanceModifier.defaultWeight().fillMaxSize()) {
            Text("Continue Listening", style = TextStyle(color = ColorProvider(Color.White.copy(alpha = 0.6f)), fontSize = 11.sp, fontWeight = FontWeight.Medium))
            Spacer(GlanceModifier.height(4.dp))
            Text(book.title, maxLines = 1, style = TextStyle(color = white, fontSize = 16.sp, fontWeight = FontWeight.Medium))
            Text(author, maxLines = 1, style = TextStyle(color = whiteMuted, fontSize = 12.sp))
            Spacer(GlanceModifier.defaultWeight())
            Progress(s.progress)
            Spacer(GlanceModifier.height(8.dp))
            Row(GlanceModifier.fillMaxWidth(), verticalAlignment = Alignment.CenterVertically) {
                Text(timeLeft(s.secondsLeft), style = TextStyle(color = whiteMuted, fontSize = 11.sp, fontWeight = FontWeight.Medium), modifier = GlanceModifier.defaultWeight())
                Row(
                    GlanceModifier.height(28.dp).cornerRadius(14.dp).background(Color.White).padding(horizontal = 12.dp)
                        .clickable(actionStartActivity(link(context, "play"))),
                    verticalAlignment = Alignment.CenterVertically,
                ) {
                    Image(
                        ImageProvider(if (s.isPlaying) R.drawable.icon_pause_solid else R.drawable.icon_play_solid),
                        contentDescription = null,
                        colorFilter = ColorFilter.tint(ColorProvider(Color.Black)),
                        modifier = GlanceModifier.size(12.dp),
                    )
                    Spacer(GlanceModifier.width(4.dp))
                    Text(if (s.isPlaying) "Playing" else "Listen", style = TextStyle(color = ColorProvider(Color.Black), fontSize = 12.sp, fontWeight = FontWeight.Medium))
                }
            }
        }
    }
}

@Composable
private fun PlayButton(isPlaying: Boolean, size: Int) {
    val context = androidx.glance.LocalContext.current
    Box(
        GlanceModifier.size(size.dp).cornerRadius((size / 2).dp).background(Color.White)
            .clickable(actionStartActivity(link(context, "play"))),
        contentAlignment = Alignment.Center,
    ) {
        Image(
            ImageProvider(if (isPlaying) R.drawable.icon_pause_solid else R.drawable.icon_play_solid),
            contentDescription = if (isPlaying) "Pause" else "Listen",
            colorFilter = ColorFilter.tint(ColorProvider(Color.Black)),
            modifier = GlanceModifier.size((size * 0.45).dp),
        )
    }
}

@Composable
private fun Progress(value: Float) {
    LinearProgressIndicator(
        progress = value,
        modifier = GlanceModifier.fillMaxWidth().height(4.dp).cornerRadius(2.dp),
        color = white,
        backgroundColor = ColorProvider(Color.White.copy(alpha = 0.25f)),
    )
}

@Composable
private fun Empty() {
    Column(
        GlanceModifier.fillMaxSize().cornerRadius(22.dp).background(Color(0xFF121316)).padding(12.dp),
        verticalAlignment = Alignment.CenterVertically,
        horizontalAlignment = Alignment.CenterHorizontally,
    ) {
        Image(ImageProvider(R.drawable.logo_icon), contentDescription = null, modifier = GlanceModifier.size(32.dp))
        Spacer(GlanceModifier.height(8.dp))
        Text(
            "Start a book to see it here",
            style = TextStyle(color = whiteMuted, fontSize = 12.sp, fontWeight = FontWeight.Medium, textAlign = TextAlign.Center),
        )
    }
}

private fun timeLeft(seconds: Int): String {
    val h = seconds / 3600
    val m = (seconds % 3600) / 60
    return if (h > 0) "${h}h ${m}m left" else "${m}m left"
}
