package com.example.audiobook.feature.bookdetail

import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.padding
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import com.example.audiobook.core.AppServices
import com.example.audiobook.designsystem.Spacing
import com.example.audiobook.designsystem.components.AppScreen
import com.example.audiobook.designsystem.components.PrimaryButton
import com.example.audiobook.designsystem.components.TitleStyle
import com.example.audiobook.feature.share.ShareBookSheet

/** Standalone page that opens the book detail menu sheet right away (and again from a button). */
@Composable
fun BookDetailMenuDemo(bookId: String) {
    val book = AppServices.repository.book(bookId) ?: return
    var open by remember { mutableStateOf(true) }
    SheetDemoPage(title = "Book Menu", button = "Open Menu") { open = true }
    if (open) BookDetailMenuSheet(book, onDismiss = { open = false })
}

/** Standalone page that opens the share sheet right away (and again from a button). */
@Composable
fun ShareBookDemo(bookId: String) {
    var open by remember { mutableStateOf(true) }
    SheetDemoPage(title = "Share", button = "Open Share Sheet") { open = true }
    if (open) ShareBookSheet(bookId, onDismiss = { open = false })
}

@Composable
private fun SheetDemoPage(title: String, button: String, onOpen: () -> Unit) {
    AppScreen(title = title, titleStyle = TitleStyle.Inline) { padding ->
        Box(
            Modifier
                .fillMaxSize()
                .padding(padding)
                .padding(Spacing.md),
            contentAlignment = Alignment.Center,
        ) {
            PrimaryButton(button, onClick = onOpen)
        }
    }
}
