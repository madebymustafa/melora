package com.example.audiobook.feature.onboarding

import androidx.compose.animation.AnimatedContent
import androidx.compose.animation.AnimatedVisibility
import androidx.compose.animation.core.Animatable
import androidx.compose.animation.core.Spring
import androidx.compose.animation.core.animateDpAsState
import androidx.compose.animation.core.animateFloatAsState
import androidx.compose.animation.core.spring
import androidx.compose.animation.core.tween
import androidx.compose.animation.fadeIn
import androidx.compose.animation.fadeOut
import androidx.compose.animation.scaleIn
import androidx.compose.animation.scaleOut
import androidx.compose.animation.slideInHorizontally
import androidx.compose.animation.slideOutHorizontally
import androidx.compose.animation.togetherWith
import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.gestures.detectHorizontalDragGestures
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.WindowInsets
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.navigationBars
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.layout.windowInsetsPadding
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableIntStateOf
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.rememberCoroutineScope
import androidx.compose.runtime.saveable.rememberSaveable
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.graphicsLayer
import androidx.compose.ui.hapticfeedback.HapticFeedbackType
import androidx.compose.ui.input.pointer.pointerInput
import androidx.compose.ui.platform.LocalHapticFeedback
import androidx.compose.ui.text.TextStyle
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import com.example.audiobook.designsystem.AppTheme
import com.example.audiobook.designsystem.Spacing
import com.example.audiobook.designsystem.appear
import com.example.audiobook.designsystem.components.KitImage
import com.example.audiobook.designsystem.pressable
import kotlinx.coroutines.launch

private data class WalkthroughPage(val image: String, val title: String, val message: String)

private val pages = listOf(
    WalkthroughPage(
        "walkthrough-1",
        "Discover stories you'll love",
        "Explore books, audiobooks, and genres tailored to your taste, from timeless classics to hidden gems.",
    ),
    WalkthroughPage(
        "walkthrough-2",
        "Read or listen, anytime",
        "Your stories, always with you, wherever life takes you, in every moment.",
    ),
    WalkthroughPage(
        "walkthrough-3",
        "Share your journey",
        "Earn badges, post reviews, and see what friends are reading, build your own reading story.",
    ),
)

private val pageSpring = spring<Float>(dampingRatio = 0.78f, stiffness = 130f)

/**
 * Three-page introduction shown on first launch.
 *
 * The illustration cross-fades between pages, the text slides in the swipe
 * direction and the page indicator stretches to the active page. Swipe
 * left/right or use the buttons.
 */
@Composable
fun WalkthroughScreen(onFinish: () -> Unit) {
    var index by rememberSaveable { mutableIntStateOf(0) }
    var forward by remember { mutableStateOf(true) }
    val drag = remember { Animatable(0f) }
    val scope = rememberCoroutineScope()
    val haptics = LocalHapticFeedback.current
    val isLast = index == pages.lastIndex

    fun advance(step: Int, finishAtEnd: Boolean = true) {
        val next = index + step
        if (next !in pages.indices) {
            if (next >= pages.size && finishAtEnd) onFinish()
            return
        }
        forward = step > 0
        index = next
        haptics.performHapticFeedback(HapticFeedbackType.SegmentTick)
    }

    Box(
        Modifier
            .fillMaxSize()
            .background(AppTheme.colors.background)
            .pointerInput(Unit) {
                var total = 0f
                detectHorizontalDragGestures(
                    onDragStart = { total = 0f },
                    onDragEnd = {
                        val step = when {
                            total < -60.dp.toPx() -> 1
                            total > 60.dp.toPx() -> -1
                            else -> 0
                        }
                        scope.launch { drag.animateTo(0f, pageSpring) }
                        if (step != 0) advance(step, finishAtEnd = false)
                    },
                    onDragCancel = { scope.launch { drag.animateTo(0f, pageSpring) } },
                ) { change, amount ->
                    change.consume()
                    total += amount
                    scope.launch { drag.snapTo(total) }
                }
            },
    ) {
        // 603 dp illustration under the status bar; the second page sits higher, as in the design.
        AnimatedContent(
            targetState = index,
            transitionSpec = {
                (fadeIn(tween(380)) + scaleIn(tween(380), initialScale = 1.04f)) togetherWith
                    (fadeOut(tween(280)) + scaleOut(tween(280), targetScale = 0.97f))
            },
            label = "walkthrough-art",
            modifier = Modifier.fillMaxWidth().height(603.dp),
        ) { page ->
            KitImage(
                pages[page].image,
                Modifier
                    .fillMaxSize()
                    .graphicsLayer {
                        translationX = drag.value * 0.4f
                        translationY = (if (page == 1) -35 else 16).dp.toPx()
                    },
            )
        }

        Card(
            index = index,
            forward = forward,
            isLast = isLast,
            onNext = { advance(1) },
            onSkip = onFinish,
            modifier = Modifier
                .align(Alignment.BottomCenter)
                .windowInsetsPadding(WindowInsets.navigationBars)
                .padding(horizontal = Spacing.md)
                .padding(bottom = Spacing.md)
                .fillMaxWidth()
                .height(458.dp)
                .appear(100, offset = 40.dp),
        )
    }
}

