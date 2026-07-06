package com.example.audiobook.feature.aichat

import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.PaddingValues
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.WindowInsets
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.ime
import androidx.compose.foundation.layout.navigationBars
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.grid.GridCells
import androidx.compose.foundation.lazy.grid.LazyVerticalGrid
import androidx.compose.foundation.lazy.grid.itemsIndexed
import androidx.compose.foundation.lazy.itemsIndexed
import androidx.compose.foundation.lazy.rememberLazyListState
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.DisposableEffect
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.remember
import androidx.compose.runtime.saveable.rememberSaveable
import androidx.compose.runtime.setValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.platform.LocalDensity
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.unit.Dp
import androidx.compose.ui.unit.dp
import com.example.audiobook.app.AskAuthorRoute
import com.example.audiobook.app.CharacterChatRoute
import com.example.audiobook.app.LocalNavigator
import com.example.audiobook.app.Screen
import com.example.audiobook.core.AppServices
import com.example.audiobook.designsystem.AppTheme
import com.example.audiobook.designsystem.Motion
import com.example.audiobook.designsystem.Spacing
import com.example.audiobook.designsystem.appear
import com.example.audiobook.designsystem.components.AppScreen
import com.example.audiobook.designsystem.components.LocalBottomInset
import com.example.audiobook.designsystem.components.TitleStyle
import com.example.audiobook.designsystem.pressable
import kotlin.math.max
import kotlin.math.min

// region Public screens

/** "Meet the Characters": a two-column directory of the book's characters with a message composer. */
@Composable
fun MeetCharactersScreen(bookId: String) {
    val book = AppServices.repository.book(bookId) ?: return
    val navigator = LocalNavigator.current
    val characters = remember(book.id) { AIPersonaCatalog.characters(book) }
    var draft by rememberSaveable { mutableStateOf("") }
    HidesMiniPlayer()

    fun submit() {
        val text = draft.trim()
        val first = characters.firstOrNull() ?: return
        if (text.isEmpty()) return
        AIChatSessions.session(first).send(text)
        draft = ""
        navigator.push(CharacterChatRoute(book.id, first.id))
    }

    AppScreen(title = "Meet the Characters", titleStyle = TitleStyle.Inline) { padding ->
        Column(Modifier.fillMaxSize().padding(top = padding.calculateTopPadding())) {
            LazyVerticalGrid(
                columns = GridCells.Fixed(2),
                modifier = Modifier.weight(1f),
                contentPadding = PaddingValues(start = Spacing.md, end = Spacing.md, top = Spacing.xs, bottom = Spacing.md),
                horizontalArrangement = Arrangement.spacedBy(Spacing.md),
                verticalArrangement = Arrangement.spacedBy(Spacing.sm),
            ) {
                itemsIndexed(characters, key = { _, c -> c.id }) { index, character ->
                    CharacterCard(
                        character,
                        Modifier.appear(min(index, 5) * Motion.STAGGER),
                    ) { navigator.push(CharacterChatRoute(book.id, character.id)) }
                }
            }
            AIComposer(
                text = draft,
                onTextChange = { draft = it },
                onSubmit = ::submit,
                onVoice = { characters.firstOrNull()?.let { navigator.push(AITalkRoute(book.id, it.id)) } },
                modifier = Modifier.padding(top = Spacing.xs, bottom = Spacing.xs + composerBottomInset()),
                onPhoto = { image ->
                    characters.firstOrNull()?.let {
                        AIChatSessions.session(it).send(image)
                        navigator.push(CharacterChatRoute(book.id, it.id))
                    }
                },
            )
        }
    }
}

/** "Ask a Character": chat with one character from the book. */
@Composable
fun CharacterChatScreen(bookId: String, characterId: String) {
    val persona = remember(bookId, characterId) { AIPersonaCatalog.persona(bookId, characterId) } ?: return
    AIPersonaChat(bookId, persona)
}

/** "Ask the Author": Q&A with the author persona, with streamed answers. */
@Composable
fun AskAuthorScreen(bookId: String) {
    val book = AppServices.repository.book(bookId) ?: return
    val persona = remember(book.id) { AIPersonaCatalog.author(book) }
    AIPersonaChat(bookId, persona)
}

// endregion

// region Routes

/** Voice conversation with a character or the author. */
internal data class AITalkRoute(val bookId: String, val personaId: String) : Screen {
    @Composable
    override fun Content() {
        val persona = remember(bookId, personaId) { AIPersonaCatalog.persona(bookId, personaId) } ?: return
        AITalkScreen(bookId, AIChatSessions.session(persona))
    }
}

/** The chat route that shows [persona]'s conversation. */
internal fun chatRoute(bookId: String, persona: AIPersona): Screen =
    if (persona.kind == AIPersona.Kind.Author) AskAuthorRoute(bookId) else CharacterChatRoute(bookId, persona.id)

// endregion

// region Shared chat

