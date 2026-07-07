package com.example.audiobook.feature.aichat

import androidx.compose.animation.core.LinearOutSlowInEasing
import androidx.compose.animation.core.animateDpAsState
import androidx.compose.animation.core.animateFloatAsState
import androidx.compose.animation.core.spring
import androidx.compose.animation.core.tween
import androidx.compose.foundation.border
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.offset
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.requiredSize
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableFloatStateOf
import androidx.compose.runtime.mutableIntStateOf
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clipToBounds
import androidx.compose.ui.draw.drawBehind
import androidx.compose.ui.draw.drawWithContent
import androidx.compose.ui.draw.rotate
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.graphics.BlendMode
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.CompositingStrategy
import androidx.compose.ui.graphics.drawscope.Stroke
import androidx.compose.ui.graphics.graphicsLayer
import androidx.compose.ui.hapticfeedback.HapticFeedbackType
import androidx.compose.ui.layout.ContentScale
import androidx.compose.ui.platform.LocalHapticFeedback
import androidx.compose.ui.semantics.contentDescription
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.text.SpanStyle
import androidx.compose.ui.text.TextLayoutResult
import androidx.compose.ui.text.buildAnnotatedString
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.withStyle
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import com.example.audiobook.app.LocalNavigator
import com.example.audiobook.designsystem.AppTheme
import com.example.audiobook.designsystem.GlassBackdrop
import com.example.audiobook.designsystem.KitIcon
import com.example.audiobook.designsystem.Spacing
import com.example.audiobook.designsystem.appear
import com.example.audiobook.designsystem.components.AppScreen
import com.example.audiobook.designsystem.components.KitImage
import com.example.audiobook.designsystem.components.TitleStyle
import com.example.audiobook.designsystem.glass
import com.example.audiobook.designsystem.glassSource
import com.example.audiobook.designsystem.hexColor
import com.example.audiobook.designsystem.pressable
import com.example.audiobook.designsystem.reduceMotion
import kotlinx.coroutines.delay
import kotlin.math.max
import kotlin.random.Random

private const val WORDS_PER_LINE = 6
private const val WINDOW = 6
private val LINE_HEIGHT = 28.dp

/** "Talk to a Character": the portrait inside two glass rings, a karaoke-style transcript and the voice controls. */
@Composable
internal fun AITalkScreen(bookId: String, session: AIChatSession) {
    val navigator = LocalNavigator.current
    val persona = session.persona
    val reduce = reduceMotion()
    val haptics = LocalHapticFeedback.current
    var nextSuggestion by remember { mutableIntStateOf(0) }
    HidesMiniPlayer()

    val passage = run {
        val reply = session.messages.lastOrNull { it.role == AIChatRole.Assistant && it.text.isNotEmpty() }
        if (reply != null && (session.messages.size > persona.history.size + 1 || persona.spokenSample == null)) reply.text
        else persona.spokenSample ?: session.messages.lastOrNull { it.role == AIChatRole.Assistant }?.text.orEmpty()
    }
    val words = remember(passage) { passage.split(" ").filter { it.isNotEmpty() } }
    var cursor by remember { mutableIntStateOf(0) }
    LaunchedEffect(passage) {
        cursor = if (reduce) 14 else 0
        if (reduce) return@LaunchedEffect
        while (cursor < max(words.size - WINDOW, 0)) {
            delay(380)
            cursor++
        }
    }
    val isSpeaking = !reduce && (session.isReplying || cursor < max(words.size - WINDOW, 0))
    var replyingSeen by remember { mutableStateOf(session.isReplying) }
    LaunchedEffect(session.isReplying) {
        if (replyingSeen != session.isReplying) haptics.performHapticFeedback(HapticFeedbackType.ContextClick)
        replyingSeen = session.isReplying
    }

    val photoPicker = rememberPhotoPicker { session.send(it) }

    fun askNext() {
        val list = persona.suggestions
        if (list.isEmpty()) return
        session.send(list[nextSuggestion % list.size])
        nextSuggestion++
    }

    fun openTranscript() {
        val previous = navigator.backStack.getOrNull(navigator.backStack.size - 2)
        if (previous == chatRoute(bookId, persona)) navigator.pop() else navigator.push(chatRoute(bookId, persona))
    }

    AppScreen(title = "", titleStyle = TitleStyle.None) { padding ->
        Column(
            Modifier.fillMaxSize().padding(top = padding.calculateTopPadding() + 80.dp - 56.dp + Spacing.md),
            horizontalAlignment = Alignment.CenterHorizontally,
        ) {
            Hero(persona, isSpeaking, Modifier.appear())
            Spacer(Modifier.height(Spacing.lg))
            Transcript(words, cursor)
            Spacer(Modifier.weight(1f))
            Row(
                Modifier
                    .fillMaxWidth()
                    .padding(Spacing.md)
                    .padding(bottom = composerBottomInset()),
                horizontalArrangement = Arrangement.spacedBy(Spacing.lg, Alignment.CenterHorizontally),
                verticalAlignment = Alignment.CenterVertically,
            ) {
                AICircleButton("icon-plus", "Add photo") { photoPicker.pickFromLibrary() }
                AICircleButton("icon-feather", "Transcript", onClick = ::openTranscript)
                MicButton(enabled = !session.isReplying, onClick = ::askNext)
            }
        }
    }
}

// region Hero

