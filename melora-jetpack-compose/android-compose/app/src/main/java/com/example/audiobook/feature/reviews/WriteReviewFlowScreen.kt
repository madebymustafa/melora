package com.example.audiobook.feature.reviews

import androidx.compose.animation.AnimatedContent
import androidx.compose.animation.core.Animatable
import androidx.compose.animation.core.FastOutSlowInEasing
import androidx.compose.animation.core.LinearOutSlowInEasing
import androidx.compose.animation.core.Spring
import androidx.compose.animation.core.spring
import androidx.compose.animation.core.tween
import androidx.compose.animation.fadeIn
import androidx.compose.animation.fadeOut
import androidx.compose.animation.scaleIn
import androidx.compose.animation.slideInHorizontally
import androidx.compose.animation.slideOutHorizontally
import androidx.compose.animation.togetherWith
import androidx.compose.foundation.Canvas
import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.ExperimentalLayoutApi
import androidx.compose.foundation.layout.FlowRow
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.WindowInsets
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.imePadding
import androidx.compose.foundation.layout.navigationBars
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.statusBars
import androidx.compose.foundation.layout.windowInsetsPadding
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material3.Text
import androidx.compose.material3.TextField
import androidx.compose.material3.TextFieldDefaults
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableIntStateOf
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.saveable.rememberSaveable
import androidx.compose.runtime.setValue
import androidx.compose.runtime.snapshots.SnapshotStateSet
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.focus.FocusRequester
import androidx.compose.ui.focus.focusRequester
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.Path
import androidx.compose.ui.graphics.PathMeasure
import androidx.compose.ui.graphics.StrokeCap
import androidx.compose.ui.graphics.StrokeJoin
import androidx.compose.ui.graphics.drawscope.Stroke
import androidx.compose.ui.graphics.graphicsLayer
import androidx.compose.ui.hapticfeedback.HapticFeedbackType
import androidx.compose.ui.platform.LocalFocusManager
import androidx.compose.ui.platform.LocalHapticFeedback
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import com.example.audiobook.core.AppServices
import com.example.audiobook.core.Book
import com.example.audiobook.core.Review
import com.example.audiobook.designsystem.AppTheme
import com.example.audiobook.designsystem.KitIcon
import com.example.audiobook.designsystem.Radius
import com.example.audiobook.designsystem.Spacing
import com.example.audiobook.designsystem.appear
import com.example.audiobook.designsystem.breathing
import com.example.audiobook.designsystem.components.Avatar
import com.example.audiobook.designsystem.components.BookCover
import com.example.audiobook.designsystem.components.PrimaryButton
import com.example.audiobook.designsystem.hexColor
import com.example.audiobook.designsystem.pressable
import com.example.audiobook.designsystem.reduceMotion
import java.time.LocalDate
import java.util.UUID
import kotlin.math.cos
import kotlin.math.sin
import kotlinx.coroutines.delay
import kotlinx.coroutines.launch

/**
 * Full-screen "Write a review" flow: (1) pick emotions, (2) rate and write,
 * then a short success state. [onFinish] fires when the user leaves the flow.
 */
@Composable
fun WriteReviewFlowScreen(bookId: String, onFinish: () -> Unit) {
    val book = AppServices.repository.book(bookId) ?: return
    WriteReviewFlow(
        book = book,
        onFinish = onFinish,
        modifier = Modifier
            .fillMaxSize()
            .background(AppTheme.colors.background)
            .windowInsetsPadding(WindowInsets.statusBars)
            .windowInsetsPadding(WindowInsets.navigationBars)
            .imePadding(),
    )
}

private enum class ReviewStep { Feelings, Write, Success }

private data class ReviewEmotion(val emoji: String, val label: String)

private val emotions = listOf(
    ReviewEmotion("😂", "Funny"), ReviewEmotion("🥰", "Heartwarming"),
    ReviewEmotion("😴", "Boring"), ReviewEmotion("😕", "Confusing"),
    ReviewEmotion("😊", "Cozy"), ReviewEmotion("🧑‍🏫", "Informative"),
    ReviewEmotion("💡", "Inspiring"), ReviewEmotion("🤯", "Mind-blowing"),
    ReviewEmotion("💪", "Motivating"), ReviewEmotion("📖", "Page-turner"),
    ReviewEmotion("🙄", "Predictable"), ReviewEmotion("😮", "Unpredictable"),
)

private const val CHARACTER_LIMIT = 500

