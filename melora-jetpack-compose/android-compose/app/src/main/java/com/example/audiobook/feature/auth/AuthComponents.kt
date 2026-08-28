package com.example.audiobook.feature.auth

import androidx.compose.animation.AnimatedContent
import androidx.compose.animation.AnimatedVisibility
import androidx.compose.animation.animateColorAsState
import androidx.compose.animation.core.Animatable
import androidx.compose.animation.core.animateFloatAsState
import androidx.compose.animation.core.spring
import androidx.compose.animation.core.tween
import androidx.compose.animation.expandVertically
import androidx.compose.animation.fadeIn
import androidx.compose.animation.fadeOut
import androidx.compose.animation.scaleIn
import androidx.compose.animation.shrinkVertically
import androidx.compose.animation.togetherWith
import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.interaction.MutableInteractionSource
import androidx.compose.foundation.interaction.collectIsFocusedAsState
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.ColumnScope
import androidx.compose.foundation.layout.PaddingValues
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.navigationBarsPadding
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.text.BasicTextField
import androidx.compose.foundation.text.KeyboardActions
import androidx.compose.foundation.text.KeyboardOptions
import androidx.compose.foundation.verticalScroll
import androidx.compose.material3.ExperimentalMaterial3Api
import androidx.compose.material3.ModalBottomSheet
import androidx.compose.material3.OutlinedTextFieldDefaults
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.material3.rememberModalBottomSheetState
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.rememberCoroutineScope
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.alpha
import androidx.compose.ui.focus.FocusRequester
import androidx.compose.ui.focus.focusRequester
import androidx.compose.ui.focus.onFocusChanged
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.SolidColor
import androidx.compose.ui.graphics.graphicsLayer
import androidx.compose.ui.hapticfeedback.HapticFeedbackType
import androidx.compose.ui.platform.LocalHapticFeedback
import androidx.compose.ui.text.LinkAnnotation
import androidx.compose.ui.text.SpanStyle
import androidx.compose.ui.text.TextLinkStyles
import androidx.compose.ui.text.TextStyle
import androidx.compose.ui.text.buildAnnotatedString
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.input.ImeAction
import androidx.compose.ui.text.input.KeyboardCapitalization
import androidx.compose.ui.text.input.KeyboardType
import androidx.compose.ui.text.input.PasswordVisualTransformation
import androidx.compose.ui.text.input.VisualTransformation
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.text.style.TextDecoration
import androidx.compose.ui.text.withLink
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import com.example.audiobook.designsystem.AppTheme
import com.example.audiobook.designsystem.KitIcon
import com.example.audiobook.designsystem.Radius
import com.example.audiobook.designsystem.Spacing
import com.example.audiobook.designsystem.pressable
import kotlinx.coroutines.delay
import kotlinx.coroutines.launch

// region Card

/** Rounded surface that hosts every auth step (56 dp top inset, 16 dp sides and bottom, 28 dp corners). */
@Composable
internal fun AuthCard(modifier: Modifier = Modifier, content: @Composable ColumnScope.() -> Unit) {
    val colors = AppTheme.colors
    val shape = RoundedCornerShape(28.dp)
    Column(
        modifier
            .fillMaxWidth()
            .background(colors.elevated, shape)
            .border(0.5.dp, colors.border, shape)
            .padding(top = 56.dp, start = Spacing.md, end = Spacing.md, bottom = Spacing.md),
        content = content,
    )
}

/** Centered title and subtitle pair at the top of a card. */
@Composable
internal fun AuthHeader(title: String, message: String, modifier: Modifier = Modifier) {
    Column(
        modifier.fillMaxWidth(),
        horizontalAlignment = Alignment.CenterHorizontally,
        verticalArrangement = Arrangement.spacedBy(Spacing.sm),
    ) {
        Text(title, style = TextStyle(fontSize = 20.sp, fontWeight = FontWeight.Medium), color = AppTheme.colors.foreground)
        Text(
            message,
            style = TextStyle(fontSize = 13.sp, lineHeight = 17.sp),
            color = AppTheme.colors.foreground(0.7f),
            textAlign = TextAlign.Center,
        )
    }
}

