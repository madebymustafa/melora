package com.example.audiobook.feature.account

import com.example.audiobook.designsystem.components.AppSlider
import android.app.Activity
import android.content.Context
import android.content.ContextWrapper
import android.view.WindowManager
import androidx.compose.animation.core.animateFloatAsState
import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.PaddingValues
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.defaultMinSize
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.material3.DropdownMenu
import androidx.compose.material3.DropdownMenuItem
import androidx.compose.material3.SliderDefaults
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.alpha
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.hapticfeedback.HapticFeedbackType
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.platform.LocalHapticFeedback
import androidx.compose.ui.unit.dp
import androidx.core.content.edit
import com.example.audiobook.core.AppServices
import com.example.audiobook.designsystem.Appearance
import com.example.audiobook.designsystem.AppTheme
import com.example.audiobook.designsystem.KitIcon
import com.example.audiobook.designsystem.Motion
import com.example.audiobook.designsystem.Spacing
import com.example.audiobook.designsystem.appear
import com.example.audiobook.designsystem.components.AppScreen
import com.example.audiobook.designsystem.components.TitleStyle
import com.example.audiobook.designsystem.hexColor
import com.example.audiobook.designsystem.pressable
import com.example.audiobook.feature.profile.SegmentedPicker

/** Accent swatches (Tailwind 500 hues), two rows of eight. */
private val accents = listOf(
    "#F43F5E", "#F97316", "#F59E0B", "#EAB308", "#84CC16", "#22C55E", "#10B981", "#14B8A6",
    "#06B6D4", "#0EA5E9", "#3B82F6", "#8B5CF6", "#A855F7", "#D946EF", "#EC4899", "#EF4444",
).map { hexColor(it) }

private val skips = listOf(10, 15, 30, 45, 60)
private val languages = listOf("English", "Español", "Deutsch", "Français", "Türkçe")

/** Theme choices in the order of the segmented control. */
private val themes = listOf(Appearance.Dark to "Dark", Appearance.Light to "Light", Appearance.System to "System")

/** Small persisted preferences (accent, brightness, text size, playback skip, language, downloads). */
private class PreferenceStore(context: Context) {
    private val prefs = context.getSharedPreferences("preferences", Context.MODE_PRIVATE)
    var accentEnabled by mutableStateOf(prefs.getBoolean("accentEnabled", true))
    var accentIndex by mutableStateOf(prefs.getInt("accentIndex", 0))
    var brightnessAuto by mutableStateOf(prefs.getBoolean("brightnessAuto", true))
    var brightness by mutableStateOf(prefs.getFloat("brightness", 0.5f))
    var textSize by mutableStateOf(prefs.getFloat("textSize", 0.25f))
    var skipForward by mutableStateOf(prefs.getInt("skipForward", 15))
    var skipBackward by mutableStateOf(prefs.getInt("skipBackward", 15))
    var language by mutableStateOf(prefs.getString("language", "English") ?: "English")
    var mobileData by mutableStateOf(prefs.getBoolean("mobileData", false))

    fun save() = prefs.edit {
        putBoolean("accentEnabled", accentEnabled)
        putInt("accentIndex", accentIndex)
        putBoolean("brightnessAuto", brightnessAuto)
        putFloat("brightness", brightness)
        putFloat("textSize", textSize)
        putInt("skipForward", skipForward)
        putInt("skipBackward", skipBackward)
        putString("language", language)
        putBoolean("mobileData", mobileData)
    }
}

private tailrec fun Context.findActivity(): Activity? = when (this) {
    is Activity -> this
    is ContextWrapper -> baseContext.findActivity()
    else -> null
}

