package com.example.audiobook.app

import androidx.compose.animation.AnimatedContent
import androidx.compose.animation.core.tween
import androidx.compose.animation.fadeIn
import androidx.compose.animation.fadeOut
import androidx.compose.animation.togetherWith
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.saveable.rememberSaveable
import androidx.compose.runtime.setValue
import com.example.audiobook.core.AppServices
import com.example.audiobook.feature.auth.AuthFlowScreen
import com.example.audiobook.feature.onboarding.SplashScreen
import com.example.audiobook.feature.onboarding.WalkthroughScreen
import com.example.audiobook.feature.personalization.PersonalizationFlowScreen

/**
 * Top-level flow: splash → walkthrough → sign in → personalization → main tabs.
 *
 * Walkthrough, sign-in and personalization are shown until completed once
 * (stored in [com.example.audiobook.core.AppSettings]). Clear the app's
 * storage to see them again.
 */
@Composable
fun AppFlow() {
    val settings = AppServices.settings
    var stage by rememberSaveable { mutableStateOf(Stage.Splash) }

    fun next(after: Stage): Stage = Stage.entries.drop(after.ordinal + 1).first {
        when (it) {
            Stage.Walkthrough -> !settings.hasSeenWalkthrough
            Stage.Auth -> !settings.isSignedIn
            Stage.Personalization -> !settings.hasPersonalized
            Stage.Main -> true
            Stage.Splash -> false
        }
    }

    AnimatedContent(
        targetState = stage,
        transitionSpec = { fadeIn(tween(450)) togetherWith fadeOut(tween(300)) },
        label = "app-flow",
    ) { current ->
        when (current) {
            Stage.Splash -> SplashScreen(onFinish = { stage = next(Stage.Splash) })
            Stage.Walkthrough -> WalkthroughScreen(onFinish = {
                settings.hasSeenWalkthrough = true
                stage = next(Stage.Walkthrough)
            })
            Stage.Auth -> AuthFlowScreen(onFinish = {
                settings.isSignedIn = true
                stage = next(Stage.Auth)
            })
            Stage.Personalization -> PersonalizationFlowScreen(onFinish = {
                settings.hasPersonalized = true
                stage = Stage.Main
            })
            Stage.Main -> MainTabs()
        }
    }
}

private enum class Stage { Splash, Walkthrough, Auth, Personalization, Main }