@Composable
private fun Card(
    index: Int,
    forward: Boolean,
    isLast: Boolean,
    onNext: () -> Unit,
    onSkip: () -> Unit,
    modifier: Modifier = Modifier,
) {
    val colors = AppTheme.colors
    val shape = RoundedCornerShape(28.dp)
    Box(
        modifier
            .background(colors.elevated, shape)
            .border(0.5.dp, colors.border, shape),
    ) {
        Column(Modifier.fillMaxSize().padding(Spacing.md)) {
            AnimatedContent(
                targetState = index,
                transitionSpec = {
                    val dir = if (forward) 1 else -1
                    (slideInHorizontally(tween(380)) { it * dir } + fadeIn(tween(380))) togetherWith
                        (slideOutHorizontally(tween(380)) { -it * dir } + fadeOut(tween(280)))
                },
                contentAlignment = Alignment.TopCenter,
                label = "walkthrough-text",
                modifier = Modifier.weight(1f).fillMaxWidth().padding(top = 96.dp),
            ) { page ->
                Column(
                    Modifier.fillMaxWidth(),
                    horizontalAlignment = Alignment.CenterHorizontally,
                    verticalArrangement = Arrangement.spacedBy(Spacing.sm),
                ) {
                    Text(
                        pages[page].title,
                        style = TextStyle(fontSize = 24.sp, fontWeight = FontWeight.Medium, lineHeight = 31.sp),
                        color = colors.foreground,
                        textAlign = TextAlign.Center,
                    )
                    Text(
                        pages[page].message,
                        style = TextStyle(fontSize = 13.sp, lineHeight = 19.sp),
                        color = colors.foreground(0.7f),
                        textAlign = TextAlign.Center,
                    )
                }
            }

            Column(horizontalAlignment = Alignment.CenterHorizontally, verticalArrangement = Arrangement.spacedBy(28.dp)) {
                PageIndicator(count = pages.size, index = index)
                Box(
                    Modifier
                        .fillMaxWidth()
                        .height(48.dp)
                        .pressable(onClick = onNext)
                        .background(colors.primary, CircleShape),
                    contentAlignment = Alignment.Center,
                ) {
                    Text(
                        if (isLast) "Get started" else "Next",
                        style = TextStyle(fontSize = 14.sp, fontWeight = FontWeight.Medium),
                        color = colors.primaryForeground,
                    )
                }
            }
        }

        AnimatedVisibility(
            visible = !isLast,
            enter = fadeIn(),
            exit = fadeOut(),
            modifier = Modifier.align(Alignment.TopEnd).padding(top = 8.dp, end = 7.dp),
        ) {
            Box(
                Modifier
                    .pressable(onClick = onSkip)
                    .padding(horizontal = 20.dp, vertical = 14.dp),
            ) {
                Text(
                    "Skip",
                    style = TextStyle(fontSize = 11.sp, fontWeight = FontWeight.Medium),
                    color = colors.foreground(0.4f),
                )
            }
        }
    }
}

/** Capsule dots; the active one stretches. */
@Composable
private fun PageIndicator(count: Int, index: Int) {
    Row(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
        repeat(count) { i ->
            val active = i == index
            val width by animateDpAsState(if (active) 36.dp else 12.dp, spring(0.78f, Spring.StiffnessLow), label = "dot")
            val alpha by animateFloatAsState(if (active) 0.8f else 0.3f, label = "dot-alpha")
            Box(
                Modifier
                    .width(width)
                    .size(width, 4.dp)
                    .background(AppTheme.colors.foreground(alpha), CircleShape)
            )
        }
    }
}