/** 48 dp capsule action (14 sp medium) used for the main action of every step. */
@Composable
internal fun AuthPrimaryButton(
    title: String,
    modifier: Modifier = Modifier,
    fillWidth: Boolean = true,
    onClick: () -> Unit,
) {
    val colors = AppTheme.colors
    Box(
        modifier
            .then(if (fillWidth) Modifier.fillMaxWidth() else Modifier)
            .height(48.dp)
            .pressable(onClick = onClick)
            .background(colors.primary, CircleShape)
            .padding(horizontal = 28.dp),
        contentAlignment = Alignment.Center,
    ) {
        Text(title, style = TextStyle(fontSize = 14.sp, fontWeight = FontWeight.Medium), color = colors.primaryForeground)
    }
}

/** 40 dp borderless text button ("Back", "Cancel"). */
@Composable
internal fun AuthTextButton(title: String, modifier: Modifier = Modifier, onClick: () -> Unit) {
    Box(
        modifier.fillMaxWidth().height(40.dp).pressable(onClick = onClick),
        contentAlignment = Alignment.Center,
    ) {
        Text(title, style = TextStyle(fontSize = 13.sp, fontWeight = FontWeight.Medium), color = AppTheme.colors.foreground)
    }
}

// endregion

// region Text field

/** Inset text field with focus ring, optional password reveal and inline error. */
@Composable
internal fun AuthField(
    placeholder: String,
    value: String,
    onValueChange: (String) -> Unit,
    modifier: Modifier = Modifier,
    isSecure: Boolean = false,
    keyboardType: KeyboardType = KeyboardType.Text,
    imeAction: ImeAction = ImeAction.Next,
    error: String? = null,
    focusRequester: FocusRequester = remember { FocusRequester() },
    onSubmit: () -> Unit = {},
) {
    val colors = AppTheme.colors
    var revealed by remember { mutableStateOf(false) }
    val interaction = remember { MutableInteractionSource() }
    val focused by interaction.collectIsFocusedAsState()
    val shape = RoundedCornerShape(Radius.md)
    val border by animateColorAsState(
        when {
            error != null -> colors.destructive.copy(alpha = 0.8f)
            focused -> colors.foreground(0.45f)
            else -> Color.Transparent
        },
        tween(200),
        label = "field-border",
    )
    val transformation = if (isSecure && !revealed) PasswordVisualTransformation() else VisualTransformation.None
    val textStyle = TextStyle(fontSize = 14.sp, color = colors.foreground)

    Column(modifier.fillMaxWidth(), verticalArrangement = Arrangement.spacedBy(Spacing.xs)) {
        BasicTextField(
            value = value,
            onValueChange = onValueChange,
            modifier = Modifier.fillMaxWidth().height(40.dp).focusRequester(focusRequester),
            singleLine = true,
            textStyle = textStyle,
            cursorBrush = SolidColor(colors.foreground),
            visualTransformation = transformation,
            interactionSource = interaction,
            keyboardOptions = KeyboardOptions(
                capitalization = KeyboardCapitalization.None,
                autoCorrectEnabled = false,
                keyboardType = if (isSecure) KeyboardType.Password else keyboardType,
                imeAction = imeAction,
            ),
            keyboardActions = KeyboardActions(onAny = { onSubmit() }),
        ) { inner ->
            OutlinedTextFieldDefaults.DecorationBox(
                value = value,
                innerTextField = inner,
                enabled = true,
                singleLine = true,
                visualTransformation = transformation,
                interactionSource = interaction,
                isError = error != null,
                placeholder = { Text(placeholder, style = textStyle, color = colors.foregroundMuted) },
                trailingIcon = if (isSecure) {
                    {
                        Box(
                            Modifier.size(28.dp).pressable { revealed = !revealed },
                            contentAlignment = Alignment.Center,
                        ) {
                            KitIcon(if (revealed) "eye" else "icon-eye-off", size = 16.dp, tint = colors.foregroundMuted)
                        }
                    }
                } else null,
                contentPadding = PaddingValues(horizontal = Spacing.sm),
                container = {
                    Box(Modifier.background(colors.background, shape).border(1.dp, border, shape))
                },
            )
        }

        AnimatedVisibility(
            visible = error != null,
            enter = fadeIn() + expandVertically(),
            exit = fadeOut() + shrinkVertically(),
        ) {
            var last by remember { mutableStateOf("") }
            if (error != null) last = error
            Text(last, style = AppTheme.type.xs, color = colors.destructive, modifier = Modifier.padding(horizontal = Spacing.xs))
        }
    }
}

