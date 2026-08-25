package com.example.audiobook.feature.account

import androidx.compose.foundation.background
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.defaultMinSize
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.imePadding
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.text.BasicTextField
import androidx.compose.foundation.text.KeyboardActions
import androidx.compose.foundation.text.KeyboardOptions
import androidx.compose.foundation.verticalScroll
import androidx.compose.material3.AlertDialog
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.saveable.rememberSaveable
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.focus.FocusRequester
import androidx.compose.ui.focus.focusRequester
import androidx.compose.ui.graphics.SolidColor
import androidx.compose.ui.hapticfeedback.HapticFeedbackType
import androidx.compose.ui.platform.LocalFocusManager
import androidx.compose.ui.platform.LocalHapticFeedback
import androidx.compose.ui.text.input.ImeAction
import androidx.compose.ui.text.input.KeyboardCapitalization
import androidx.compose.ui.text.input.KeyboardType
import androidx.compose.ui.text.input.PasswordVisualTransformation
import androidx.compose.ui.text.input.VisualTransformation
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.unit.dp
import com.example.audiobook.app.LocalNavigator
import com.example.audiobook.app.Screen
import com.example.audiobook.core.AppServices
import com.example.audiobook.designsystem.AppTheme
import com.example.audiobook.designsystem.KitIcon
import com.example.audiobook.designsystem.Motion
import com.example.audiobook.designsystem.Spacing
import com.example.audiobook.designsystem.appear
import com.example.audiobook.designsystem.components.AppScreen
import com.example.audiobook.designsystem.components.PrimaryButton
import com.example.audiobook.designsystem.components.TitleStyle
import com.example.audiobook.designsystem.pressable

private data object ChangePasswordRoute : Screen {
    @Composable override fun Content() = ChangePasswordScreen()
}

/** Edit name and email, change password, delete account. */
@Composable
fun AccountDetailScreen() {
    val nav = LocalNavigator.current
    val haptics = LocalHapticFeedback.current
    var name by rememberSaveable { mutableStateOf(AppServices.repository.user.name) }
    var email by rememberSaveable { mutableStateOf("hello@example.com") }
    var confirmDelete by remember { mutableStateOf(false) }

    AppScreen(title = "Account", titleStyle = TitleStyle.Inline) { padding ->
        Column(
            Modifier
                .fillMaxSize()
                .verticalScroll(rememberScrollState())
                .padding(padding)
                .imePadding()
                .padding(horizontal = Spacing.md, vertical = Spacing.sm),
            verticalArrangement = Arrangement.spacedBy(48.dp),
        ) {
            AccountCard(Modifier.appear()) {
                Column(Modifier.padding(horizontal = Spacing.md)) {
                    DetailField("Name", name, { name = it }, KeyboardType.Text, KeyboardCapitalization.Words)
                    AccountDivider(inset = false)
                    DetailField("Email", email, { email = it }, KeyboardType.Email, KeyboardCapitalization.None)
                    AccountDivider(inset = false)
                    Row(
                        Modifier
                            .fillMaxWidth()
                            .defaultMinSize(minHeight = 48.dp)
                            .pressable { nav.push(ChangePasswordRoute) },
                        verticalAlignment = Alignment.CenterVertically,
                    ) {
                        Text("Change Password", style = AppTheme.type.base, color = AppTheme.colors.foreground(0.7f), modifier = Modifier.weight(1f))
                        KitIcon("lucide-chevron-right", size = 20.dp, tint = AppTheme.colors.foreground(0.7f))
                    }
                }
            }

            AccountCard(Modifier.appear(Motion.STAGGER)) {
                Column(Modifier.padding(Spacing.md), verticalArrangement = Arrangement.spacedBy(Spacing.sm)) {
                    Text(
                        "Permanently remove your account and all data. This action cannot be undone.",
                        style = AppTheme.type.xs,
                        color = AppTheme.colors.foregroundMuted,
                    )
                    Box(
                        Modifier
                            .height(36.dp)
                            .pressable {
                                haptics.performHapticFeedback(HapticFeedbackType.Reject)
                                confirmDelete = true
                            }
                            .background(AppTheme.colors.destructive.copy(alpha = 0.14f), CircleShape)
                            .padding(horizontal = Spacing.md),
                        contentAlignment = Alignment.Center,
                    ) {
                        Text("Delete Account", style = AppTheme.type.smMedium, color = AppTheme.colors.destructive)
                    }
                }
            }
        }
    }

    if (confirmDelete) {
        AlertDialog(
            onDismissRequest = { confirmDelete = false },
            containerColor = AppTheme.colors.elevated,
            title = { Text("Delete your account?", style = AppTheme.type.xlSemibold) },
            text = {
                Text(
                    "All your data will be permanently removed. You’ll start from the welcome screens the next time you open the app.",
                    style = AppTheme.type.base,
                    color = AppTheme.colors.foregroundMuted,
                )
            },
            confirmButton = {
                TextButton(onClick = {
                    confirmDelete = false
                    AppServices.settings.apply {
                        isSignedIn = false
                        hasPersonalized = false
                        hasSeenWalkthrough = false
                        isPremium = false
                    }
                    nav.pop()
                }) { Text("Delete Account", style = AppTheme.type.baseMedium, color = AppTheme.colors.destructive) }
            },
            dismissButton = {
                TextButton(onClick = { confirmDelete = false }) {
                    Text("Cancel", style = AppTheme.type.baseMedium, color = AppTheme.colors.foreground)
                }
            },
        )
    }
}

