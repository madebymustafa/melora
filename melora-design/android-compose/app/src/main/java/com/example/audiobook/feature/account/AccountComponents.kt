package com.example.audiobook.feature.account

import android.content.Context
import android.content.Intent
import android.net.Uri
import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.ColumnScope
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.defaultMinSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material3.Switch
import androidx.compose.material3.SwitchDefaults
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.hapticfeedback.HapticFeedbackType
import androidx.compose.ui.platform.LocalHapticFeedback
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.unit.dp
import com.example.audiobook.designsystem.AppTheme
import com.example.audiobook.designsystem.KitIcon
import com.example.audiobook.designsystem.Radius
import com.example.audiobook.designsystem.Spacing
import com.example.audiobook.designsystem.p3
import com.example.audiobook.designsystem.pressable

// Shared building blocks for the Account screens.

/** Rounded themed container that groups rows. */
@Composable
internal fun AccountCard(modifier: Modifier = Modifier, content: @Composable ColumnScope.() -> Unit) {
    val shape = RoundedCornerShape(Radius.lg)
    Column(
        modifier
            .fillMaxWidth()
            .background(AppTheme.colors.card, shape)
            .border(0.5.dp, AppTheme.colors.border, shape),
        content = content,
    )
}

/** Hairline separator between rows inside an [AccountCard]. */
@Composable
internal fun AccountDivider(inset: Boolean = true) {
    Box(
        Modifier
            .padding(horizontal = if (inset) Spacing.md else 0.dp)
            .fillMaxWidth()
            .height(0.5.dp)
            .background(if (inset) AppTheme.colors.border.copy(alpha = 0.6f) else AppTheme.colors.border),
    )
}

/** Standard row content: optional icon, title, trailing value, badge and chevron. */
@Composable
internal fun AccountRowLabel(
    title: String,
    icon: String? = null,
    value: String? = null,
    badge: Int? = null,
    showsChevron: Boolean = true,
) {
    val tint = AppTheme.colors.foreground(0.7f)
    Row(
        Modifier
            .fillMaxWidth()
            .padding(vertical = Spacing.sm),
        verticalAlignment = Alignment.CenterVertically,
        horizontalArrangement = Arrangement.spacedBy(Spacing.md),
    ) {
        if (icon != null) KitIcon("lucide-$icon", size = 20.dp, tint = tint)
        Text(title, style = AppTheme.type.base, color = tint, modifier = Modifier.weight(1f))
        if (value != null) {
            Text(value, style = AppTheme.type.base, color = AppTheme.colors.foregroundMuted, maxLines = 1, overflow = TextOverflow.Ellipsis)
        }
        if (badge != null && badge > 0) {
            Box(
                Modifier
                    .defaultMinSize(20.dp, 20.dp)
                    .background(if (AppTheme.colors.isDark) p3(0.98f, 0.44f, 0.52f) else p3(0.86f, 0.15f, 0.15f), CircleShape)
                    .padding(horizontal = Spacing.xxs),
                contentAlignment = Alignment.Center,
            ) {
                Text("$badge", style = AppTheme.type.xsMedium, color = Color.White)
            }
        }
        if (showsChevron) KitIcon("lucide-chevron-right", size = 20.dp, tint = tint)
    }
}

/** Tappable [AccountRowLabel]. */
@Composable
internal fun AccountRow(
    title: String,
    icon: String? = null,
    badge: Int? = null,
    showsChevron: Boolean = true,
    onClick: () -> Unit,
) {
    Box(Modifier.pressable(onClick = onClick)) {
        AccountRowLabel(title = title, icon = icon, badge = badge, showsChevron = showsChevron)
    }
}

/** Row with a native switch and an optional caption. */
@Composable
internal fun AccountToggleRow(title: String, checked: Boolean, onCheckedChange: (Boolean) -> Unit, subtitle: String? = null) {
    val haptics = LocalHapticFeedback.current
    Row(
        Modifier
            .fillMaxWidth()
            .padding(vertical = Spacing.sm),
        verticalAlignment = Alignment.CenterVertically,
    ) {
        Column(Modifier.weight(1f), verticalArrangement = Arrangement.spacedBy(Spacing.xxs)) {
            Text(title, style = AppTheme.type.base, color = AppTheme.colors.foreground(0.7f))
            if (subtitle != null) Text(subtitle, style = AppTheme.type.xs, color = AppTheme.colors.foregroundMuted)
        }
        Spacer(Modifier.width(Spacing.sm))
        KitSwitch(checked) {
            haptics.performHapticFeedback(if (it) HapticFeedbackType.ToggleOn else HapticFeedbackType.ToggleOff)
            onCheckedChange(it)
        }
    }
}

/** Material 3 switch in the kit's colors (vivid green when on). */
@Composable
internal fun KitSwitch(checked: Boolean, onCheckedChange: (Boolean) -> Unit) {
    val colors = AppTheme.colors
    Switch(
        checked = checked,
        onCheckedChange = onCheckedChange,
        colors = SwitchDefaults.colors(
            checkedThumbColor = Color.White,
            checkedTrackColor = colors.successBright,
            checkedBorderColor = Color.Transparent,
            uncheckedThumbColor = colors.foreground(0.6f),
            uncheckedTrackColor = colors.muted,
            uncheckedBorderColor = colors.border,
        ),
    )
}

/** Footnote shown below a card. */
@Composable
internal fun AccountFootnote(text: String, modifier: Modifier = Modifier) {
    Text(
        text,
        style = AppTheme.type.xs,
        color = AppTheme.colors.foregroundMuted,
        modifier = modifier.padding(horizontal = Spacing.xs),
    )
}

/** Small "Get 35%" capsule: flat rose pill with a gift icon. */
@Composable
internal fun PremiumBadge(title: String, onClick: () -> Unit) {
    val dark = AppTheme.colors.isDark
    val ink = if (dark) Color.White else p3(0.62f, 0.07f, 0.22f)
    Row(
        Modifier
            .pressable(onClick = onClick)
            .background(if (dark) p3(0.89f, 0.11f, 0.27f) else p3(0.98f, 0.44f, 0.52f), CircleShape)
            .padding(horizontal = 6.dp, vertical = Spacing.xxs),
        verticalAlignment = Alignment.CenterVertically,
        horizontalArrangement = Arrangement.spacedBy(Spacing.xxs),
    ) {
        KitIcon("icon-gift", size = 14.dp, tint = ink)
        Text(title, style = AppTheme.type.xs, color = ink)
    }
}

/** Opens a web page in the browser. */
internal fun openUrl(context: Context, url: String) {
    runCatching {
        context.startActivity(Intent(Intent.ACTION_VIEW, Uri.parse(url)).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK))
    }
}

/** Opens the mail app addressed to support. */
internal fun mailSupport(context: Context) {
    runCatching {
        context.startActivity(
            Intent(Intent.ACTION_SENDTO, Uri.parse("mailto:support@example.com")).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
        )
    }
}