/** The review flow itself, hosted full screen or inside a sheet. Submitted reviews go to [SubmittedReviews]. */
@Composable
internal fun WriteReviewFlow(book: Book, onFinish: () -> Unit, modifier: Modifier = Modifier) {
    var step by rememberSaveable { mutableStateOf(ReviewStep.Feelings) }
    val selected = remember { SnapshotStateSet<String>() }
    var rating by rememberSaveable { mutableIntStateOf(0) }
    var text by rememberSaveable { mutableStateOf("") }
    val focusManager = LocalFocusManager.current

    fun submit() {
        val review = Review(
            id = UUID.randomUUID().toString(),
            bookId = book.id,
            userName = "You",
            rating = rating,
            text = text.trim(),
            tags = emotions.filter { it.label in selected }.map { it.label.lowercase() },
            likes = 0,
            comments = 0,
            date = LocalDate.now().toString(),
        )
        focusManager.clearFocus()
        SubmittedReviews.add(review)
        step = ReviewStep.Success
    }

    AnimatedContent(
        targetState = step,
        modifier = modifier,
        transitionSpec = {
            if (targetState == ReviewStep.Success) {
                (fadeIn(tween(300)) + scaleIn(tween(300), initialScale = 0.96f)) togetherWith fadeOut(tween(200))
            } else {
                val forward = targetState.ordinal > initialState.ordinal
                val sign = if (forward) 1 else -1
                (slideInHorizontally(tween(320)) { sign * 60 } + fadeIn(tween(320))) togetherWith
                    (slideOutHorizontally(tween(320)) { -sign * 60 } + fadeOut(tween(200)))
            }
        },
        label = "reviewStep",
    ) { current ->
        when (current) {
            ReviewStep.Feelings -> FeelingsStep(
                selected = selected,
                onBack = onFinish,
                onNext = { step = ReviewStep.Write },
            )
            ReviewStep.Write -> WriteStep(
                book = book,
                rating = rating,
                onRating = { rating = it },
                text = text,
                onText = { text = it.take(CHARACTER_LIMIT) },
                onCancel = onFinish,
                onSend = ::submit,
            )
            ReviewStep.Success -> SuccessStep(rating, onDone = onFinish)
        }
    }
}

// Step 1: feelings

@OptIn(ExperimentalLayoutApi::class)
@Composable
private fun FeelingsStep(selected: SnapshotStateSet<String>, onBack: () -> Unit, onNext: () -> Unit) {
    val colors = AppTheme.colors
    val haptics = LocalHapticFeedback.current
    Column(
        Modifier
            .fillMaxSize()
            .padding(horizontal = Spacing.md)
            .padding(top = Spacing.lg, bottom = Spacing.xs),
        verticalArrangement = Arrangement.spacedBy(Spacing.md),
    ) {
        Row(
            Modifier.pressable(onClick = onBack),
            verticalAlignment = Alignment.CenterVertically,
            horizontalArrangement = Arrangement.spacedBy(Spacing.sm),
        ) {
            KitIcon("chevron.left", size = 20.dp, tint = colors.foreground)
            Text("Back", style = AppTheme.type.lgMedium, color = colors.foreground)
        }
        Spacer(Modifier.weight(1f))
        val shape = RoundedCornerShape(Radius.xl)
        Column(
            Modifier
                .fillMaxWidth()
                .background(colors.elevated, shape)
                .border(0.5.dp, colors.border, shape)
                .padding(Spacing.lg),
            horizontalAlignment = Alignment.CenterHorizontally,
            verticalArrangement = Arrangement.spacedBy(Spacing.sm),
        ) {
            Text(
                "How did this title make you feel?",
                style = AppTheme.type.lgMedium,
                color = colors.foreground,
                textAlign = TextAlign.Center,
            )
            Text(
                "Pick the emotions that best match your listening experience.",
                style = AppTheme.type.xs,
                color = colors.foregroundMuted,
                textAlign = TextAlign.Center,
                modifier = Modifier.padding(horizontal = Spacing.sm),
            )
            FlowRow(
                Modifier
                    .fillMaxWidth()
                    .padding(top = Spacing.sm),
                horizontalArrangement = Arrangement.spacedBy(10.dp, Alignment.CenterHorizontally),
                verticalArrangement = Arrangement.spacedBy(12.dp),
            ) {
                emotions.forEachIndexed { offset, emotion ->
                    val isSelected = emotion.label in selected
                    EmotionChip(emotion, isSelected, Modifier.appear(100 + offset * 40, offset = 8.dp)) {
                        haptics.performHapticFeedback(HapticFeedbackType.SegmentTick)
                        if (!selected.add(emotion.label)) selected.remove(emotion.label)
                    }
                }
            }
        }
        PrimaryButton("Next", onClick = onNext)
    }
}

