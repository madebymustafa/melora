package com.example.audiobook.feature.explore

import android.content.Context
import android.content.Intent
import androidx.compose.foundation.Canvas
import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.ColumnScope
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.RowScope
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.offset
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material3.DropdownMenu
import androidx.compose.material3.DropdownMenuItem
import androidx.compose.material3.LinearProgressIndicator
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.alpha
import androidx.compose.ui.draw.drawBehind
import androidx.compose.ui.geometry.CornerRadius
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.geometry.Size
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.PathEffect
import androidx.compose.ui.graphics.StrokeCap
import androidx.compose.ui.graphics.drawscope.Stroke
import androidx.compose.ui.semantics.contentDescription
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.text.TextStyle
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.Dp
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import com.example.audiobook.app.LocalNavigator
import com.example.audiobook.app.MessagesRoute
import com.example.audiobook.app.Screen
import com.example.audiobook.designsystem.AppTheme
import com.example.audiobook.designsystem.KitIcon
import com.example.audiobook.designsystem.Spacing
import com.example.audiobook.designsystem.components.ToolbarIcon
import com.example.audiobook.designsystem.pressable
import com.example.audiobook.feature.notifications.NotificationsScreen

/** Notifications list opened from the tab toolbars. */
internal data object InboxNotificationsRoute : Screen {
    @Composable override fun Content() = NotificationsScreen()
}

/** Messages and notifications buttons shown in the Explore and Bookshelf toolbars. */
@Composable
internal fun RowScope.InboxToolbarActions() {
    val navigator = LocalNavigator.current
    ToolbarIcon("envelope", contentDescription = "Messages", size = 17.dp) { navigator.push(MessagesRoute) }
    Box {
        ToolbarIcon("bell", contentDescription = "Notifications", size = 17.dp) { navigator.push(InboxNotificationsRoute) }
        Box(
            Modifier
                .align(Alignment.TopEnd)
                .offset(x = (-14).dp, y = 14.dp)
                .size(4.dp)
                .background(AppTheme.colors.destructive, CircleShape)
        )
    }
}

/** 11 pt medium caption used for durations under result rows. */
internal val captionStyle = TextStyle(fontSize = 11.sp, fontWeight = FontWeight.Medium, lineHeight = 14.sp)

/** Filter and sort controls shown above a results list. */
@Composable
internal fun ExploreToolbar(onFilter: () -> Unit, onSort: () -> Unit, modifier: Modifier = Modifier) {
    val tint = AppTheme.colors.foreground(0.9f)
    Row(modifier.fillMaxWidth().height(16.dp), verticalAlignment = Alignment.CenterVertically) {
        Row(
            Modifier.pressable(onClick = onFilter),
            horizontalArrangement = Arrangement.spacedBy(Spacing.xs),
            verticalAlignment = Alignment.CenterVertically,
        ) {
            KitIcon("icon-filter", size = 16.dp, tint = tint)
            Text("Filter", style = AppTheme.type.smMedium, color = tint)
        }
        Spacer(Modifier.weight(1f))
        KitIcon(
            "icon-sort", size = 16.dp, tint = tint,
            modifier = Modifier.semantics { contentDescription = "Sort" }.pressable(onClick = onSort),
        )
    }
}

/** A menu entry for [MoreMenuIcon]. */
internal data class MoreAction(val title: String, val icon: String, val destructive: Boolean = false, val onClick: () -> Unit)

/** Small vertical "more" glyph that opens a menu of [actions]. */
@Composable
internal fun MoreMenuIcon(actions: List<MoreAction>, size: Dp = 12.dp) {
    var open by remember { mutableStateOf(false) }
    Box {
        Box(
            Modifier
                .semantics { contentDescription = "More" }
                .pressable { open = true }
                .padding(4.dp)
        ) {
            KitIcon("icon-ellipsis-vertical", size = size, tint = AppTheme.colors.foreground(0.9f))
        }
        ShelfDropdown(open, onDismiss = { open = false }, actions = actions)
    }
}

