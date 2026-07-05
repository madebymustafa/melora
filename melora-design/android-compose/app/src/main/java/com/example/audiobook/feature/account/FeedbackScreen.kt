package com.example.audiobook.feature.account

import android.graphics.ImageDecoder
import android.net.Uri
import androidx.activity.compose.rememberLauncherForActivityResult
import androidx.activity.result.PickVisualMediaRequest
import androidx.activity.result.contract.ActivityResultContracts
import androidx.compose.animation.AnimatedContent
import androidx.compose.animation.core.animateFloatAsState
import androidx.compose.animation.core.tween
import androidx.compose.animation.fadeIn
import androidx.compose.animation.fadeOut
import androidx.compose.animation.togetherWith
import androidx.compose.foundation.Image
import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.defaultMinSize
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
import androidx.compose.foundation.verticalScroll
import androidx.compose.material3.DropdownMenu
import androidx.compose.material3.DropdownMenuItem
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.draw.drawBehind
import androidx.compose.ui.focus.onFocusChanged
import androidx.compose.ui.geometry.CornerRadius
import androidx.compose.ui.graphics.ColorFilter
import androidx.compose.ui.graphics.ColorMatrix
import androidx.compose.ui.graphics.ImageBitmap
import androidx.compose.ui.graphics.PathEffect
import androidx.compose.ui.graphics.SolidColor
import androidx.compose.ui.graphics.asImageBitmap
import androidx.compose.ui.graphics.drawscope.Stroke
import androidx.compose.ui.graphics.graphicsLayer
import androidx.compose.ui.hapticfeedback.HapticFeedbackType
import androidx.compose.ui.layout.ContentScale
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.platform.LocalFocusManager
import androidx.compose.ui.platform.LocalHapticFeedback
import androidx.compose.ui.text.TextStyle
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import com.example.audiobook.app.LocalNavigator
import com.example.audiobook.designsystem.AppTheme
import com.example.audiobook.designsystem.KitIcon
import com.example.audiobook.designsystem.Motion
import com.example.audiobook.designsystem.Radius
import com.example.audiobook.designsystem.Spacing
import com.example.audiobook.designsystem.appear
import com.example.audiobook.designsystem.components.AppScreen
import com.example.audiobook.designsystem.components.PrimaryButton
import com.example.audiobook.designsystem.components.TitleStyle
import com.example.audiobook.designsystem.components.ToolbarIcon
import com.example.audiobook.designsystem.glass
import com.example.audiobook.designsystem.p3
import com.example.audiobook.designsystem.pressable
import com.example.audiobook.feature.profile.SheetHeader
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.withContext

private val moods = listOf(
    "😡" to "Terrible",
    "😕" to "Bad",
    "😐" to "Okay",
    "🙂" to "Good",
    "😍" to "Love it",
)

private val categories = listOf("Idea", "Bug", "Content", "Audio", "Other")

/** Feedback form on its own page: mood, category, message and optional screenshot. */
@Composable
fun FeedbackScreen() {
    val nav = LocalNavigator.current
    AppScreen(
        title = "Help us improve",
        titleStyle = TitleStyle.Inline,
        showBack = false,
        actions = { ToolbarIcon("xmark") { nav.pop() } },
    ) { padding ->
        FeedbackBody(onDone = { nav.pop() }, modifier = Modifier.padding(padding))
    }
}

/** The feedback form inside the Account tab's bottom sheet. */
@Composable
internal fun FeedbackSheetContent(onClose: () -> Unit) {
    Column(
        Modifier
            .fillMaxWidth()
            .height(640.dp)
            .imePadding(),
    ) {
        SheetHeader("Help us improve", onClose, Modifier.padding(horizontal = Spacing.md))
        FeedbackBody(onDone = onClose, modifier = Modifier.weight(1f))
    }
}

@Composable
private fun FeedbackBody(onDone: () -> Unit, modifier: Modifier = Modifier) {
    var isSent by remember { mutableStateOf(false) }
    val haptics = LocalHapticFeedback.current
    AnimatedContent(
        targetState = isSent,
        transitionSpec = { fadeIn(tween(Motion.SMOOTH)) togetherWith fadeOut(tween(Motion.SMOOTH / 2)) },
        modifier = modifier.fillMaxSize(),
        label = "feedback",
    ) { sent ->
        if (sent) {
            FeedbackSuccess(onDone)
        } else {
            FeedbackForm(onSend = {
                haptics.performHapticFeedback(HapticFeedbackType.Confirm)
                isSent = true
            })
        }
    }
}