/** Appearance, accent, brightness, text size, playback skip, language and download preferences. */
@Composable
fun PreferencesScreen() {
    val context = LocalContext.current
    val store = remember { PreferenceStore(context.applicationContext) }
    val settings = AppServices.settings

    // Screen brightness follows the slider while Auto is off.
    LaunchedEffect(store.brightness, store.brightnessAuto) {
        context.findActivity()?.window?.let { window ->
            window.attributes = window.attributes.apply {
                screenBrightness = if (store.brightnessAuto) WindowManager.LayoutParams.BRIGHTNESS_OVERRIDE_NONE
                else store.brightness.coerceIn(0.01f, 1f)
            }
        }
    }

    AppScreen(title = "Preferences", titleStyle = TitleStyle.Inline) { padding ->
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
                    Column(Modifier.padding(horizontal = Spacing.md)) {
                        Row(
                            Modifier
                                .fillMaxWidth()
                                .defaultMinSize(minHeight = 60.dp),
                            verticalAlignment = Alignment.CenterVertically,
                        ) {
                            RowTitle("Theme", Modifier.weight(1f))
                            SegmentedPicker(
                                options = themes.map { it.second },
                                selectedIndex = themes.indexOfFirst { it.first == settings.appearance },
                                onSelect = { settings.updateAppearance(themes[it].first) },
                                modifier = Modifier.width(220.dp),
                            )
                        }
                        AccountDivider(inset = false)
                        AccentRow(store)
                        AccountDivider(inset = false)
                        SliderRow(
                            value = store.brightness,
                            onValue = { store.brightness = it; store.save() },
                            enabled = !store.brightnessAuto,
                            lowIcon = "lucide-sun-dim",
                            highIcon = "lucide-sun",
                        ) {
                            RowTitle("Brightness", Modifier.weight(1f))
                            Text("Auto", style = AppTheme.type.xs, color = AppTheme.colors.foreground(0.7f))
                            Spacer(Modifier.width(Spacing.xs))
                            KitSwitch(store.brightnessAuto) { store.brightnessAuto = it; store.save() }
                        }
                        AccountDivider(inset = false)
                        SliderRow(
                            value = store.textSize,
                            onValue = { store.textSize = it; store.save() },
                            enabled = true,
                            lowIcon = "lucide-a-arrow-down",
                            highIcon = "lucide-a-arrow-up",
                        ) {
                            RowTitle("Text Size", Modifier.weight(1f))
                        }
                    }
                }
            }
            item {
                AccountCard(Modifier.appear(Motion.STAGGER)) {
                    Column(Modifier.padding(horizontal = Spacing.md)) {
                        MenuRow("Skip Forward", store.skipForward, skips, label = { "$it Seconds" }) {
                            store.skipForward = it; store.save()
                        }
                        AccountDivider(inset = false)
                        MenuRow("Skip Backward", store.skipBackward, skips, label = { "$it Seconds" }) {
                            store.skipBackward = it; store.save()
                        }
                    }
                }
            }
            item {
                AccountCard(Modifier.appear(Motion.STAGGER * 2)) {
                    Column(Modifier.padding(horizontal = Spacing.md)) {
                        MenuRow("Language", store.language, languages, chevron = true, label = { it }) {
                            store.language = it; store.save()
                        }
                        AccountDivider(inset = false)
                        AccountToggleRow(
                            title = "Use Mobile Data for Downloads",
                            subtitle = "Allow downloads when not connected to Wi-Fi. May use mobile data and incur charges.",
                            checked = store.mobileData,
                            onCheckedChange = { store.mobileData = it; store.save() },
                        )
                    }
                }
            }
        }
    }
}

@Composable
private fun RowTitle(title: String, modifier: Modifier = Modifier) {
    Text(title, style = AppTheme.type.base, color = AppTheme.colors.foreground(0.7f), modifier = modifier)
}

