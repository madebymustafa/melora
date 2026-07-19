package com.example.audiobook.feature.listentogether

import androidx.compose.animation.core.LinearOutSlowInEasing
import androidx.compose.animation.core.RepeatMode
import androidx.compose.animation.core.animateFloat
import androidx.compose.animation.core.infiniteRepeatable
import androidx.compose.animation.core.rememberInfiniteTransition
import androidx.compose.animation.core.tween
import androidx.compose.foundation.Canvas
import androidx.compose.foundation.background
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.Immutable
import androidx.compose.runtime.getValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.unit.Dp
import androidx.compose.ui.unit.dp
import com.example.audiobook.designsystem.AppTheme
import com.example.audiobook.designsystem.KitIcon
import com.example.audiobook.designsystem.components.Avatar
import com.example.audiobook.designsystem.pressable
import com.example.audiobook.designsystem.reduceMotion

/** A mock friend who can join a listening session. */
@Immutable
data class ListenFriend(
    val id: String,
    val name: String,
    val symbol: String,
    val image: String?,
) {
    companion object {
        val samples = listOf(
            ListenFriend("maya", "Maya Brooks", "person.fill", "avatar-person-01"),
            ListenFriend("theo", "Theo Walker", "figure.wave", "avatar-person-02"),
            ListenFriend("nora", "Nora Hayes", "bird.fill", "avatar-person-03"),
            ListenFriend("leo", "Leo Grant", "leaf.fill", "avatar-person-04"),
            ListenFriend("iris", "Iris Monroe", "moon.stars.fill", "avatar-person-05"),
        )

        fun byIds(ids: List<String>): List<ListenFriend> = ids.mapNotNull { id -> samples.firstOrNull { it.id == id } }
    }
}

/** Round avatar for a listening-session friend. */
@Composable
internal fun ListenerAvatar(friend: ListenFriend, size: Dp = 48.dp, modifier: Modifier = Modifier) {
    Avatar(image = friend.image, symbol = friend.symbol, size = size, modifier = modifier, seed = friend.id)
}

/** Green dot with an expanding ring, used for "listening now". */
@Composable
internal fun LiveDot(dotSize: Dp = 8.dp, modifier: Modifier = Modifier) {
    val color = AppTheme.colors.successBright
    val reduce = reduceMotion()
    val transition = rememberInfiniteTransition(label = "live")
    val pulse by transition.animateFloat(
        initialValue = 0f,
        targetValue = 1f,
        animationSpec = infiniteRepeatable(tween(1400, easing = LinearOutSlowInEasing), RepeatMode.Restart),
        label = "pulse",
    )
    Canvas(modifier.size(dotSize * 2.5f)) {
        val radius = dotSize.toPx() / 2
        if (!reduce) {
            drawCircle(color.copy(alpha = 0.5f * (1f - pulse)), radius = radius * (1f + 1.6f * pulse))
        }
        drawCircle(color, radius = radius)
    }
}

/** Sheet header: centered title with a round close button. */
@Composable
internal fun ListenSheetHeader(title: String, onClose: () -> Unit) {
    val colors = AppTheme.colors
    Box(Modifier.fillMaxWidth().height(56.dp).padding(horizontal = 16.dp), contentAlignment = Alignment.Center) {
        Text(
            title,
            style = AppTheme.type.smMedium,
            color = colors.foreground,
            textAlign = TextAlign.Center,
            modifier = Modifier.padding(horizontal = 40.dp),
        )
        Box(
            Modifier
                .align(Alignment.CenterEnd)
                .size(40.dp)
                .pressable(onClick = onClose)
                .background(colors.card, CircleShape),
            contentAlignment = Alignment.Center,
        ) {
            KitIcon("xmark", size = 14.dp, tint = colors.foreground)
        }
    }
}