@Composable
private fun FeedbackForm(onSend: () -> Unit) {
    val context = LocalContext.current
    val focusManager = LocalFocusManager.current
    val haptics = LocalHapticFeedback.current
    val colors = AppTheme.colors
    var mood by remember { mutableStateOf<Int?>(null) }
    var category by remember { mutableStateOf<String?>(null) }
    var categoryMenu by remember { mutableStateOf(false) }
    var message by remember { mutableStateOf("") }
    var editing by remember { mutableStateOf(false) }
    var photo by remember { mutableStateOf<Uri?>(null) }
    var screenshot by remember { mutableStateOf<ImageBitmap?>(null) }
    val picker = rememberLauncherForActivityResult(ActivityResultContracts.PickVisualMedia()) { uri -> if (uri != null) photo = uri }
    LaunchedEffect(photo) {
        val uri = photo ?: return@LaunchedEffect
        screenshot = withContext(Dispatchers.IO) {
            runCatching {
                ImageDecoder.decodeBitmap(ImageDecoder.createSource(context.contentResolver, uri)) { decoder, _, _ ->
                    decoder.setTargetSize(96, 96)
                }.asImageBitmap()
            }.getOrNull()
        }
    }
    val canSend = mood != null || message.isNotBlank()
    val shape = RoundedCornerShape(Radius.md)

    Column(
        Modifier
            .fillMaxSize()
            .verticalScroll(rememberScrollState())
            .padding(horizontal = Spacing.md, vertical = Spacing.sm),
        verticalArrangement = Arrangement.spacedBy(Spacing.lg),
    ) {
        Column(
            Modifier
                .fillMaxWidth()
                .padding(top = Spacing.xs)
                .appear(),
            horizontalAlignment = Alignment.CenterHorizontally,
            verticalArrangement = Arrangement.spacedBy(Spacing.md),
        ) {
            AnimatedContent(
                targetState = mood,
                transitionSpec = { fadeIn() togetherWith fadeOut() },
                label = "mood-emoji",
            ) { current ->
                Box(
                    Modifier
                        .size(96.dp)
                        .glass(CircleShape, tint = colors.success.copy(alpha = 0.25f)),
                    contentAlignment = Alignment.Center,
                ) {
                    Text(current?.let { moods[it].first } ?: "💬", style = TextStyle(fontSize = 56.sp))
                }
            }
            Text("How was your experience?", style = AppTheme.type.lgMedium, color = colors.foreground)
            Text(
                "Share your thoughts, ideas, or issues, we'd love to hear from you.",
                style = AppTheme.type.base,
                color = colors.foreground(0.7f),
                textAlign = TextAlign.Center,
            )
            Row(horizontalArrangement = Arrangement.spacedBy(Spacing.xs)) {
                moods.forEachIndexed { index, (emoji, label) ->
                    val selected = mood == index
                    val active = mood == null || selected
                    val scale by animateFloatAsState(if (selected) 1.18f else 1f, label = "mood-scale")
                    Column(
                        Modifier
                            .weight(1f)
                            .pressable {
                                if (mood != index) haptics.performHapticFeedback(HapticFeedbackType.SegmentTick)
                                mood = index
                            }
                            .background(if (selected) colors.cardInner else androidx.compose.ui.graphics.Color.Transparent, shape)
                            .padding(vertical = Spacing.xs),
                        horizontalAlignment = Alignment.CenterHorizontally,
                        verticalArrangement = Arrangement.spacedBy(4.dp),
                    ) {
                        Text(
                            emoji,
                            style = TextStyle(fontSize = 30.sp),
                            modifier = Modifier.graphicsLayer {
                                scaleX = scale; scaleY = scale
                                alpha = if (active) 1f else 0.55f
                            },
                        )
                        Text(
                            label,
                            style = AppTheme.type.xs,
                            color = if (selected) colors.foreground else colors.foreground(0.6f),
                            maxLines = 1,
                            overflow = TextOverflow.Ellipsis,
                        )
                    }
                }
            }
        }

        Column(Modifier.appear(Motion.STAGGER), verticalArrangement = Arrangement.spacedBy(Spacing.sm)) {
            // Category
            Box {
                Row(
                    Modifier
                        .fillMaxWidth()
                        .height(40.dp)
                        .pressable { categoryMenu = true }
                        .background(colors.cardInner, shape)
                        .padding(horizontal = Spacing.md),
                    verticalAlignment = Alignment.CenterVertically,
                ) {
                    Text(
                        category ?: "Category",
                        style = AppTheme.type.sm,
                        color = if (category != null) colors.foreground else colors.foreground(0.7f),
                        modifier = Modifier.weight(1f),
                    )
                    KitIcon("lucide-chevron-down", size = 16.dp, tint = colors.foreground(0.7f))
                }
                DropdownMenu(expanded = categoryMenu, onDismissRequest = { categoryMenu = false }, containerColor = colors.elevated) {
                    categories.forEach { option ->
                        DropdownMenuItem(
                            text = { Text(option, style = AppTheme.type.base) },
                            trailingIcon = if (option == category) ({ KitIcon("checkmark", size = 18.dp) }) else null,
                            onClick = {
                                categoryMenu = false
                                haptics.performHapticFeedback(HapticFeedbackType.SegmentTick)
                                category = option
                            },
                        )
                    }
                }
            }
            // Message
            BasicTextField(
                value = message,
                onValueChange = { message = it },
                textStyle = AppTheme.type.sm.copy(color = colors.foreground),
                cursorBrush = SolidColor(colors.foreground),
                modifier = Modifier
                    .fillMaxWidth()
                    .height(100.dp)
                    .background(colors.cardInner, shape)
                    .border(0.5.dp, if (editing) colors.foreground(0.4f) else androidx.compose.ui.graphics.Color.Transparent, shape)
                    .onFocusChanged { editing = it.isFocused },
                decorationBox = { inner ->
                    Box(Modifier.padding(horizontal = Spacing.sm, vertical = Spacing.sm)) {
                        if (message.isEmpty()) {
                            Text("Type your feedback here...", style = AppTheme.type.sm, color = colors.foreground(0.7f))
                        }
                        inner()
                    }
                },
            )
            // Screenshot
            val border = colors.border
            Row(
                Modifier
                    .fillMaxWidth()
                    .defaultMinSize(minHeight = 44.dp)
                    .pressable {
                        picker.launch(PickVisualMediaRequest(ActivityResultContracts.PickVisualMedia.ImageOnly))
                    }
                    .drawBehind {
                        drawRoundRect(
                            color = border,
                            cornerRadius = CornerRadius(Radius.md.toPx()),
                            style = Stroke(width = 1.dp.toPx(), pathEffect = PathEffect.dashPathEffect(floatArrayOf(5.dp.toPx(), 4.dp.toPx()))),
                        )
                    },
                horizontalArrangement = Arrangement.spacedBy(Spacing.xs, Alignment.CenterHorizontally),
                verticalAlignment = Alignment.CenterVertically,
            ) {
                val shot = screenshot
                if (shot != null) {
                    Image(
                        shot, contentDescription = null, contentScale = ContentScale.Crop,
                        modifier = Modifier
                            .size(28.dp)
                            .clip(RoundedCornerShape(Radius.sm)),
                    )
                } else {
                    KitIcon("lucide-upload", size = 16.dp, tint = colors.foreground(0.9f))
                }
                Text("Screenshot upload", style = AppTheme.type.sm, color = colors.foreground(0.9f))
            }
        }

        Box(
            Modifier
                .appear(Motion.STAGGER * 2)
                .fillMaxWidth()
                .height(44.dp)
                .pressable(enabled = canSend) {
                    focusManager.clearFocus()
                    onSend()
                }
                .background(colors.primary.copy(alpha = if (canSend) 1f else 0.5f), CircleShape),
            contentAlignment = Alignment.Center,
        ) {
            Text("Send", style = AppTheme.type.smMedium, color = colors.primaryForeground)
        }
    }
}

