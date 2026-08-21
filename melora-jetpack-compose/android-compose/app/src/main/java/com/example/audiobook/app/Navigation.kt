package com.example.audiobook.app

import androidx.activity.compose.BackHandler
import androidx.compose.animation.core.tween
import androidx.compose.animation.fadeIn
import androidx.compose.animation.fadeOut
import androidx.compose.animation.slideInHorizontally
import androidx.compose.animation.slideOutHorizontally
import androidx.compose.animation.togetherWith
import androidx.compose.runtime.Composable
import androidx.compose.runtime.CompositionLocalProvider
import androidx.compose.runtime.Stable
import androidx.compose.runtime.mutableStateListOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.snapshots.SnapshotStateList
import androidx.compose.runtime.staticCompositionLocalOf
import androidx.compose.ui.Modifier
import androidx.navigation3.runtime.NavEntry
import androidx.navigation3.ui.NavDisplay
import com.example.audiobook.designsystem.Motion

/**
 * A destination. Each screen route is a small data class that knows how to
 * draw itself, so features add destinations without touching a central file:
 *
 * ```kotlin
 * data class AuthorRoute(val authorId: String) : Screen {
 *     @Composable override fun Content() = AuthorProfileScreen(authorId)
 * }
 * navigator.push(AuthorRoute(author.id))
 * ```
 */
interface Screen {
    @Composable
    fun Content()
}

/**
 * Navigation for one stack (a tab, or a presented flow).
 *
 * - [push] / [pop] move within the stack (horizontal slide).
 * - [present] shows a full-screen modal above the tabs (player, paywall,
 *   Wrapped, write review), [dismiss] closes the top one.
 */
@Stable
class Navigator(
    root: Screen,
    private val presenter: Presenter?,
    private val onExit: (() -> Unit)? = null,
) {
    val backStack: SnapshotStateList<Screen> = mutableStateListOf(root)

    fun push(screen: Screen) {
        backStack.add(screen)
    }

    /** Pops the top screen; at the root, closes the enclosing presentation (if any). */
    fun pop() {
        if (backStack.size > 1) backStack.removeAt(backStack.lastIndex) else onExit?.invoke()
    }

    fun popToRoot() {
        while (backStack.size > 1) backStack.removeAt(backStack.lastIndex)
    }

    val canPop: Boolean get() = backStack.size > 1 || onExit != null

    /** True at the root of a stack that closes its presentation on back. */
    val exitsOnBack: Boolean get() = backStack.size == 1 && onExit != null

    fun present(screen: Screen) {
        presenter?.present(screen)
    }

    fun dismiss() {
        presenter?.dismiss()
    }
}

/** Full-screen modal presentations shown above the main tabs. */
@Stable
class Presenter {
    val stack: SnapshotStateList<Screen> = mutableStateListOf()
    fun present(screen: Screen) {
        stack.add(screen)
    }

    fun dismiss() {
        if (stack.isNotEmpty()) stack.removeAt(stack.lastIndex)
    }
}

val LocalNavigator = staticCompositionLocalOf<Navigator> { error("No Navigator provided") }
val LocalPresenter = staticCompositionLocalOf<Presenter?> { null }

/** A stack of screens with calm slide + fade transitions and system back support. */
@Composable
fun ScreenStack(
    navigator: Navigator,
    modifier: Modifier = Modifier,
) {
    CompositionLocalProvider(LocalNavigator provides navigator) {
        NavDisplay(
            backStack = navigator.backStack,
            modifier = modifier,
            onBack = { navigator.pop() },
            entryProvider = { screen -> NavEntry(screen) { screen.Content() } },
            transitionSpec = {
                (slideInHorizontally(tween(Motion.SMOOTH)) { it / 5 } + fadeIn(tween(Motion.SMOOTH))) togetherWith
                    (slideOutHorizontally(tween(Motion.SMOOTH)) { -it / 10 } + fadeOut(tween(Motion.SMOOTH / 2)))
            },
            popTransitionSpec = {
                (slideInHorizontally(tween(Motion.SMOOTH)) { -it / 10 } + fadeIn(tween(Motion.SMOOTH))) togetherWith
                    (slideOutHorizontally(tween(Motion.SMOOTH)) { it / 5 } + fadeOut(tween(Motion.SMOOTH / 2)))
            },
            predictivePopTransitionSpec = {
                (slideInHorizontally(tween(Motion.SMOOTH)) { -it / 10 } + fadeIn(tween(Motion.SMOOTH))) togetherWith
                    (slideOutHorizontally(tween(Motion.SMOOTH)) { it / 5 } + fadeOut(tween(Motion.SMOOTH / 2)))
            },
        )
        // Navigation 3 only handles back while there is a screen to pop; at the
        // root of a presented stack, back closes the presentation instead.
        BackHandler(enabled = navigator.exitsOnBack) { navigator.pop() }
    }
}

/** Remembers a [Navigator] for a stack rooted at [root]. */
@Composable
fun rememberNavigator(root: Screen, onExit: (() -> Unit)? = null): Navigator {
    val presenter = LocalPresenter.current
    return remember(root) { Navigator(root, presenter, onExit) }
}

/**
 * Hosts a screen that has its own internal navigation inside a presentation
 * (e.g. the write-review flow). Back at its root dismisses the presentation.
 */
@Composable
fun PresentedStack(root: Screen) {
    val presenter = LocalPresenter.current
    val navigator = rememberNavigator(root, onExit = { presenter?.dismiss() })
    ScreenStack(navigator)
}
