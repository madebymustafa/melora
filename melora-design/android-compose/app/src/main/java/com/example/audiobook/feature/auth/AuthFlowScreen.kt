package com.example.audiobook.feature.auth

import androidx.activity.compose.BackHandler
import androidx.compose.animation.AnimatedContent
import androidx.compose.animation.core.spring
import androidx.compose.animation.core.tween
import androidx.compose.animation.fadeIn
import androidx.compose.animation.fadeOut
import androidx.compose.animation.scaleIn
import androidx.compose.animation.togetherWith
import androidx.compose.foundation.background
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.WindowInsets
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.ime
import androidx.compose.foundation.layout.navigationBars
import androidx.compose.foundation.layout.offset
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.union
import androidx.compose.foundation.layout.windowInsetsPadding
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.saveable.rememberSaveable
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.focus.FocusRequester
import androidx.compose.ui.hapticfeedback.HapticFeedbackType
import androidx.compose.ui.platform.LocalFocusManager
import androidx.compose.ui.platform.LocalHapticFeedback
import androidx.compose.ui.text.TextStyle
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.input.ImeAction
import androidx.compose.ui.text.input.KeyboardType
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import com.example.audiobook.designsystem.AppTheme
import com.example.audiobook.designsystem.KitIcon
import com.example.audiobook.designsystem.Spacing
import com.example.audiobook.designsystem.appear
import com.example.audiobook.designsystem.p3
import com.example.audiobook.designsystem.pressable
import com.example.audiobook.feature.onboarding.SplashArtwork

/** Steps of the sign-in flow, in navigation order. */
private enum class AuthStep { Welcome, SignIn, ForgotPassword, EnterCode, NewPassword }

/**
 * Entry point of the authentication flow.
 *
 * The splash artwork sits dimmed behind a card whose content morphs between
 * steps: welcome, email sign-in, forgot password, code verification and new
 * password. All validation is local; [onFinish] is called after a successful
 * sign-in. The social button completes sign-in with mock data.
 */
@Composable
fun AuthFlowScreen(onFinish: () -> Unit) {
    val colors = AppTheme.colors
    val haptics = LocalHapticFeedback.current
    var step by rememberSaveable { mutableStateOf(AuthStep.Welcome) }
    var email by rememberSaveable { mutableStateOf("") }
    var notice by rememberSaveable { mutableStateOf<String?>(null) }
    var showTerms by remember { mutableStateOf(false) }

    fun go(next: AuthStep) {
        step = next
        haptics.performHapticFeedback(HapticFeedbackType.SegmentTick)
    }

    BackHandler(enabled = step != AuthStep.Welcome) {
        go(
            when (step) {
                AuthStep.SignIn -> AuthStep.Welcome
                AuthStep.NewPassword -> AuthStep.EnterCode
                else -> AuthStep.SignIn
            }
        )
    }

    Box(Modifier.fillMaxSize().background(colors.background)) {
        // The splash artwork, dimmed behind the card as in the design.
        SplashArtwork(Modifier.fillMaxSize().offset(y = (-20).dp))
        Box(
            Modifier
                .fillMaxSize()
                .background(p3(0.04f, 0.04f, 0.04f, if (colors.isDark) 0.8f else 0.5f))
        )

        AuthCard(
            Modifier
                .align(Alignment.BottomCenter)
                .windowInsetsPadding(WindowInsets.navigationBars.union(WindowInsets.ime))
                .padding(horizontal = Spacing.md)
                .padding(bottom = Spacing.md)
                .appear(100, offset = 40.dp),
        ) {
            AnimatedContent(
                targetState = step,
                transitionSpec = {
                    (fadeIn(tween(320)) + scaleIn(spring(0.78f, 130f), initialScale = 0.96f)) togetherWith
                        fadeOut(tween(180))
                },
                contentAlignment = Alignment.BottomCenter,
                label = "auth-step",
            ) { current ->
                when (current) {
                    AuthStep.Welcome -> WelcomeStep(
                        onEmail = { go(AuthStep.SignIn) },
                        onSocial = onFinish,
                        onTerms = { showTerms = true },
                    )
                    AuthStep.SignIn -> SignInStep(
                        email = email,
                        onEmailChange = { email = it },
                        notice = notice,
                        onForgot = { go(AuthStep.ForgotPassword) },
                        onBack = { go(AuthStep.Welcome) },
                        onFinish = onFinish,
                        onTerms = { showTerms = true },
                    )
                    AuthStep.ForgotPassword -> ForgotPasswordStep(
                        email = email,
                        onEmailChange = { email = it },
                        onSend = { go(AuthStep.EnterCode) },
                        onCancel = { go(AuthStep.SignIn) },
                    )
                    AuthStep.EnterCode -> EnterCodeStep(
                        onVerify = { go(AuthStep.NewPassword) },
                        onCancel = { go(AuthStep.SignIn) },
                    )
                    AuthStep.NewPassword -> NewPasswordStep(
                        onDone = {
                            notice = "Password updated. Sign in with your new password."
                            go(AuthStep.SignIn)
                        },
                        onBack = { go(AuthStep.EnterCode) },
                    )
                }
            }
        }
    }

    if (showTerms) TermsSheet(onDismiss = { showTerms = false })
}

