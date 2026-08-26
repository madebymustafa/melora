package com.example.audiobook.feature.aichat

import android.content.Context
import android.content.pm.PackageManager
import android.graphics.BitmapFactory
import android.net.Uri
import androidx.activity.compose.rememberLauncherForActivityResult
import androidx.activity.result.PickVisualMediaRequest
import androidx.activity.result.contract.ActivityResultContracts
import androidx.compose.foundation.Image
import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.interaction.MutableInteractionSource
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.text.BasicTextField
import androidx.compose.foundation.text.KeyboardActions
import androidx.compose.foundation.text.KeyboardOptions
import androidx.compose.material3.ExperimentalMaterial3Api
import androidx.compose.material3.Icon
import androidx.compose.material3.Text
import androidx.compose.material3.TextFieldDefaults
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.remember
import androidx.compose.runtime.rememberCoroutineScope
import androidx.compose.runtime.withFrameMillis
import androidx.compose.runtime.mutableLongStateOf
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.ImageBitmap
import androidx.compose.ui.graphics.SolidColor
import androidx.compose.ui.graphics.asImageBitmap
import androidx.compose.ui.graphics.graphicsLayer
import androidx.compose.ui.layout.ContentScale
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.res.painterResource
import androidx.compose.ui.semantics.contentDescription
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.text.input.ImeAction
import androidx.compose.ui.text.input.VisualTransformation
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.unit.Dp
import androidx.compose.ui.unit.dp
import com.example.audiobook.SharedDrawables
import com.example.audiobook.designsystem.AppTheme
import com.example.audiobook.designsystem.KitIcon
import com.example.audiobook.designsystem.Spacing
import com.example.audiobook.designsystem.hexColor
import com.example.audiobook.designsystem.p3
import com.example.audiobook.designsystem.pressable
import com.example.audiobook.designsystem.reduceMotion
import com.example.audiobook.designsystem.components.Avatar
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.launch
import kotlinx.coroutines.withContext
import java.util.Locale
import kotlin.math.max
import kotlin.math.sin

// region Accent colors

internal object AIColors {
    /** Rose used for the reader's own chat bubbles. */
    val bubble: Color = hexColor("#F43F5E")

    /** Pink used by the voice screen's microphone button and its ring. */
    val mic: Color = p3(0.86f, 0.15f, 0.47f)

    @Composable
    fun micRing(): Color = if (AppTheme.colors.isDark) p3(0.62f, 0.09f, 0.30f) else p3(0.98f, 0.81f, 0.91f)
}

// endregion

// region Labels

/** "11k", "5.2k", "892". */
internal fun aiCompact(value: Int): String {
    if (value < 1000) return value.toString()
    val thousands = value / 1000.0
    val text = if (thousands % 1.0 == 0.0) thousands.toInt().toString() else String.format(Locale.US, "%.1f", thousands)
    return text + "k"
}

/** "11k Fans" pill: a muted number followed by a bright label. */
@Composable
internal fun AIStatTag(value: Int, label: String, modifier: Modifier = Modifier) {
    val colors = AppTheme.colors
    Row(
        modifier
            .background(colors.card, CircleShape)
            .border(0.5.dp, colors.border, CircleShape)
            .padding(horizontal = Spacing.xs, vertical = Spacing.xxs),
        horizontalArrangement = Arrangement.spacedBy(Spacing.xxs),
    ) {
        Text(aiCompact(value), style = AppTheme.type.xsMedium, color = colors.foreground(0.45f))
        Text(label, style = AppTheme.type.xsMedium, color = colors.foreground)
    }
}

/** Icon + caption pair used for a persona's location and book count. */
@Composable
internal fun AIDetailItem(icon: String, text: String, modifier: Modifier = Modifier) {
    val tint = AppTheme.colors.foreground(0.7f)
    Row(modifier, horizontalArrangement = Arrangement.spacedBy(Spacing.xxs), verticalAlignment = Alignment.CenterVertically) {
        KitIcon(icon, size = 12.dp, tint = tint)
        Text(text, style = AppTheme.type.xs, color = tint, maxLines = 1, overflow = TextOverflow.Ellipsis)
    }
}

/** Verified seal in the text color with a check mark in the background color. */
@Composable
internal fun AIVerifiedBadge() {
    Box(Modifier.size(18.dp).semantics { contentDescription = "Verified" }) {
        SharedDrawables.byName["icon-badge-check"]?.let {
            Icon(painterResource(it), null, Modifier.size(18.dp), tint = AppTheme.colors.foreground)
        }
        SharedDrawables.byName["icon-badge-check-mark"]?.let {
            Icon(painterResource(it), null, Modifier.size(18.dp), tint = AppTheme.colors.background)
        }
    }
}

/** Persona name with the verified badge. */
@Composable
internal fun AIPersonaName(name: String, modifier: Modifier = Modifier) {
    Row(modifier, horizontalArrangement = Arrangement.spacedBy(Spacing.xxs), verticalAlignment = Alignment.CenterVertically) {
        Text(
            name, style = AppTheme.type.lgMedium, color = AppTheme.colors.foreground,
            maxLines = 1, overflow = TextOverflow.Ellipsis, modifier = Modifier.weight(1f, fill = false),
        )
        AIVerifiedBadge()
    }
}

