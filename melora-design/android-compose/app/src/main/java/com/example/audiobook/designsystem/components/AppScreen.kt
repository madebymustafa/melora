package com.example.audiobook.designsystem.components

import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.PaddingValues
import androidx.compose.foundation.layout.RowScope
import androidx.compose.foundation.layout.WindowInsets
import androidx.compose.foundation.layout.systemBars
import androidx.compose.foundation.layout.calculateEndPadding
import androidx.compose.foundation.layout.calculateStartPadding
import androidx.compose.foundation.layout.size
import androidx.compose.material3.ExperimentalMaterial3Api
import androidx.compose.material3.IconButton
import androidx.compose.material3.LargeTopAppBar
import androidx.compose.material3.Scaffold
import androidx.compose.material3.Text
import androidx.compose.material3.TopAppBar
import androidx.compose.material3.TopAppBarDefaults
import androidx.compose.runtime.Composable
import androidx.compose.runtime.compositionLocalOf
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.input.nestedscroll.nestedScroll
import androidx.compose.ui.platform.LocalLayoutDirection
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.unit.Dp
import androidx.compose.ui.unit.dp
import com.example.audiobook.app.LocalNavigator
import com.example.audiobook.designsystem.AppTheme
import com.example.audiobook.designsystem.KitIcon

/**
 * Extra bottom space every scrolling screen adds so its last item clears the
 * tab bar and the floating mini player. Provided by the main tabs.
 */
val LocalBottomInset = compositionLocalOf { 0.dp }

/** Top bar title styles. */
enum class TitleStyle {
    /** Collapsing large title (Material large top app bar), for top-level and list screens. */
    Large,

    /** Small centered-start title for detail screens and flows. */
    Inline,

    /** No title, only the navigation and action buttons. */
    None,
}

/**
 * Standard screen: a top app bar (back button, title, actions) over scrolling
 * content. The content lambda receives padding that already includes the top
 * bar, the system bars and [LocalBottomInset]; pass it to your `LazyColumn`
 * as `contentPadding` (or apply it to a `verticalScroll` column).
 *
 * Every screen that can be opened on its own uses this, so it always has its
 * own title, margins and scroll container.
 */
@OptIn(ExperimentalMaterial3Api::class)
@Composable
fun AppScreen(
    title: String,
    modifier: Modifier = Modifier,
    titleStyle: TitleStyle = TitleStyle.Large,
    showBack: Boolean = LocalNavigator.current.canPop,
    onBack: (() -> Unit)? = null,
    backIcon: String = "chevron.left",
    actions: @Composable RowScope.() -> Unit = {},
    background: Color = AppTheme.colors.background,
    bottomBar: @Composable () -> Unit = {},
    content: @Composable (PaddingValues) -> Unit,
) {
    val navigator = LocalNavigator.current
    val colors = AppTheme.colors
    val barColors = TopAppBarDefaults.topAppBarColors(
        containerColor = background,
        scrolledContainerColor = colors.elevated,
        titleContentColor = colors.foreground,
        navigationIconContentColor = colors.foreground,
        actionIconContentColor = colors.foreground,
    )
    val scroll = if (titleStyle == TitleStyle.Large) {
        TopAppBarDefaults.exitUntilCollapsedScrollBehavior()
    } else {
        TopAppBarDefaults.pinnedScrollBehavior()
    }
    val navIcon: @Composable () -> Unit = {
        if (showBack) {
            IconButton(onClick = { onBack?.invoke() ?: navigator.pop() }) {
                KitIcon(backIcon, size = 22.dp, tint = colors.foreground)
            }
        }
    }
    val bottomInset = LocalBottomInset.current
    Scaffold(
        modifier = modifier.nestedScroll(scroll.nestedScrollConnection),
        containerColor = background,
        contentColor = colors.foreground,
        topBar = {
            when (titleStyle) {
                TitleStyle.Large -> LargeTopAppBar(
                    title = {
                        Text(title, maxLines = 1, overflow = TextOverflow.Ellipsis)
                    },
                    navigationIcon = navIcon,
                    actions = actions,
                    colors = barColors,
                    scrollBehavior = scroll,
                )
                TitleStyle.Inline -> TopAppBar(
                    title = { Text(title, style = AppTheme.type.xlSemibold, maxLines = 1, overflow = TextOverflow.Ellipsis) },
                    navigationIcon = navIcon,
                    actions = actions,
                    colors = barColors,
                    scrollBehavior = scroll,
                )
                TitleStyle.None -> TopAppBar(
                    title = {},
                    navigationIcon = navIcon,
                    actions = actions,
                    colors = barColors.copy(scrolledContainerColor = background),
                )
            }
        },
        bottomBar = bottomBar,
        contentWindowInsets = WindowInsets.systemBars,
    ) { padding ->
        val dir = LocalLayoutDirection.current
        content(
            PaddingValues(
                start = padding.calculateStartPadding(dir),
                end = padding.calculateEndPadding(dir),
                top = padding.calculateTopPadding(),
                bottom = padding.calculateBottomPadding() + bottomInset,
            )
        )
    }
}

/** Toolbar icon button (kit icon, no background) for [AppScreen] actions. */
@Composable
fun ToolbarIcon(icon: String, contentDescription: String? = null, size: Dp = 22.dp, onClick: () -> Unit) {
    IconButton(onClick = onClick) {
        Box(Modifier.size(24.dp), contentAlignment = Alignment.Center) {
            KitIcon(icon, size = size, tint = AppTheme.colors.foreground)
        }
    }
}