private const val SIGN_IN_MESSAGE = "Listen, read, and share, all in one place, with your books, badges, and friends."

// region Welcome

@Composable
private fun WelcomeStep(onEmail: () -> Unit, onSocial: () -> Unit, onTerms: () -> Unit) {
    Column(
        Modifier.fillMaxWidth(),
        horizontalAlignment = Alignment.CenterHorizontally,
        verticalArrangement = Arrangement.spacedBy(36.dp),
    ) {
        AuthHeader("Sign in", SIGN_IN_MESSAGE, Modifier.appear(50))

        Column(
            Modifier.appear(130),
            horizontalAlignment = Alignment.CenterHorizontally,
            verticalArrangement = Arrangement.spacedBy(Spacing.lg),
        ) {
            GoogleSignInButton(onSuccess = onSocial)
            TermsNotice(onOpen = onTerms)
        }

        Column(
            Modifier.appear(210),
            horizontalAlignment = Alignment.CenterHorizontally,
            verticalArrangement = Arrangement.spacedBy(20.dp),
        ) {
            OrDivider()
            Box(Modifier.fillMaxWidth().pressable(onClick = onEmail), contentAlignment = Alignment.Center) {
                Text(
                    "SIGN IN WITH EMAIL",
                    style = TextStyle(fontSize = 11.sp, fontWeight = FontWeight.Medium),
                    color = AppTheme.colors.foreground(0.7f),
                )
            }
        }
    }
}

// endregion

// region Sign in with email

@Composable
private fun SignInStep(
    email: String,
    onEmailChange: (String) -> Unit,
    notice: String?,
    onForgot: () -> Unit,
    onBack: () -> Unit,
    onFinish: () -> Unit,
    onTerms: () -> Unit,
) {
    val colors = AppTheme.colors
    val haptics = LocalHapticFeedback.current
    val focusManager = LocalFocusManager.current
    var password by rememberSaveable { mutableStateOf("") }
    var emailError by remember { mutableStateOf<String?>(null) }
    var passwordError by remember { mutableStateOf<String?>(null) }
    val passwordFocus = remember { FocusRequester() }

    fun submit() {
        emailError = if (AuthValidation.isValidEmail(email)) null else "Enter a valid email address."
        passwordError = if (password.isEmpty()) "Enter your password." else null
        if (emailError == null && passwordError == null) {
            focusManager.clearFocus()
            onFinish()
        } else {
            haptics.performHapticFeedback(HapticFeedbackType.Reject)
        }
    }

    Column(Modifier.fillMaxWidth(), verticalArrangement = Arrangement.spacedBy(36.dp)) {
        AuthHeader("Sign in", SIGN_IN_MESSAGE, Modifier.appear(50))

        if (notice != null) {
            Row(
                Modifier.fillMaxWidth().appear(80),
                horizontalArrangement = Arrangement.spacedBy(6.dp, Alignment.CenterHorizontally),
                verticalAlignment = Alignment.CenterVertically,
            ) {
                KitIcon("checkmark.circle.fill", size = 16.dp, tint = colors.successBright)
                Text(notice, style = TextStyle(fontSize = 13.sp, textAlign = TextAlign.Center), color = colors.successBright)
            }
        }

        Column(Modifier.appear(130), verticalArrangement = Arrangement.spacedBy(Spacing.lg)) {
            AuthField(
                placeholder = "Email",
                value = email,
                onValueChange = onEmailChange,
                keyboardType = KeyboardType.Email,
                error = emailError,
                onSubmit = { passwordFocus.requestFocus() },
            )
            Column(verticalArrangement = Arrangement.spacedBy(Spacing.sm)) {
                AuthField(
                    placeholder = "Password",
                    value = password,
                    onValueChange = { password = it },
                    isSecure = true,
                    imeAction = ImeAction.Go,
                    error = passwordError,
                    focusRequester = passwordFocus,
                    onSubmit = ::submit,
                )
                Box(Modifier.fillMaxWidth(), contentAlignment = Alignment.CenterEnd) {
                    Text(
                        "Forgot password?",
                        style = TextStyle(fontSize = 12.sp),
                        color = colors.foreground(0.8f),
                        modifier = Modifier.pressable(onClick = onForgot),
                    )
                }
            }
        }

        Column(Modifier.appear(210), verticalArrangement = Arrangement.spacedBy(Spacing.lg)) {
            AuthPrimaryButton("Sign in", onClick = ::submit)
            TermsNotice(onOpen = onTerms)
        }

        AuthTextButton("Back", Modifier.appear(290), onClick = onBack)
    }
}