/** Circular photo portrait, with a neutral symbol fallback. */
@Composable
internal fun AIPortrait(persona: AIPersona, size: Dp = 64.dp, modifier: Modifier = Modifier) {
    Avatar(persona.avatarImage, modifier, symbol = persona.avatarSymbol, size = size, seed = persona.id)
}

// endregion

// region Composer

/**
 * "+", camera, message field and voice buttons shared by the chat screens.
 * "+" opens the photo picker and the camera button takes a photo (the picker
 * is used instead on devices without a camera). The buttons never take focus,
 * so the keyboard stays up while they are used.
 */
@OptIn(ExperimentalMaterial3Api::class)
@Composable
internal fun AIComposer(
    text: String,
    onTextChange: (String) -> Unit,
    onSubmit: () -> Unit,
    onVoice: () -> Unit,
    modifier: Modifier = Modifier,
    onPhoto: ((ImageBitmap) -> Unit)? = null,
) {
    val colors = AppTheme.colors
    val photoPicker = rememberPhotoPicker { image -> onPhoto?.invoke(image) }
    Row(
        modifier.fillMaxWidth().padding(horizontal = Spacing.md),
        horizontalArrangement = Arrangement.spacedBy(Spacing.xs),
        verticalAlignment = Alignment.CenterVertically,
    ) {
        AICircleButton("icon-plus", "Add photo") { photoPicker.pickFromLibrary() }
        AICircleButton("icon-camera", "Camera") { photoPicker.takePhoto() }
        val shape = RoundedCornerShape(24.dp)
        val interaction = remember { MutableInteractionSource() }
        val fieldColors = TextFieldDefaults.colors(
            focusedContainerColor = colors.elevated,
            unfocusedContainerColor = colors.elevated,
            focusedIndicatorColor = Color.Transparent,
            unfocusedIndicatorColor = Color.Transparent,
            cursorColor = colors.foreground,
            focusedTextColor = colors.foreground,
            unfocusedTextColor = colors.foreground,
        )
        BasicTextField(
            value = text,
            onValueChange = onTextChange,
            modifier = Modifier.weight(1f).height(48.dp),
            singleLine = true,
            textStyle = AppTheme.type.base.copy(color = colors.foreground),
            cursorBrush = SolidColor(colors.foreground),
            keyboardOptions = KeyboardOptions(imeAction = ImeAction.Send),
            keyboardActions = KeyboardActions(onSend = { onSubmit() }),
            interactionSource = interaction,
        ) { inner ->
            TextFieldDefaults.DecorationBox(
                value = text,
                innerTextField = inner,
                enabled = true,
                singleLine = true,
                visualTransformation = VisualTransformation.None,
                interactionSource = interaction,
                placeholder = { Text("Message...", style = AppTheme.type.base, color = colors.foregroundMuted) },
                shape = shape,
                colors = fieldColors,
                contentPadding = TextFieldDefaults.contentPaddingWithoutLabel(
                    start = Spacing.md + Spacing.xxs, end = Spacing.md + Spacing.xxs, top = 0.dp, bottom = 0.dp,
                ),
            )
        }
        AICircleButton("icon-audio-lines", "Voice mode", onClick = onVoice)
    }
}

/** Photo library and camera launchers that deliver a decoded image. */
internal class PhotoPicker(val pickFromLibrary: () -> Unit, val takePhoto: () -> Unit)

@Composable
internal fun rememberPhotoPicker(onImage: (ImageBitmap) -> Unit): PhotoPicker {
    val context = LocalContext.current
    val scope = rememberCoroutineScope()
    val library = rememberLauncherForActivityResult(ActivityResultContracts.PickVisualMedia()) { uri ->
        if (uri != null) scope.launch { decodeImage(context, uri)?.let(onImage) }
    }
    val camera = rememberLauncherForActivityResult(ActivityResultContracts.TakePicturePreview()) { bitmap ->
        if (bitmap != null) onImage(bitmap.asImageBitmap())
    }
    return remember(library, camera) {
        val pick = { library.launch(PickVisualMediaRequest(ActivityResultContracts.PickVisualMedia.ImageOnly)) }
        PhotoPicker(
            pickFromLibrary = pick,
            takePhoto = {
                if (context.packageManager.hasSystemFeature(PackageManager.FEATURE_CAMERA_ANY)) {
                    runCatching { camera.launch(null) }.onFailure { pick() }
                } else {
                    pick()
                }
            },
        )
    }
}

