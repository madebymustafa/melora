package com.example.audiobook.core

import androidx.compose.runtime.Immutable
import kotlinx.serialization.Serializable

// Domain models decoded from the bundled mock JSON (`assets/mock-data`).
// Replace `MockRepository` with your own API client to connect a real
// backend; the screens only depend on these models.

@Immutable
@Serializable
data class Book(
    val id: String,
    val title: String,
    val subtitle: String? = null,
    val authorId: String,
    val narratorId: String,
    val seriesId: String? = null,
    val categoryIds: List<String>,
    val synopsis: String,
    val durationSeconds: Int,
    val releaseYear: Int,
    val language: String,
    val rating: Double,
    val ratingCount: Int,
    val tags: List<String>,
    /** Kit image name of the cover (e.g. "cover-dune"), see `SharedDrawables`. */
    val coverImage: String,
    /** Dominant cover color ("#RRGGBB"), used for tinted backgrounds such as the player. */
    val coverColor: String,
    val chapters: List<Chapter>,
    val isPremium: Boolean,
)

@Immutable
@Serializable
data class Chapter(
    val id: String,
    val title: String,
    val durationSeconds: Int,
)

@Immutable
@Serializable
data class Author(
    val id: String,
    val name: String,
    val bio: String,
    val born: String,
    val avatarSymbol: String,
    /** Optional photo; falls back to [avatarSymbol]. */
    val avatarImage: String? = null,
    val followers: Int,
)

@Immutable
@Serializable
data class Narrator(
    val id: String,
    val name: String,
    val bio: String,
    val avatarSymbol: String,
    val avatarImage: String? = null,
    val followers: Int,
)

@Immutable
@Serializable
data class Series(
    val id: String,
    val title: String,
    val bookIds: List<String>,
)

@Immutable
@Serializable
data class Category(
    val id: String,
    val name: String,
    /** Icon name (SF Symbol naming, mapped to Material icons by `SymbolIcon`). */
    val symbol: String,
    /** Accent color, interpreted in Display P3 for vivid accents. */
    val color: String,
)

@Immutable
@Serializable
data class Review(
    val id: String,
    val bookId: String,
    val userName: String,
    val rating: Int,
    val text: String,
    val tags: List<String>,
    val likes: Int,
    val comments: Int,
    val date: String,
)

/** A named horizontal shelf on the Home screen ("Trending Now", "Just for You", ...). */
@Immutable
@Serializable
data class Shelf(
    val id: String,
    val title: String,
    /** "cover", "ranked", "featured" or "wide". */
    val style: String,
    val bookIds: List<String>,
)

@Immutable
@Serializable
data class UserProfile(
    val name: String,
    val handle: String,
    val avatarSymbol: String,
    val avatarImage: String? = null,
    val isPremium: Boolean,
    val listeningStreakDays: Int,
    val minutesListenedThisWeek: Int,
    val dailyGoalMinutes: Int,
    /** Book id → seconds listened. */
    val progress: Map<String, Int>,
)