// endregion

// region Forgot password

@Composable
private fun ForgotPasswordStep(
    email: String,
    onEmailChange: (String) -> Unit,
    onSend: () -> Unit,
    onCancel: () -> Unit,
) {
    val haptics = LocalHapticFeedback.current
    val focusManager = LocalFocusManager.current
    var emailError by remember { mutableStateOf<String?>(null) }

    fun submit() {
        if (!AuthValidation.isValidEmail(email)) {
            emailError = "Enter a valid email address."
            haptics.performHapticFeedback(HapticFeedbackType.Reject)
            return
        }
        emailError = null
        focusManager.clearFocus()
        onSend()
    }

    Column(Modifier.fillMaxWidth(), verticalArrangement = Arrangement.spacedBy(36.dp)) {
        AuthHeader("Forgot password", "Please enter your email and we'll send you a 4-digit code.", Modifier.appear(50))
        AuthField(
            placeholder = "Email",
            value = email,
            onValueChange = onEmailChange,
            modifier = Modifier.appear(130),
            keyboardType = KeyboardType.Email,
            imeAction = ImeAction.Send,
            error = emailError,
            onSubmit = ::submit,
        )
        Column(Modifier.appear(210), verticalArrangement = Arrangement.spacedBy(Spacing.lg)) {
            AuthPrimaryButton("Get 4-digit code", onClick = ::submit)
            AuthTextButton("Cancel", onClick = onCancel)
        }
    }
}

// endregion

// region Enter code

@Composable
private fun EnterCodeStep(onVerify: () -> Unit, onCancel: () -> Unit) {
    val haptics = LocalHapticFeedback.current
    // Any complete code is accepted in this mock flow.
    var code by rememberSaveable { mutableStateOf("") }
    var hasError by remember { mutableStateOf(false) }

    fun verify() {
        if (code.length == AuthValidation.CODE_LENGTH) {
            onVerify()
        } else {
            hasError = true
            haptics.performHapticFeedback(HapticFeedbackType.Reject)
        }
    }

    Column(
        Modifier.fillMaxWidth(),
        horizontalAlignment = Alignment.CenterHorizontally,
        verticalArrangement = Arrangement.spacedBy(36.dp),
    ) {
        AuthHeader("Enter code", "Check your email for the 4-digit code.", Modifier.appear(50))
        CodeInput(
            code = code,
            onCodeChange = {
                code = it
                hasError = false
            },
            hasError = hasError,
            modifier = Modifier.appear(130),
        )
        Column(Modifier.appear(210), verticalArrangement = Arrangement.spacedBy(Spacing.lg)) {
            AuthPrimaryButton("Verify", onClick = ::verify)
            AuthTextButton("Cancel", onClick = onCancel)
        }
    }
}

// endregion

// region New password

@Composable
private fun NewPasswordStep(onDone: () -> Unit, onBack: () -> Unit) {
    val haptics = LocalHapticFeedback.current
    val focusManager = LocalFocusManager.current
    var password by rememberSaveable { mutableStateOf("") }
    var confirmation by rememberSaveable { mutableStateOf("") }
    var passwordError by remember { mutableStateOf<String?>(null) }
    var confirmError by remember { mutableStateOf<String?>(null) }
    val confirmFocus = remember { FocusRequester() }

    fun submit() {
        passwordError = AuthValidation.passwordIssue(password)
        confirmError = if (confirmation == password) null else "Passwords don't match."
        if (passwordError == null && confirmError == null) {
            focusManager.clearFocus()
            onDone()
        } else {
            haptics.performHapticFeedback(HapticFeedbackType.Reject)
        }
    }

    Column(Modifier.fillMaxWidth(), verticalArrangement = Arrangement.spacedBy(36.dp)) {
        AuthHeader("Create password", "Enter and confirm your new password.", Modifier.appear(50))
        Column(verticalArrangement = Arrangement.spacedBy(Spacing.lg)) {
            AuthField(
                placeholder = "New password",
                value = password,
                onValueChange = { password = it },
                modifier = Modifier.appear(130),
                isSecure = true,
                error = passwordError,
                onSubmit = { confirmFocus.requestFocus() },
            )
            AuthField(
                placeholder = "Confirm new password",
                value = confirmation,
                onValueChange = { confirmation = it },
                modifier = Modifier.appear(210),
                isSecure = true,
                imeAction = ImeAction.Done,
                error = confirmError,
                focusRequester = confirmFocus,
                onSubmit = ::submit,
            )
        }
        Column(Modifier.appear(290), verticalArrangement = Arrangement.spacedBy(Spacing.lg)) {
            AuthPrimaryButton("Change Password", onClick = ::submit)
            AuthTextButton("Back", onClick = onBack)
        }
    }
}

// endregion