/** Decodes a picked photo, downsampled to a chat-friendly size. */
private suspend fun decodeImage(context: Context, uri: Uri): ImageBitmap? = withContext(Dispatchers.IO) {
    runCatching {
        val resolver = context.contentResolver
        val bounds = BitmapFactory.Options().apply { inJustDecodeBounds = true }
        resolver.openInputStream(uri)?.use { BitmapFactory.decodeStream(it, null, bounds) }
        var sample = 1
        while (max(bounds.outWidth, bounds.outHeight) / (sample * 2) >= 1200) sample *= 2
        val options = BitmapFactory.Options().apply { inSampleSize = sample }
        resolver.openInputStream(uri)?.use { BitmapFactory.decodeStream(it, null, options) }?.asImageBitmap()
    }.getOrNull()
}

/** 48dp elevated circle holding a 16dp kit icon. */
@Composable
internal fun AICircleButton(
    icon: String,
    label: String,
    modifier: Modifier = Modifier,
    fill: Color = AppTheme.colors.elevated,
    iconColor: Color = AppTheme.colors.foreground(0.7f),
    enabled: Boolean = true,
    onClick: () -> Unit,
) {
    Box(
        modifier
            .size(48.dp)
            .pressable(enabled = enabled, onClick = onClick)
            .background(fill, CircleShape)
            .semantics { contentDescription = label },
        contentAlignment = Alignment.Center,
    ) {
        KitIcon(icon, size = 16.dp, tint = iconColor)
    }
}

// endregion

// region Bubbles

/** Small pill separating days in a conversation. */
@Composable
internal fun AIDaySeparator(text: String, modifier: Modifier = Modifier) {
    Text(
        text,
        style = AppTheme.type.xs,
        color = AppTheme.colors.foregroundMuted,
        modifier = modifier
            .background(AppTheme.colors.elevated, RoundedCornerShape(8.dp))
            .padding(horizontal = Spacing.xs, vertical = Spacing.xxs),
    )
}

/** A chat bubble. Assistant bubbles carry the portrait when they end a group of replies. */
@Composable
internal fun AIChatBubble(message: AIChatMessage, persona: AIPersona, showsAvatar: Boolean, modifier: Modifier = Modifier) {
    val isUser = message.role == AIChatRole.User
    Row(
        modifier.fillMaxWidth(),
        horizontalArrangement = if (isUser) Arrangement.End else Arrangement.Start,
        verticalAlignment = Alignment.Bottom,
    ) {
        if (isUser) {
            Spacer(Modifier.width(56.dp))
        } else {
            Box(Modifier.size(28.dp)) {
                if (showsAvatar) AIPortrait(persona, size = 28.dp)
            }
            Spacer(Modifier.width(Spacing.sm))
        }
        Box(Modifier.weight(1f, fill = false)) { BubbleBody(message, isUser, showsAvatar) }
        if (!isUser) Spacer(Modifier.width(56.dp))
    }
}

@Composable
private fun BubbleBody(message: AIChatMessage, isUser: Boolean, showsAvatar: Boolean) {
    val shape = RoundedCornerShape(
        topStart = 20.dp, topEnd = 20.dp, bottomEnd = 20.dp,
        bottomStart = if (showsAvatar) 4.dp else 20.dp,
    )
    val fill = if (isUser) AIColors.bubble else AppTheme.colors.elevated
    val image = message.image
    when {
        message.isStreaming && message.text.isEmpty() -> Box(
            Modifier.background(fill, shape).padding(horizontal = Spacing.md, vertical = Spacing.sm),
        ) { AITypingIndicator() }

        image != null -> {
            val ratio = (image.height.toFloat() / max(image.width, 1)).coerceIn(0.6f, 1.4f)
            Box(Modifier.background(fill, shape).padding(4.dp)) {
                Image(
                    image, contentDescription = "Photo", contentScale = ContentScale.Crop,
                    modifier = Modifier.size(200.dp, 200.dp * ratio).clip(RoundedCornerShape(16.dp)),
                )
            }
        }

        else -> Text(
            message.text,
            style = AppTheme.type.base,
            color = if (isUser) Color.White else AppTheme.colors.foreground,
            modifier = Modifier.background(fill, shape).padding(horizontal = Spacing.md, vertical = Spacing.sm),
        )
    }
}

/** Three bouncing dots. */
@Composable
internal fun AITypingIndicator() {
    val reduce = reduceMotion()
    var time by remember { mutableLongStateOf(0L) }
    LaunchedEffect(reduce) {
        if (reduce) return@LaunchedEffect
        val start = withFrameMillis { it }
        while (true) withFrameMillis { time = it - start }
    }
    val color = AppTheme.colors.foregroundMuted
    Row(
        Modifier.height(20.dp).semantics { contentDescription = "Typing" },
        horizontalArrangement = Arrangement.spacedBy(5.dp),
        verticalAlignment = Alignment.CenterVertically,
    ) {
        repeat(3) { i ->
            Box(
                Modifier
                    .graphicsLayer {
                        val t = time / 1000.0 * 5
                        translationY = if (reduce) 0f else -max(0.0, sin(t - i * 0.7)).toFloat() * 4.dp.toPx()
                    }
                    .size(7.dp)
                    .background(color, CircleShape),
            )
        }
    }
}

// endregion