@Composable
private fun EmotionChip(emotion: ReviewEmotion, isSelected: Boolean, modifier: Modifier, onClick: () -> Unit) {
    val colors = AppTheme.colors
    Row(
        modifier
            .height(40.dp)
            .pressable(onClick = onClick)
            .border(
                if (isSelected) 1.dp else 0.5.dp,
                if (isSelected) colors.foreground(0.9f) else colors.border,
                CircleShape,
            )
            .padding(horizontal = Spacing.md),
        verticalAlignment = Alignment.CenterVertically,
        horizontalArrangement = Arrangement.spacedBy(Spacing.xs),
    ) {
        Text(emotion.emoji, fontSize = 12.sp)
        Text(
            emotion.label,
            style = if (isSelected) AppTheme.type.smMedium else AppTheme.type.sm,
            color = if (isSelected) colors.foreground else colors.foreground(0.6f),
        )
    }
}

// Step 2: rate and write

@Composable
private fun WriteStep(
    book: Book,
    rating: Int,
    onRating: (Int) -> Unit,
    text: String,
    onText: (String) -> Unit,
    onCancel: () -> Unit,
    onSend: () -> Unit,
) {
    val repo = AppServices.repository
    val colors = AppTheme.colors
    val canSend = rating > 0 && text.isNotBlank()
    val focus = remember { FocusRequester() }
    LaunchedEffect(Unit) {
        delay(450)
        runCatching { focus.requestFocus() }
    }

    Column(
        Modifier
            .fillMaxSize()
            .padding(horizontal = Spacing.md)
            .padding(top = Spacing.lg, bottom = Spacing.xs),
        verticalArrangement = Arrangement.spacedBy(Spacing.md),
    ) {
        Row(Modifier.fillMaxWidth(), verticalAlignment = Alignment.CenterVertically) {
            Text(
                "Cancel",
                style = AppTheme.type.base,
                color = colors.foreground,
                modifier = Modifier.pressable(onClick = onCancel),
            )
            Spacer(Modifier.weight(1f))
            Box(
                Modifier
                    .graphicsLayer { alpha = if (canSend) 1f else 0.4f }
                    .height(40.dp)
                    .pressable(enabled = canSend, onClick = onSend)
                    .background(colors.primary, CircleShape)
                    .padding(horizontal = Spacing.lg),
                contentAlignment = Alignment.Center,
            ) {
                Text("Send", style = AppTheme.type.baseMedium, color = colors.primaryForeground)
            }
        }

        val rowShape = RoundedCornerShape(Radius.md)
        Row(
            Modifier
                .fillMaxWidth()
                .background(colors.elevated, rowShape)
                .border(0.5.dp, colors.border, rowShape)
                .padding(Spacing.xs),
            verticalAlignment = Alignment.CenterVertically,
            horizontalArrangement = Arrangement.spacedBy(Spacing.sm),
        ) {
            BookCover(book, width = 56.dp)
            Column(verticalArrangement = Arrangement.spacedBy(2.dp)) {
                Text(book.title, style = AppTheme.type.xsMedium, color = colors.foreground)
                Text(repo.author(book.authorId)?.name.orEmpty(), style = AppTheme.type.xs, color = colors.foreground(0.7f))
            }
        }

        val cardShape = RoundedCornerShape(Radius.xl)
        Column(
            Modifier
                .weight(1f)
                .fillMaxWidth()
                .background(colors.elevated, cardShape)
                .border(0.5.dp, colors.border, cardShape)
                .padding(Spacing.md),
            verticalArrangement = Arrangement.spacedBy(Spacing.sm),
        ) {
            Row(Modifier.weight(1f), horizontalArrangement = Arrangement.spacedBy(Spacing.sm)) {
                Avatar(image = repo.user.avatarImage, symbol = repo.user.avatarSymbol, size = 32.dp)
                TextField(
                    value = text,
                    onValueChange = onText,
                    modifier = Modifier
                        .weight(1f)
                        .fillMaxSize()
                        .focusRequester(focus),
                    textStyle = AppTheme.type.lg.copy(color = colors.foreground),
                    placeholder = { Text("Share your thoughts…", style = AppTheme.type.lg, color = colors.foregroundMuted) },
                    colors = TextFieldDefaults.colors(
                        focusedContainerColor = Color.Transparent,
                        unfocusedContainerColor = Color.Transparent,
                        focusedIndicatorColor = Color.Transparent,
                        unfocusedIndicatorColor = Color.Transparent,
                        cursorColor = colors.foreground,
                    ),
                )
            }
            // Rating keeps the keyboard up so the reader can keep typing.
            Box(
                Modifier
                    .fillMaxWidth()
                    .background(colors.background, RoundedCornerShape(Radius.lg))
                    .padding(vertical = Spacing.md),
                contentAlignment = Alignment.Center,
            ) {
                StarRatingInput(
                    rating = rating,
                    onRatingChange = onRating,
                    size = 32.dp,
                    spacing = 8.dp,
                    filledColor = if (colors.isDark) hexColor("#F0ABFC") else hexColor("#C026D3"),
                )
            }
        }
    }
}