/** Dropdown menu styled with the kit tokens. */
@Composable
internal fun ShelfDropdown(expanded: Boolean, onDismiss: () -> Unit, actions: List<MoreAction>) {
    val colors = AppTheme.colors
    DropdownMenu(expanded = expanded, onDismissRequest = onDismiss, containerColor = colors.elevated) {
        actions.forEach { action ->
            val tint = if (action.destructive) colors.destructive else colors.foreground
            DropdownMenuItem(
                text = { Text(action.title, style = AppTheme.type.base, color = tint) },
                leadingIcon = { KitIcon(action.icon, size = 18.dp, tint = tint) },
                onClick = { onDismiss(); action.onClick() },
            )
        }
    }
}

/**
 * Result row chrome: leading visual, content column and a hairline divider
 * that starts at the content edge.
 */
@Composable
internal fun ExploreRow(
    modifier: Modifier = Modifier,
    spacing: Dp = Spacing.xxs,
    showsDivider: Boolean = true,
    leading: @Composable () -> Unit,
    content: @Composable ColumnScope.() -> Unit,
) {
    val border = AppTheme.colors.border
    Row(
        modifier
            .fillMaxWidth()
            .drawBehind {
                if (showsDivider) {
                    val h = 0.5.dp.toPx()
                    drawRect(border, topLeft = Offset(80.dp.toPx(), size.height - h), size = Size(size.width - 80.dp.toPx(), h))
                }
            }
            .padding(vertical = Spacing.sm),
        horizontalArrangement = Arrangement.spacedBy(Spacing.md),
        verticalAlignment = Alignment.CenterVertically,
    ) {
        leading()
        Column(Modifier.weight(1f), verticalArrangement = Arrangement.spacedBy(spacing), content = content)
    }
}

/** Title line with a trailing more menu. */
@Composable
internal fun ExploreTitleLine(actions: List<MoreAction>, iconSize: Dp = 12.dp, title: @Composable RowScope.() -> Unit) {
    Row(verticalAlignment = Alignment.CenterVertically, horizontalArrangement = Arrangement.spacedBy(Spacing.md)) {
        Row(Modifier.weight(1f), verticalAlignment = Alignment.CenterVertically, content = title)
        MoreMenuIcon(actions, iconSize)
    }
}

/** Capsule button used in the empty states and sheets. */
@Composable
internal fun ExplorePillButton(
    title: String,
    modifier: Modifier = Modifier,
    height: Dp = 40.dp,
    fillsWidth: Boolean = false,
    onClick: () -> Unit,
) {
    val colors = AppTheme.colors
    Box(
        modifier
            .then(if (fillsWidth) Modifier.fillMaxWidth() else Modifier)
            .height(height)
            .pressable(onClick = onClick)
            .background(colors.primary, CircleShape)
            .padding(horizontal = Spacing.lg),
        contentAlignment = Alignment.Center,
    ) {
        Text(title, style = AppTheme.type.baseMedium, color = colors.primaryForeground)
    }
}

/** Native progress bar (100 pt wide) used under in-progress book rows. */
@Composable
internal fun ExploreProgressBar(fraction: Float, modifier: Modifier = Modifier) {
    LinearProgressIndicator(
        progress = { fraction.coerceIn(0f, 1f) },
        modifier = modifier.width(100.dp),
        color = AppTheme.colors.primary,
        trackColor = AppTheme.colors.foreground(0.15f),
        strokeCap = StrokeCap.Round,
        gapSize = 0.dp,
        drawStopIndicator = {},
    )
}

/** Solid verified seal with the check cut out, as drawn for authors and narrators. */
@Composable
internal fun PersonVerifiedBadge(size: Dp = 18.dp) {
    Box(Modifier.semantics { contentDescription = "Verified" }, contentAlignment = Alignment.Center) {
        KitIcon("icon-badge-check", size = size, tint = AppTheme.colors.foreground)
        KitIcon("icon-check", size = size * 0.5f, tint = AppTheme.colors.background)
    }
}