/** Two glass rings over the artwork. While the character speaks they pulse to a simulated voice level. */
@Composable
private fun Hero(persona: AIPersona, isSpeaking: Boolean, modifier: Modifier = Modifier) {
    var voiceLevel by remember { mutableFloatStateOf(0f) }
    LaunchedEffect(isSpeaking) {
        if (!isSpeaking) {
            voiceLevel = 0f
            return@LaunchedEffect
        }
        while (true) {
            voiceLevel = Random.nextDouble(0.25, 1.0).toFloat()
            delay(Random.nextLong(140, 261))
            voiceLevel = Random.nextDouble(0.0, 0.3).toFloat()
            delay(Random.nextLong(90, 181))
        }
    }
    val outer by animateFloatAsState(voiceLevel, spring(dampingRatio = 0.55f, stiffness = 385f), label = "outer")
    val inner by animateFloatAsState(voiceLevel, spring(dampingRatio = 0.5f, stiffness = 584f), label = "inner")

    GlassBackdrop {
        Box(modifier.size(260.dp), contentAlignment = Alignment.Center) {
            // Orange sculptural artwork: the wave behind, the blurred backdrop on top.
            Box(Modifier.requiredSize(470.dp).glassSource(), contentAlignment = Alignment.Center) {
                KitImage(
                    "talk-wave",
                    Modifier.offset(4.dp, (-4).dp).size(352.575.dp).rotate(-25.54f),
                    contentScale = ContentScale.Fit,
                )
                KitImage("talk-bg", Modifier.offset(y = (-1).dp).size(386.313.dp), contentScale = ContentScale.Fit)
            }
            Box(
                Modifier
                    .size(260.dp)
                    .graphicsLayer { scaleX = 1 + outer * 0.05f; scaleY = scaleX }
                    .glass(CircleShape),
            )
            Box(
                Modifier
                    .size(200.dp)
                    .graphicsLayer { scaleX = 1 + inner * 0.08f; scaleY = scaleX }
                    .glass(CircleShape),
            )
            AIPortrait(
                persona, size = 128.dp,
                modifier = Modifier.border(2.dp, AppTheme.colors.background, CircleShape),
            )
        }
    }
}

// endregion

// region Transcript

/** Spoken words are dim, the current phrase is bright, upcoming words are dim again. */
@Composable
private fun Transcript(words: List<String>, cursor: Int) {
    val colors = AppTheme.colors
    val dim = colors.foreground(0.6f)
    val underline = hexColor("#10B981")
    val text = remember(words, cursor, colors) {
        buildAnnotatedString {
            words.forEachIndexed { index, word ->
                val active = index >= cursor && index < cursor + WINDOW
                withStyle(SpanStyle(color = if (active) colors.foreground else dim)) {
                    append(word)
                    if (index != words.lastIndex) append(" ")
                }
            }
        }
    }
    // Word ranges drawn with a green underline.
    val marked = remember(words) {
        var position = 0
        buildList {
            words.forEach { word ->
                if (word.trim { !it.isLetterOrDigit() }.lowercase() == "duke") add(position until position + word.length)
                position += word.length + 1
            }
        }
    }
    var layout by remember { mutableStateOf<TextLayoutResult?>(null) }
    val lineOffset by animateDpAsState(
        LINE_HEIGHT * max(0, cursor / WORDS_PER_LINE - 3),
        tween(300, easing = LinearOutSlowInEasing),
        label = "lineOffset",
    )
    Box(
        Modifier
            .fillMaxWidth()
            .padding(horizontal = Spacing.lg + Spacing.md)
            .height(300.dp)
            .clipToBounds()
            .graphicsLayer(compositingStrategy = CompositingStrategy.Offscreen)
            .drawWithContent {
                drawContent()
                drawRect(
                    Brush.verticalGradient(
                        0f to Color.Black.copy(alpha = 0.1f),
                        0.2f to Color.Black,
                        0.78f to Color.Black,
                        1f to Color.Transparent,
                    ),
                    blendMode = BlendMode.DstIn,
                )
            },
    ) {
        Text(
            text,
            fontSize = 20.sp,
            fontWeight = FontWeight.Medium,
            lineHeight = 32.sp,
            style = AppTheme.type.base,
            onTextLayout = { layout = it },
            modifier = Modifier
                .fillMaxWidth()
                .offset(y = -lineOffset)
                .drawBehind {
                    val result = layout ?: return@drawBehind
                    marked.forEach { range ->
                        if (range.last >= result.layoutInput.text.length) return@forEach
                        val line = result.getLineForOffset(range.first)
                        val y = result.getLineBaseline(line) + 3.dp.toPx()
                        val start = result.getHorizontalPosition(range.first, true)
                        val end = result.getHorizontalPosition(range.last + 1, true)
                        drawLine(underline, Offset(start, y), Offset(end, y), strokeWidth = 1.dp.toPx())
                    }
                },
        )
    }
}

// endregion

/** Pink microphone button with a soft ring that asks the next suggested question. */
@Composable
private fun MicButton(enabled: Boolean, onClick: () -> Unit) {
    val ring = AIColors.micRing()
    Box(
        Modifier
            .size(48.dp)
            .pressable(enabled = enabled, onClick = onClick)
            .drawBehind {
                drawCircle(ring, radius = size.minDimension / 2 + 2.dp.toPx(), style = Stroke(4.dp.toPx()))
                drawCircle(AIColors.mic)
            }
            .semantics { contentDescription = "Ask a question" },
        contentAlignment = Alignment.Center,
    ) {
        KitIcon("icon-mic", size = 16.dp, tint = Color.White)
    }
}