/** Shared chat screen used for characters and the author persona. */
@Composable
private fun AIPersonaChat(bookId: String, persona: AIPersona) {
    val navigator = LocalNavigator.current
    val session = remember(persona.id) { AIChatSessions.session(persona) }
    val messages = session.messages
    var draft by rememberSaveable { mutableStateOf("") }
    HidesMiniPlayer()

    // Item 0 is the header; the last message sits at index `messages.size`.
    val listState = rememberLazyListState(initialFirstVisibleItemIndex = messages.size)
    val lastText = messages.lastOrNull()?.text
    LaunchedEffect(messages.size) { listState.animateScrollToItem(messages.size) }
    LaunchedEffect(lastText) { listState.scrollToItem(messages.size) }
    val imeVisible = WindowInsets.ime.getBottom(LocalDensity.current) > 0
    LaunchedEffect(imeVisible) { if (imeVisible) listState.animateScrollToItem(messages.size) }

    fun send() {
        if (session.isReplying || draft.isBlank()) return
        session.send(draft)
        draft = ""
    }

    AppScreen(title = "", titleStyle = TitleStyle.None) { padding ->
        Column(Modifier.fillMaxSize().padding(top = padding.calculateTopPadding())) {
            LazyColumn(
                state = listState,
                modifier = Modifier.weight(1f),
                contentPadding = PaddingValues(horizontal = Spacing.md),
                verticalArrangement = Arrangement.spacedBy(Spacing.xs),
            ) {
                item(key = "header") { ChatHeader(persona) }
                itemsIndexed(messages, key = { _, m -> m.id }) { index, message ->
                    Column(
                        Modifier.fillMaxWidth().animateItem(),
                        horizontalAlignment = Alignment.CenterHorizontally,
                    ) {
                        message.dayLabel?.let {
                            AIDaySeparator(it, Modifier.padding(top = Spacing.xs, bottom = Spacing.xs + Spacing.xs))
                        }
                        AIChatBubble(message, persona, showsAvatar = endsGroup(messages, index))
                    }
                }
            }
            AIComposer(
                text = draft,
                onTextChange = { draft = it },
                onSubmit = ::send,
                onVoice = { navigator.push(AITalkRoute(bookId, persona.id)) },
                modifier = Modifier.padding(top = Spacing.xs, bottom = Spacing.xs + composerBottomInset()),
                onPhoto = { session.send(it) },
            )
        }
    }
}

/** An assistant bubble carries the portrait when it is the last of a run of assistant replies. */
private fun endsGroup(messages: List<AIChatMessage>, index: Int): Boolean {
    val message = messages[index]
    if (message.role != AIChatRole.Assistant) return false
    if (message.text.startsWith("Hey ") && message.text.length < 20) return false
    return index + 1 >= messages.size || messages[index + 1].role != AIChatRole.Assistant
}

@Composable
private fun ChatHeader(persona: AIPersona) {
    val colors = AppTheme.colors
    Column(
        Modifier.fillMaxWidth().padding(top = Spacing.xs, bottom = Spacing.sm).appear(),
        horizontalAlignment = Alignment.CenterHorizontally,
        verticalArrangement = Arrangement.spacedBy(Spacing.xs),
    ) {
        AIPortrait(persona, size = 64.dp)
        Column(horizontalAlignment = Alignment.CenterHorizontally, verticalArrangement = Arrangement.spacedBy(Spacing.xxs)) {
            AIPersonaName(persona.name)
            Text(persona.tagline, style = AppTheme.type.sm, color = colors.foreground(0.8f), textAlign = TextAlign.Center)
            Row(horizontalArrangement = Arrangement.spacedBy(Spacing.sm)) {
                AIDetailItem("icon-map-pin", persona.location)
                AIDetailItem("icon-book-open", persona.booksLabel)
            }
        }
        Row(Modifier.padding(top = Spacing.xxs), horizontalArrangement = Arrangement.spacedBy(Spacing.xs)) {
            AIStatTag(persona.headerFans ?: persona.fans, if (persona.kind == AIPersona.Kind.Author) "Followers" else "Fans")
            AIStatTag(persona.questions, "Questions")
        }
    }
}

@Composable
private fun CharacterCard(character: AIPersona, modifier: Modifier = Modifier, onClick: () -> Unit) {
    Column(
        modifier
            .fillMaxWidth()
            .pressable(onClick = onClick)
            .padding(start = Spacing.xs, end = Spacing.xs, bottom = Spacing.lg),
        horizontalAlignment = Alignment.CenterHorizontally,
        verticalArrangement = Arrangement.spacedBy(Spacing.xs),
    ) {
        AIPortrait(character, size = 64.dp)
        Column(horizontalAlignment = Alignment.CenterHorizontally, verticalArrangement = Arrangement.spacedBy(Spacing.xxs)) {
            AIPersonaName(character.name)
            Column(horizontalAlignment = Alignment.CenterHorizontally, verticalArrangement = Arrangement.spacedBy(Spacing.xs)) {
                AIDetailItem("icon-map-pin", character.location)
                AIDetailItem("icon-book-open", character.booksLabel)
            }
            AIStatTag(character.fans, "Fans", Modifier.padding(top = Spacing.xs))
        }
    }
}

// endregion

// region Helpers

/** Hides the mini player while this screen is shown. */
@Composable
internal fun HidesMiniPlayer() {
    val player = AppServices.player
    DisposableEffect(Unit) {
        player.miniPlayerSuppressionCount++
        onDispose { player.miniPlayerSuppressionCount-- }
    }
}

/**
 * Space below a bottom-pinned control: clears the tab bar and the navigation
 * bar, or the keyboard when it is taller.
 */
@Composable
internal fun composerBottomInset(): Dp {
    val density = LocalDensity.current
    val ime = with(density) { WindowInsets.ime.getBottom(this).toDp() }
    val nav = with(density) { WindowInsets.navigationBars.getBottom(this).toDp() }
    val chrome = nav + max(LocalBottomInset.current.value - Spacing.md.value, 0f).dp
    return if (ime > chrome) ime else chrome
}

// endregion