// endregion

// region Code input

/**
 * Row of single-digit boxes backed by one text field. Typing fills boxes left
 * to right, backspace walks back and pasted codes are filtered to digits.
 */
@Composable
internal fun CodeInput(
    code: String,
    onCodeChange: (String) -> Unit,
    hasError: Boolean,
    length: Int = AuthValidation.CODE_LENGTH,
    modifier: Modifier = Modifier,
) {
    val colors = AppTheme.colors
    val focusRequester = remember { FocusRequester() }
    var focused by remember { mutableStateOf(false) }
    val shake = remember { Animatable(0f) }
    val haptics = LocalHapticFeedback.current

    LaunchedEffect(Unit) {
        delay(450)
        focusRequester.requestFocus()
    }
    LaunchedEffect(hasError) {
        if (!hasError) return@LaunchedEffect
        repeat(5) { i -> shake.animateTo(if (i % 2 == 0) 8f else -8f, tween(50)) }
        shake.animateTo(0f, spring(0.78f, 130f))
    }

    BasicTextField(
        value = code,
        onValueChange = { new ->
            val digits = new.filter(Char::isDigit).take(length)
            if (digits != code) haptics.performHapticFeedback(HapticFeedbackType.SegmentTick)
            onCodeChange(digits)
        },
        modifier = modifier
            .focusRequester(focusRequester)
            .onFocusChanged { focused = it.isFocused }
            .graphicsLayer { translationX = shake.value.dp.toPx() },
        singleLine = true,
        cursorBrush = SolidColor(Color.Transparent),
        textStyle = TextStyle(color = Color.Transparent),
        keyboardOptions = KeyboardOptions(keyboardType = KeyboardType.NumberPassword, imeAction = ImeAction.Done),
    ) { inner ->
        Box(contentAlignment = Alignment.Center) {
            Box(Modifier.size(1.dp).alpha(0f)) { inner() }
            Row(horizontalArrangement = Arrangement.spacedBy(Spacing.md)) {
                repeat(length) { index ->
                    val isActive = focused && index == minOf(code.length, length - 1)
                    val scale by animateFloatAsState(if (isActive) 1.06f else 1f, spring(0.55f, 195f), label = "box")
                    val shape = RoundedCornerShape(Radius.md)
                    val borderColor = when {
                        hasError -> colors.destructive
                        isActive -> colors.foreground(0.6f)
                        else -> Color.Transparent
                    }
                    Box(
                        Modifier
                            .graphicsLayer { scaleX = scale; scaleY = scale }
                            .size(48.dp)
                            .background(colors.background, shape)
                            .border(1.5.dp, borderColor, shape),
                        contentAlignment = Alignment.Center,
                    ) {
                        AnimatedContent(
                            targetState = code.getOrNull(index),
                            transitionSpec = { (scaleIn(initialScale = 0.5f) + fadeIn()) togetherWith fadeOut(tween(120)) },
                            label = "digit",
                        ) { char ->
                            Text(
                                char?.toString() ?: "",
                                style = TextStyle(fontSize = 18.sp, fontWeight = FontWeight.Medium),
                                color = colors.foreground,
                            )
                        }
                    }
                }
            }
        }
    }
}

// endregion

// region Terms

