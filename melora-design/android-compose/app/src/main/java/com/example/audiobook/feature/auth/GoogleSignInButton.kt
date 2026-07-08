package com.example.audiobook.feature.auth

import androidx.compose.foundation.Image
import androidx.compose.foundation.background
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.res.painterResource
import androidx.compose.ui.semantics.contentDescription
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.unit.dp
import com.example.audiobook.R
import com.example.audiobook.designsystem.AppTheme
import com.example.audiobook.designsystem.Spacing
import com.example.audiobook.designsystem.pressable

/**
 * "Continue with Google", styled like the kit's social sign-in button
 * (primary capsule, 48 dp high, logo before the label).
 *
 * The kit signs in with mock data. To add real Google sign-in, call
 * Credential Manager (`androidx.credentials` + Sign in with Google) here and
 * invoke [onSuccess] with the result.
 */
@Composable
fun GoogleSignInButton(onSuccess: () -> Unit, modifier: Modifier = Modifier) {
    val colors = AppTheme.colors
    Row(
        modifier
            .height(48.dp)
            .pressable(onClick = onSuccess)
            .background(colors.primary, CircleShape)
            .padding(horizontal = 28.dp)
            .semantics { contentDescription = "Continue with Google" },
        horizontalArrangement = Arrangement.spacedBy(Spacing.xs),
        verticalAlignment = Alignment.CenterVertically,
    ) {
        Image(painterResource(R.drawable.ic_google_g), contentDescription = null, modifier = Modifier.size(16.dp))
        Text("Continue with Google", style = AppTheme.type.baseMedium, color = colors.primaryForeground)
    }
}