@Composable
private fun FeedbackSuccess(onDone: () -> Unit) {
    val dark = AppTheme.colors.isDark
    Column(
        Modifier
            .fillMaxSize()
            .padding(Spacing.md),
        horizontalAlignment = Alignment.CenterHorizontally,
        verticalArrangement = Arrangement.spacedBy(Spacing.md),
    ) {
        Spacer(Modifier.weight(1f))
        Box(
            Modifier
                .appear()
                .size(96.dp)
                .background(if (dark) p3(0.05f, 0.45f, 0.31f) else p3(0.0f, 0.62f, 0.42f), CircleShape)
                .border(2.dp, AppTheme.colors.success.copy(alpha = 0.9f), CircleShape),
            contentAlignment = Alignment.Center,
        ) {
            KitIcon("lucide-check", size = 40.dp, tint = androidx.compose.ui.graphics.Color.White)
        }
        Text("Thank you!", style = AppTheme.type.title, color = AppTheme.colors.foreground, modifier = Modifier.appear(Motion.STAGGER))
        Text(
            "Your feedback helps us make the app better.",
            style = AppTheme.type.base,
            color = AppTheme.colors.foregroundMuted,
            textAlign = TextAlign.Center,
            modifier = Modifier.appear(Motion.STAGGER * 2),
        )
        Spacer(Modifier.weight(1f))
        PrimaryButton("Done", Modifier.appear(Motion.STAGGER * 3), onClick = onDone)
    }
}
