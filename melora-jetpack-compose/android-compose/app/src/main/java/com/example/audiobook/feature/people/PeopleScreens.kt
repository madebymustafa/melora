package com.example.audiobook.feature.people

import androidx.compose.runtime.Composable
import com.example.audiobook.app.AskAuthorRoute
import com.example.audiobook.app.LocalNavigator
import com.example.audiobook.core.AppServices

/** Profile of an author: bio, follower stats, "Ask the Author" and all of their titles. */
@Composable
fun AuthorProfileScreen(authorId: String) {
    val repo = AppServices.repository
    val author = repo.author(authorId) ?: return
    val nav = LocalNavigator.current
    val books = repo.booksByAuthor(author.id)
    PersonProfileScaffold(
        name = author.name,
        roleLabel = "Author",
        avatarSymbol = author.avatarSymbol,
        avatarImage = author.avatarImage,
        bio = author.bio,
        followers = author.followers,
        books = books,
        caption = { book -> "Narrated by: ${repo.narrator(book.narratorId)?.name.orEmpty()}" },
        onAskAI = books.firstOrNull()?.let { first -> { nav.push(AskAuthorRoute(first.id)) } },
        releaseNote = "New Release Coming: “Nexus”",
    )
}

/** Profile of a narrator: bio, follower stats and every title they have voiced. */
@Composable
fun NarratorProfileScreen(narratorId: String) {
    val repo = AppServices.repository
    val narrator = repo.narrator(narratorId) ?: return
    PersonProfileScaffold(
        name = narrator.name,
        roleLabel = "Narrator",
        avatarSymbol = narrator.avatarSymbol,
        avatarImage = narrator.avatarImage,
        bio = narrator.bio,
        followers = narrator.followers,
        books = repo.booksByNarrator(narrator.id),
        caption = { book -> "Written by: ${repo.author(book.authorId)?.name.orEmpty()}" },
    )
}
