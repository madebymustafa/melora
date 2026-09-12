package com.example.audiobook.feature.wrapped

import androidx.compose.ui.graphics.Color
import com.example.audiobook.core.MockRepository
import com.example.audiobook.designsystem.hexColor
import java.util.Calendar
import kotlin.math.roundToInt

// region Slide palette

/** Flat color and identity of each Wrapped slide, in playback order. */
internal enum class WrappedSlide {
    Intro, TopShelf, Authors, Genres, Narrators, Badges;

    data class Palette(val background: Color, val ink: Color, val accent: Color, val surface: Color)

    val palette: Palette
        get() = when (this) {
            Intro -> Palette(hexColor("#0F766E"), Color.White, hexColor("#FACC15"), Color.White.copy(alpha = 0.14f))
            TopShelf -> Palette(hexColor("#FEF3C7"), hexColor("#7C2D12"), hexColor("#B45309"), hexColor("#7C2D12").copy(alpha = 0.08f))
            Authors -> Palette(hexColor("#D8B4FE"), hexColor("#581C87"), hexColor("#FACC15"), hexColor("#FDE68A"))
            Genres -> Palette(hexColor("#4C1D95"), Color.White, hexColor("#E879F9"), Color.White.copy(alpha = 0.12f))
            Narrators -> Palette(hexColor("#047857"), Color.White, hexColor("#FBBF24"), Color.White.copy(alpha = 0.12f))
            Badges -> Palette(hexColor("#FFEDD5"), hexColor("#7C2D12"), hexColor("#EA580C"), hexColor("#7C2D12").copy(alpha = 0.08f))
        }
}

// endregion

// region Content

/** Copy and artwork shown on the Wrapped slides. */
internal object WrappedContent {
    data class Ranked(val name: String, val detail: String)
    data class Person(val name: String, val image: String)

    val covers = listOf(
        "wrapped-cover-oblomov", "wrapped-cover-war-and-peace", "wrapped-cover-diary-of-a-madman",
        "wrapped-cover-crime-and-punishment", "wrapped-cover-war-and-peace-audio", "wrapped-cover-notes-from-underground",
    )

    val topAuthor = Person("Fyodor Dostoevsky", "wrapped-author-dostoevsky")

    val authors = listOf(
        Person("Yuval Noah Harari", "wrapped-author-harari"),
        Person("Frank Herbert", "wrapped-author-herbert"),
        Person("George Orwell", "wrapped-author-orwell"),
        Person("Ivan Goncharov", "wrapped-author-goncharov"),
        Person("J.R.R. Tolkien", "wrapped-author-tolkien"),
        Person("Leo Tolstoy", "wrapped-author-tolstoy"),
    )

    val genres = listOf(
        Ranked("Fantasy", "184 hours"), Ranked("Classics", "49 hours"),
        Ranked("Sci-Fi", "30 hours"), Ranked("Non-Fiction", "18 hours"),
        Ranked("Philosophy", "16 hours"), Ranked("Adventure", "2 hours"),
    )

    val narrators = listOf(
        Ranked("Marisol Quinn", "8 Book"), Ranked("Theo Harlan", "5 Book"),
        Ranked("Priya Desai", "3 Book"), Ranked("Gideon Ashford", "3 Book"),
        Ranked("Lena Okafor", "2 Book"), Ranked("AI Voice – Nova", "1 Book"),
    )

    val badges = listOf(
        Person("Page Turner", "badge-page-turner"), Person("Classics", "badge-classics"),
        Person("Russian Classics", "badge-russian-classics"), Person("The Historian", "badge-the-historian"),
        Person("100 Club", "badge-100-club"),
    )
}

// endregion

// region Stats

/**
 * Aggregated listening statistics shown across the Wrapped slides.
 *
 * Everything is derived from [MockRepository]; swap the source for real
 * listening history to power the screens with live data.
 */
internal class WrappedStats(repo: MockRepository) {
    val year: Int = Calendar.getInstance().get(Calendar.YEAR)
    val totalMinutes: Int
    val completedCount: Int
    val topCategoryName: String
    private val topGenreName: String

    val hours: Int get() = totalMinutes / 60

    /** Plain-text summary used by the share sheet. */
    val shareText: String
        get() = "My $year Wrapped: $hours hours of audiobooks, $completedCount books finished. Top genre: $topGenreName."

    init {
        val user = repo.user
        val listened = user.progress.values.sum()
        val catalogue = repo.books.sumOf { it.durationSeconds }
        val seconds = if (listened > 0) listened else catalogue
        totalMinutes = if (seconds > 0) seconds / 60 else 14_208

        val finished = repo.books.count { book ->
            val done = user.progress[book.id] ?: return@count false
            done >= book.durationSeconds * 0.9
        }
        completedCount = if (finished > 0) finished else if (repo.books.isEmpty()) 18 else repo.books.size

        val top = repo.categories
            .map { it to repo.booksInCategory(it.id) }
            .maxByOrNull { it.second.size }
        topCategoryName = top?.first?.name ?: "Classics"

        val byHours = repo.categories.mapNotNull { category ->
            val total = repo.booksInCategory(category.id).sumOf { it.durationSeconds }
            if (total > 0) category.name to maxOf(1, (total / 3600.0).roundToInt()) else null
        }.sortedByDescending { it.second }
        topGenreName = byHours.firstOrNull()?.first ?: "Fantasy"
    }
}

// endregion