@Composable
private fun DetailField(
    title: String,
    value: String,
    onValue: (String) -> Unit,
    keyboard: KeyboardType,
    capitalization: KeyboardCapitalization,
) {
    val focus = remember { FocusRequester() }
    val focusManager = LocalFocusManager.current
    Row(
        Modifier
            .fillMaxWidth()
            .defaultMinSize(minHeight = 48.dp)
            .pressable(role = null) { focus.requestFocus() },
        verticalAlignment = Alignment.CenterVertically,
        horizontalArrangement = Arrangement.spacedBy(Spacing.sm),
    ) {
        Text(title, style = AppTheme.type.base, color = AppTheme.colors.foreground(0.7f))
        BasicTextField(
            value = value,
            onValueChange = onValue,
            singleLine = true,
            textStyle = AppTheme.type.base.copy(color = AppTheme.colors.foregroundMuted, textAlign = TextAlign.End),
            cursorBrush = SolidColor(AppTheme.colors.foreground),
            keyboardOptions = KeyboardOptions(
                capitalization = capitalization,
                autoCorrectEnabled = keyboard != KeyboardType.Email,
                keyboardType = keyboard,
                imeAction = ImeAction.Done,
            ),
            keyboardActions = KeyboardActions(onDone = { focusManager.clearFocus() }),
            modifier = Modifier
                .weight(1f)
                .focusRequester(focus),
        )
    }
}

/** Mock change-password form. */
@Composable
private fun ChangePasswordScreen() {
    val nav = LocalNavigator.current
    val haptics = LocalHapticFeedback.current
    var current by remember { mutableStateOf("") }
    var new by remember { mutableStateOf("") }
    var confirm by remember { mutableStateOf("") }
    val isValid = current.isNotEmpty() && new.length >= 8 && new == confirm

    AppScreen(title = "Change Password", titleStyle = TitleStyle.Inline) { padding ->
        Column(
            Modifier
                .fillMaxSize()
                .verticalScroll(rememberScrollState())
                .padding(padding)
                .imePadding()
                .padding(Spacing.md),
            verticalArrangement = Arrangement.spacedBy(Spacing.md),
        ) {
            AccountCard {
                SecureRow("Current", current) { current = it }
                AccountDivider()
                SecureRow("New", new) { new = it }
                AccountDivider()
                SecureRow("Confirm", confirm) { confirm = it }
            }
            AccountFootnote("Use at least 8 characters.", Modifier.fillMaxWidth())
            PrimaryButton("Update Password", enabled = isValid) {
                haptics.performHapticFeedback(HapticFeedbackType.Confirm)
                nav.pop()
            }
        }
    }
}

@Composable
private fun SecureRow(title: String, value: String, onValue: (String) -> Unit) {
    Row(
        Modifier
            .fillMaxWidth()
            .defaultMinSize(minHeight = 52.dp)
            .padding(horizontal = Spacing.md),
        verticalAlignment = Alignment.CenterVertically,
        horizontalArrangement = Arrangement.spacedBy(Spacing.sm),
    ) {
        Text(title, style = AppTheme.type.base, color = AppTheme.colors.foreground)
        BasicTextField(
            value = value,
            onValueChange = onValue,
            singleLine = true,
            textStyle = AppTheme.type.base.copy(color = AppTheme.colors.foreground, textAlign = TextAlign.End),
            cursorBrush = SolidColor(AppTheme.colors.foreground),
            visualTransformation = if (value.isEmpty()) VisualTransformation.None else PasswordVisualTransformation(),
            keyboardOptions = KeyboardOptions(keyboardType = KeyboardType.Password, imeAction = ImeAction.Next),
            modifier = Modifier.weight(1f),
        )
    }
}