/** Translucent "Series" tag drawn over cover art. */
@Composable
internal fun SeriesTag(modifier: Modifier = Modifier) {
    Box(
        modifier
            .height(20.dp)
            .background(Color.Black.copy(alpha = 0.35f), CircleShape)
            .border(0.5.dp, Color.White.copy(alpha = 0.2f), CircleShape)
            .padding(horizontal = Spacing.xs),
        contentAlignment = Alignment.Center,
    ) {
        Text("Series", style = captionStyle, color = Color.White)
    }
}

/** Stacked placeholder cards shown when a search or shelf has nothing to show. */
@Composable
internal fun ExploreEmptyIllustration(frontIcon: String? = null, modifier: Modifier = Modifier) {
    Box(modifier.size(342.dp, 149.dp)) {
        illustrationCards.forEach { card -> IllustrationCard(card, frontIcon) }
    }
}

private class IllustrationCardSpec(
    val x: Float, val y: Float, val w: Float, val h: Float,
    val icon: Float, val iconX: Float, val iconY: Float,
    val barX: Float, val barY: Float, val barH: Float, val bar1: Float, val bar2: Float,
    val isFront: Boolean, val opacity: Float,
)

private val illustrationCards = listOf(
    IllustrationCardSpec(100.5f, -5.5f, 140.9f, 47.7f, 19.9f, 11.6f, 13.1f, 40.9f, 14.8f, 5.7f, 46.6f, 80.6f, false, 0.45f),
    IllustrationCardSpec(85.6f, 17.7f, 170.7f, 57.8f, 20.1f, 15.8f, 16.4f, 49.5f, 17.9f, 6.9f, 56.4f, 97.7f, false, 1f),
    IllustrationCardSpec(85.6f, 92f, 170.7f, 57.8f, 20.1f, 18.8f, 18f, 49.5f, 17.9f, 6.9f, 56.4f, 97.7f, false, 1f),
    IllustrationCardSpec(66.5f, 48.3f, 208.9f, 70.7f, 21.3f, 24.4f, 24.7f, 66f, 21.9f, 8.4f, 69f, 119.5f, true, 1f),
)

@Composable
private fun IllustrationCard(card: IllustrationCardSpec, frontIcon: String?) {
    val colors = AppTheme.colors
    val shape = RoundedCornerShape((card.h * 0.3f).dp)
    Box(
        Modifier
            .offset(card.x.dp, card.y.dp)
            .size(card.w.dp, card.h.dp)
            .alpha(card.opacity)
            .background(if (card.isFront) colors.background else colors.elevated, shape)
            .border(0.5.dp, colors.border, shape)
    ) {
        if (card.isFront && frontIcon != null) {
            KitIcon(
                frontIcon, size = card.icon.dp, tint = colors.foreground(0.5f),
                modifier = Modifier.offset(card.iconX.dp, card.iconY.dp),
            )
        } else {
            val dash = colors.foreground(0.35f)
            Canvas(Modifier.offset(card.iconX.dp, card.iconY.dp).size((card.icon * 0.85f).dp)) {
                val stroke = 1.5.dp.toPx()
                drawRoundRect(
                    color = dash,
                    topLeft = Offset(stroke / 2, stroke / 2),
                    size = Size(size.width - stroke, size.height - stroke),
                    cornerRadius = CornerRadius(4.dp.toPx()),
                    style = Stroke(stroke, pathEffect = PathEffect.dashPathEffect(floatArrayOf(3.dp.toPx(), 3.dp.toPx()))),
                )
            }
        }
        Column(
            Modifier.offset(card.barX.dp, card.barY.dp),
            verticalArrangement = Arrangement.spacedBy((card.barH * 1.2f).dp),
        ) {
            Box(Modifier.size(card.bar1.dp, card.barH.dp).background(colors.foreground(0.12f), CircleShape))
            Box(Modifier.size(card.bar2.dp, card.barH.dp).background(colors.foreground(0.08f), CircleShape))
        }
    }
}

/** Opens the system share sheet with [text]. */
internal fun shareText(context: Context, text: String) {
    val send = Intent(Intent.ACTION_SEND).apply {
        type = "text/plain"
        putExtra(Intent.EXTRA_TEXT, text)
    }
    context.startActivity(Intent.createChooser(send, null))
}
