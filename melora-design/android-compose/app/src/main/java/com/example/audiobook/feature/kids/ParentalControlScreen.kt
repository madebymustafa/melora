package com.example.audiobook.feature.kids

import com.example.audiobook.designsystem.components.AppSlider
import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.imePadding
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.text.BasicTextField
import androidx.compose.foundation.text.KeyboardOptions
import androidx.compose.foundation.verticalScroll
import androidx.compose.material3.SliderDefaults
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableFloatStateOf
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.SolidColor
import androidx.compose.ui.hapticfeedback.HapticFeedbackType
import androidx.compose.ui.platform.LocalHapticFeedback
import androidx.compose.ui.text.TextStyle
import androidx.compose.ui.text.input.KeyboardType
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import com.example.audiobook.app.LocalNavigator
import com.example.audiobook.app.Screen
import com.example.audiobook.designsystem.AppTheme
import com.example.audiobook.designsystem.Radius
import com.example.audiobook.designsystem.Spacing
import com.example.audiobook.designsystem.components.AppScreen
import com.example.audiobook.designsystem.components.TitleStyle
import com.example.audiobook.designsystem.pressable

internal data object ParentalControlRoute : Screen {
    @Composable override fun Content() = ParentalControlScreen()
}

/** Parental controls: set a four-digit PIN and a daily listening limit. */
@Composable
private fun ParentalControlScreen() {
    val nav = LocalNavigator.current
    val haptics = LocalHapticFeedback.current
    val colors = AppTheme.colors
    var pin by remember { mutableStateOf("") }
    var minutes by remember { mutableFloatStateOf(20f) }

    AppScreen(title = "Parental Controls", titleStyle = TitleStyle.Inline) { padding ->
        Column(
            Modifier
                .fillMaxSize()
                .verticalScroll(rememberScrollState())
                .padding(padding)
                .imePadding()
                .padding(Spacing.md),
            verticalArrangement = Arrangement.spacedBy(Spacing.lg),
        ) {
            Column(Modifier.fillMaxWidth(), horizontalAlignment = Alignment.CenterHorizontally, verticalArrangement = Arrangement.spacedBy(Spacing.md)) {
                Text("Set PIN", style = AppTheme.type.sm, color = colors.foreground(0.7f))
                BasicTextField(
                    value = pin,
                    onValueChange = { value -> pin = value.filter(Char::isDigit).take(4) },
                    singleLine = true,
                    cursorBrush = SolidColor(Color.Transparent),
                    textStyle = TextStyle(color = Color.Transparent),
                    keyboardOptions = KeyboardOptions(keyboardType = KeyboardType.NumberPassword),
                    decorationBox = { inner ->
                        Box {
                            Box(Modifier.size(1.dp)) { inner() }
                            Row(horizontalArrangement = Arrangement.spacedBy(Spacing.sm)) {
                                for (index in 0 until 4) {
                                    Box(
                                        Modifier
                                            .size(48.dp)
                                            .background(colors.cardInner, RoundedCornerShape(Radius.md))
                                            .border(
                                                0.5.dp,
                                                if (index == pin.length) colors.foreground(0.4f) else Color.Transparent,
                                                RoundedCornerShape(Radius.md),
                                            ),
                                        contentAlignment = Alignment.Center,
                                    ) {
                                        Text(pin.getOrNull(index)?.toString().orEmpty(), style = AppTheme.type.lgMedium, color = colors.foreground)
                                    }
                                }
                            }
                        }
                    },
                )
            }

            Box(Modifier.fillMaxWidth().height(0.5.dp).background(colors.border))

            Column(verticalArrangement = Arrangement.spacedBy(Spacing.xs)) {
                Row {
                    Text("Minutes per Day", style = AppTheme.type.sm, color = colors.foreground(0.9f), modifier = Modifier.weight(1f))
                    Text("${minutes.toInt()}min", style = AppTheme.type.sm, color = colors.foreground(0.9f))
                }
                AppSlider(
                    value = minutes,
                    onValueChange = {
                        if (it.toInt() != minutes.toInt()) haptics.performHapticFeedback(HapticFeedbackType.SegmentFrequentTick)
                        minutes = it
                    },
                    valueRange = 5f..180f,
                    steps = 34,
                    color = colors.foreground,
            trackColor = colors.foreground(0.2f),
                )
                Row {
                    Text("🐌", style = TextStyle(fontSize = 14.sp), modifier = Modifier.weight(1f))
                    Text("🧠", style = TextStyle(fontSize = 14.sp))
                }
            }

            Column(horizontalAlignment = Alignment.CenterHorizontally, verticalArrangement = Arrangement.spacedBy(Spacing.sm)) {
                Box(
                    Modifier
                        .fillMaxWidth()
                        .height(48.dp)
                        .pressable { nav.pop() }
                        .background(colors.primary, CircleShape),
                    contentAlignment = Alignment.Center,
                ) {
                    Text("Done", style = AppTheme.type.smMedium, color = colors.primaryForeground)
                }
                Box(
                    Modifier
                        .height(40.dp)
                        .pressable { nav.pop() }
                        .padding(horizontal = Spacing.md),
                    contentAlignment = Alignment.Center,
                ) {
                    Text("Cancel", style = AppTheme.type.smMedium, color = colors.foreground)
                }
            }
        }
    }
}