@Composable
private fun AccentRow(store: PreferenceStore) {
    val haptics = LocalHapticFeedback.current
    val dim by animateFloatAsState(if (store.accentEnabled) 1f else 0.4f, label = "accent-dim")
    Column(Modifier.padding(vertical = Spacing.sm), verticalArrangement = Arrangement.spacedBy(Spacing.sm)) {
        Row(verticalAlignment = Alignment.CenterVertically) {
            RowTitle("Accent", Modifier.weight(1f))
            KitSwitch(store.accentEnabled) {
                haptics.performHapticFeedback(if (it) HapticFeedbackType.ToggleOn else HapticFeedbackType.ToggleOff)
                store.accentEnabled = it; store.save()
            }
        }
        Column(Modifier.alpha(dim), verticalArrangement = Arrangement.spacedBy(Spacing.sm)) {
            for (row in 0 until 2) {
                Row(Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.SpaceBetween) {
                    for (col in 0 until 8) {
                        val index = row * 8 + col
                        val selected = store.accentIndex == index
                        Box(
                            Modifier
                                .size(34.dp)
                                .pressable(enabled = store.accentEnabled) {
                                    if (!selected) haptics.performHapticFeedback(HapticFeedbackType.SegmentTick)
                                    store.accentIndex = index; store.save()
                                }
                                .border(1.5.dp, if (selected) Color.White.copy(alpha = 0.8f) else Color.Transparent, CircleShape),
                            contentAlignment = Alignment.Center,
                        ) {
                            Box(Modifier.size(28.dp).background(accents[index], CircleShape), contentAlignment = Alignment.Center) {
                                if (selected) KitIcon("lucide-check", size = 16.dp, tint = Color.White)
                            }
                        }
                    }
                }
            }
        }
    }
}

@Composable
private fun SliderRow(
    value: Float,
    onValue: (Float) -> Unit,
    enabled: Boolean,
    lowIcon: String,
    highIcon: String,
    header: @Composable androidx.compose.foundation.layout.RowScope.() -> Unit,
) {
    val colors = AppTheme.colors
    val tint = colors.foreground(0.7f)
    Column(Modifier.padding(vertical = Spacing.sm), verticalArrangement = Arrangement.spacedBy(Spacing.xs)) {
        Row(verticalAlignment = Alignment.CenterVertically, content = header)
        Row(
            Modifier.alpha(if (enabled) 1f else 0.6f),
            verticalAlignment = Alignment.CenterVertically,
            horizontalArrangement = Arrangement.spacedBy(Spacing.sm),
        ) {
            KitIcon(lowIcon, size = 16.dp, tint = tint)
            AppSlider(
                value = value,
                onValueChange = onValue,
                enabled = enabled,
                modifier = Modifier.weight(1f),
                color = colors.foreground,
            trackColor = colors.foreground(0.2f),
            )
            KitIcon(highIcon, size = 16.dp, tint = tint)
        }
    }
}

@Composable
private fun <T> MenuRow(
    title: String,
    selection: T,
    options: List<T>,
    chevron: Boolean = false,
    label: (T) -> String,
    onSelect: (T) -> Unit,
) {
    val haptics = LocalHapticFeedback.current
    var open by remember { mutableStateOf(false) }
    Row(
        Modifier
            .fillMaxWidth()
            .defaultMinSize(minHeight = 48.dp),
        verticalAlignment = Alignment.CenterVertically,
    ) {
        RowTitle(title, Modifier.weight(1f))
        Box {
            Row(
                Modifier.pressable { open = true },
                verticalAlignment = Alignment.CenterVertically,
                horizontalArrangement = Arrangement.spacedBy(Spacing.xs),
            ) {
                Text(label(selection), style = AppTheme.type.base, color = AppTheme.colors.foregroundMuted)
                if (chevron) KitIcon("lucide-chevron-right", size = 20.dp, tint = AppTheme.colors.foreground(0.7f))
            }
            DropdownMenu(expanded = open, onDismissRequest = { open = false }, containerColor = AppTheme.colors.elevated) {
                options.forEach { option ->
                    DropdownMenuItem(
                        text = { Text(label(option), style = AppTheme.type.base) },
                        trailingIcon = if (option == selection) ({ KitIcon("checkmark", size = 18.dp) }) else null,
                        onClick = {
                            open = false
                            if (option != selection) haptics.performHapticFeedback(HapticFeedbackType.SegmentTick)
                            onSelect(option)
                        },
                    )
                }
            }
        }
    }
}