/** "By signing up you'll be accepted our terms and policies." with a tappable link. */
@Composable
internal fun TermsNotice(onOpen: () -> Unit) {
    val color = AppTheme.colors.foreground(0.5f)
    val text = buildAnnotatedString {
        append("By signing up you'll be accepted\nour ")
        withLink(
            LinkAnnotation.Clickable(
                tag = "terms",
                styles = TextLinkStyles(SpanStyle(textDecoration = TextDecoration.Underline)),
            ) { onOpen() },
        ) { append("terms and policies.") }
    }
    Text(
        text,
        style = TextStyle(fontSize = 12.sp, lineHeight = 16.sp, textAlign = TextAlign.Center),
        color = color,
        modifier = Modifier.fillMaxWidth(),
    )
}

/** Sheet with placeholder legal copy. Replace the text with your own policies. */
@OptIn(ExperimentalMaterial3Api::class)
@Composable
internal fun TermsSheet(onDismiss: () -> Unit) {
    val colors = AppTheme.colors
    val state = rememberModalBottomSheetState()
    val scope = rememberCoroutineScope()
    ModalBottomSheet(onDismissRequest = onDismiss, sheetState = state, containerColor = colors.elevated) {
        Box(Modifier.fillMaxWidth().padding(horizontal = Spacing.xs)) {
            Text(
                "Terms and policies",
                style = AppTheme.type.lgMedium.copy(fontWeight = FontWeight.SemiBold),
                color = colors.foreground,
                modifier = Modifier.align(Alignment.Center),
            )
            TextButton(
                onClick = { scope.launch { state.hide() }.invokeOnCompletion { onDismiss() } },
                modifier = Modifier.align(Alignment.CenterEnd),
            ) {
                Text("Done", style = AppTheme.type.baseSemibold, color = colors.foreground)
            }
        }
        Column(
            Modifier
                .fillMaxWidth()
                .verticalScroll(rememberScrollState())
                .padding(Spacing.md)
                .navigationBarsPadding(),
            verticalArrangement = Arrangement.spacedBy(Spacing.md),
        ) {
            TermsSection("Terms of use", "Replace this text with your terms of use. It is shown from the sign-in screens.")
            TermsSection("Privacy policy", "Replace this text with your privacy policy. Describe what data the app collects and why.")
            TermsSection("Content", "Describe how audiobooks, subscriptions and user-generated content are handled.")
            Spacer(Modifier.height(Spacing.md))
        }
    }
}

@Composable
private fun TermsSection(title: String, body: String) {
    Column(verticalArrangement = Arrangement.spacedBy(Spacing.xs)) {
        Text(title, style = AppTheme.type.xlSemibold, color = AppTheme.colors.foreground)
        Text(body, style = AppTheme.type.base, color = AppTheme.colors.foregroundMuted)
    }
}

// endregion

// region Divider

/** "— or —" separator. */
@Composable
internal fun OrDivider() {
    val colors = AppTheme.colors
    Row(
        Modifier.width(200.dp),
        verticalAlignment = Alignment.CenterVertically,
        horizontalArrangement = Arrangement.spacedBy(Spacing.sm),
    ) {
        Box(Modifier.weight(1f).height(0.5.dp).background(colors.border))
        Text("or", style = TextStyle(fontSize = 12.sp, fontWeight = FontWeight.Medium), color = colors.foreground(0.7f))
        Box(Modifier.weight(1f).height(0.5.dp).background(colors.border))
    }
}

// endregion

/** Local, offline validation rules used by the auth screens. */
internal object AuthValidation {
    /** Number of digits in the verification code. */
    const val CODE_LENGTH = 4
    /** Minimum password length. */
    const val MIN_PASSWORD_LENGTH = 8

    private val emailPattern = Regex("[A-Z0-9a-z._%+\\-]+@[A-Za-z0-9.\\-]+\\.[A-Za-z]{2,}")

    fun isValidEmail(value: String): Boolean = emailPattern.matches(value.trim())

    /** A user-facing message, or `null` when the password is acceptable. */
    fun passwordIssue(value: String): String? = when {
        value.length < MIN_PASSWORD_LENGTH -> "Use at least $MIN_PASSWORD_LENGTH characters."
        !value.any { it in 'A'..'Z' || it in 'a'..'z' } || !value.any { it in '0'..'9' } ->
            "Include at least one letter and one number."
        else -> null
    }
}
