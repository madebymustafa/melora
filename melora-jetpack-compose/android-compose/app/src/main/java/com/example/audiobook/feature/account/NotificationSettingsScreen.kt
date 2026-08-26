package com.example.audiobook.feature.account

import android.content.Context
import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.PaddingValues
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.hapticfeedback.HapticFeedbackType
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.platform.LocalHapticFeedback
import androidx.compose.ui.unit.dp
import androidx.core.content.edit
import com.example.audiobook.designsystem.AppTheme
import com.example.audiobook.designsystem.Motion
import com.example.audiobook.designsystem.Radius
import com.example.audiobook.designsystem.Spacing
import com.example.audiobook.designsystem.appear
import com.example.audiobook.designsystem.components.AppScreen
import com.example.audiobook.designsystem.components.TitleStyle
import com.example.audiobook.designsystem.pressable

private val notificationKinds = listOf(
    "releases" to "New Releases",
    "likes" to "Likes & Comments",
    "friends" to "Friend Activity",
    "recommendations" to "Book Recommendations",
    "daily" to "Daily Reminders",
    "progress" to "Progress & Milestones",
    "goal" to "Reading Goal",
)

/** Notification toggles in one card with a reset action. */
@Composable
fun NotificationSettingsScreen() {
    val context = LocalContext.current
    val haptics = LocalHapticFeedback.current
    val prefs = remember { context.applicationContext.getSharedPreferences("preferences", Context.MODE_PRIVATE) }
    // Keys of the notifications the user turned off.
    var disabled by remember {
        mutableStateOf(prefs.getString("notifications.disabled", "").orEmpty().split(",").filter { it.isNotEmpty() }.toSet())
    }
    fun update(value: Set<String>) {
        disabled = value
        prefs.edit { putString("notifications.disabled", value.sorted().joinToString(",")) }
    }

    AppScreen(title = "Notifications", titleStyle = TitleStyle.Inline) { padding ->
        LazyColumn(
            Modifier.fillMaxSize(),
            contentPadding = PaddingValues(
                top = padding.calculateTopPadding() + Spacing.sm,
                bottom = padding.calculateBottomPadding() + Spacing.sm,
                start = Spacing.md,
                end = Spacing.md,
            ),
            verticalArrangement = Arrangement.spacedBy(Spacing.md),
        ) {
            item {
                AccountCard(Modifier.appear()) {
                    Column(Modifier.padding(horizontal = Spacing.md, vertical = Spacing.xxs)) {
                        notificationKinds.forEach { (id, title) ->
                            AccountToggleRow(
                                title = title,
                                checked = id !in disabled,
                                onCheckedChange = { on -> update(if (on) disabled - id else disabled + id) },
                            )
                        }
                    }
                }
            }
            item {
                Column(Modifier.appear(Motion.STAGGER), verticalArrangement = Arrangement.spacedBy(Spacing.xs)) {
                    val shape = RoundedCornerShape(Radius.lg)
                    Box(
                        Modifier
                            .fillMaxWidth()
                            .height(48.dp)
                            .pressable {
                                update(emptySet())
                                haptics.performHapticFeedback(HapticFeedbackType.Confirm)
                            }
                            .background(AppTheme.colors.card, shape)
                            .border(0.5.dp, AppTheme.colors.border, shape)
                            .padding(horizontal = Spacing.md),
                        contentAlignment = Alignment.CenterStart,
                    ) {
                        Text("Reset notification settings", style = AppTheme.type.base, color = AppTheme.colors.destructive)
                    }
                    AccountFootnote("Reset all notifications to default.")
                }
            }
        }
    }
}
