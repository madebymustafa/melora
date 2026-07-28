package com.example.audiobook.feature.playerextras

import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.ColumnScope
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.material3.ExperimentalMaterial3Api
import androidx.compose.material3.ModalBottomSheet
import androidx.compose.material3.Text
import androidx.compose.material3.rememberModalBottomSheetState
import androidx.compose.runtime.Composable
import androidx.compose.runtime.rememberCoroutineScope
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.unit.dp
import com.example.audiobook.designsystem.AppTheme
import com.example.audiobook.designsystem.Spacing
import com.example.audiobook.designsystem.components.GlassIconButton
import kotlinx.coroutines.launch

/**
 * Native bottom sheet shared by the player sheets: drag handle, an inline
 * title and a close button. [content] receives a `dismiss` callback that
 * animates the sheet away before calling [onDismiss].
 */
@OptIn(ExperimentalMaterial3Api::class)
@Composable
internal fun ExtrasSheet(
    title: String,
    onDismiss: () -> Unit,
    content: @Composable ColumnScope.(dismiss: () -> Unit) -> Unit,
) {
    val state = rememberModalBottomSheetState(skipPartiallyExpanded = true)
    val scope = rememberCoroutineScope()
    val dismiss: () -> Unit = {
        scope.launch { state.hide() }.invokeOnCompletion { onDismiss() }
    }
    ModalBottomSheet(
        onDismissRequest = onDismiss,
        sheetState = state,
        containerColor = AppTheme.colors.elevated,
        contentColor = AppTheme.colors.foreground,
    ) {
        ExtrasSheetHeader(title, onClose = dismiss)
        content(dismiss)
    }
}

/** Inline sheet title with a trailing close button. */
@Composable
internal fun ExtrasSheetHeader(title: String, onClose: () -> Unit) {
    Box(
        Modifier
            .fillMaxWidth()
            .height(44.dp)
            .padding(horizontal = Spacing.md),
    ) {
        if (title.isNotEmpty()) {
            Text(
                title,
                style = AppTheme.type.lg.copy(fontWeight = FontWeight.SemiBold),
                color = AppTheme.colors.foreground,
                maxLines = 1,
                overflow = TextOverflow.Ellipsis,
                modifier = Modifier.align(Alignment.Center).padding(horizontal = 48.dp),
            )
        }
        GlassIconButton(
            icon = "xmark",
            size = 36.dp,
            contentDescription = "Close",
            modifier = Modifier.align(Alignment.CenterEnd),
            onClick = onClose,
        )
    }
}