// Success

@Composable
private fun SuccessStep(rating: Int, onDone: () -> Unit) {
    val colors = AppTheme.colors
    Column(
        Modifier
            .fillMaxSize()
            .padding(bottom = Spacing.xs),
        horizontalAlignment = Alignment.CenterHorizontally,
        verticalArrangement = Arrangement.spacedBy(Spacing.lg),
    ) {
        Spacer(Modifier.weight(1f))
        ReviewSuccessBadge(Modifier.height(220.dp).fillMaxWidth())
        Column(
            Modifier.padding(horizontal = Spacing.lg),
            horizontalAlignment = Alignment.CenterHorizontally,
            verticalArrangement = Arrangement.spacedBy(Spacing.sm),
        ) {
            Text("Thanks for your review!", style = AppTheme.type.title, color = colors.foreground, modifier = Modifier.appear(700))
            Text(
                "Your thoughts help other listeners find their next story.",
                style = AppTheme.type.base,
                color = colors.foregroundMuted,
                textAlign = TextAlign.Center,
                modifier = Modifier.appear(800),
            )
            StarRatingDisplay(
                rating.toDouble(),
                size = 22.dp,
                spacing = 6.dp,
                modifier = Modifier
                    .padding(top = Spacing.xs)
                    .appear(900),
            )
        }
        Spacer(Modifier.weight(1f))
        PrimaryButton(
            "Done",
            modifier = Modifier
                .padding(horizontal = Spacing.md)
                .appear(1000),
            onClick = onDone,
        )
    }
}

/** Pops in a badge, draws its checkmark and bursts a little confetti. */
@Composable
private fun ReviewSuccessBadge(modifier: Modifier = Modifier) {
    val colors = AppTheme.colors
    val haptics = LocalHapticFeedback.current
    val reduce = reduceMotion()
    val badge = remember { Animatable(0f) }
    val check = remember { Animatable(0f) }
    val burst = remember { Animatable(0f) }
    val palette = listOf(colors.warning, colors.successBright, colors.info, colors.destructive, colors.foreground)

    LaunchedEffect(Unit) {
        launch {
            delay(100)
            badge.animateTo(1f, spring(dampingRatio = 0.55f, stiffness = Spring.StiffnessMediumLow))
        }
        delay(150)
        haptics.performHapticFeedback(HapticFeedbackType.Confirm)
        delay(300)
        check.animateTo(1f, tween(400, easing = FastOutSlowInEasing))
        delay(250)
        if (!reduce) burst.animateTo(1f, tween(1300, easing = LinearOutSlowInEasing))
    }

    Box(modifier, contentAlignment = Alignment.Center) {
        for (index in 0 until 18) {
            val angle = index / 18.0 * 2 * Math.PI + (index % 3) * 0.12
            val distance = 80 + (index * 37) % 50
            val even = index % 2 == 0
            Box(
                Modifier
                    .graphicsLayer {
                        val p = ((burst.value * 1.3f - (index % 4) * 0.04f) / 1.3f).coerceIn(0f, 1f)
                        translationX = (cos(angle) * distance * p).toFloat() * density
                        translationY = (sin(angle) * distance * p).toFloat() * density
                        rotationZ = index * 70f * p
                        alpha = if (burst.value == 0f) 0f else 1f - p
                    }
                    .size(width = if (even) 8.dp else 5.dp, height = if (even) 5.dp else 10.dp)
                    .background(palette[index % palette.size], RoundedCornerShape(2.dp)),
            )
        }
        Box(
            Modifier
                .breathing(amount = 0.03f, periodMillis = 3000)
                .graphicsLayer {
                    val s = if (reduce) 1f else 0.2f + 0.8f * badge.value
                    scaleX = s; scaleY = s
                    alpha = badge.value.coerceIn(0f, 1f)
                }
                .size(104.dp)
                .background(colors.success, CircleShape),
            contentAlignment = Alignment.Center,
        ) {
            Canvas(Modifier.size(width = 44.dp, height = 34.dp)) {
                val path = Path().apply {
                    moveTo(0f, size.height / 2 + size.height * 0.1f)
                    lineTo(size.width * 0.36f, size.height)
                    lineTo(size.width, 0f)
                }
                val measure = PathMeasure().apply { setPath(path, false) }
                val partial = Path()
                measure.getSegment(0f, measure.length * check.value, partial, true)
                drawPath(partial, Color.White, style = Stroke(7.dp.toPx(), cap = StrokeCap.Round, join = StrokeJoin.Round))
            }
        }
    }
}
