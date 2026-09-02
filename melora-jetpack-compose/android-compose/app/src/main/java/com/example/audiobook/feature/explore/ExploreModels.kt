package com.example.audiobook.feature.explore

import com.example.audiobook.core.Author
import com.example.audiobook.core.Book
import com.example.audiobook.core.MockRepository
import com.example.audiobook.core.Narrator
import com.example.audiobook.core.Series
import java.util.Locale

/** What the user is searching for. */
enum class ExploreScope(val title: String) {
    Books("Books"),
    Authors("Authors"),
    Narrators("Narrators"),
    Series("Series"),
}

/** Sort orders available for book results. */
enum class ExploreSort(val title: String) {
    Popular("Most Popular"),
    Rating("Top Rated"),
    Newest("Newest First"),
    Oldest("Oldest First"),
    Shortest("Shortest Duration"),
    Longest("Longest Duration"),
    TitleAscending("A → Z (Title)"),
    TitleDescending("Z → A (Title)"),
}

/** Content format filter. */
enum class ExploreFormat(val title: String) {
    Both("Both"),
    Audiobook("Audiobook"),
    Ebook("eBook"),
}

/** Filters applied to book results. */
data class ExploreFilter(
    val categoryId: String? = null,
    val language: String? = null,
    val format: ExploreFormat = ExploreFormat.Both,
    val lengthHours: ClosedFloatingPointRange<Float> = LENGTH_BOUNDS,
    val friendsReading: Boolean = false,
    val mostListened: Boolean = false,
) {
    /** Number of active criteria. */
    val activeCount: Int
        get() = listOf(
            categoryId != null, language != null, format != ExploreFormat.Both,
            lengthHours != LENGTH_BOUNDS, friendsReading, mostListened,
        ).count { it }

    val isActive: Boolean get() = activeCount > 0

    companion object {
        val LENGTH_BOUNDS: ClosedFloatingPointRange<Float> = 0f..24f
    }
}

/** Local search, filter and sort over repository data. */
internal class ExploreSearchEngine(private val repo: MockRepository) {

    private fun matches(text: String, query: String): Boolean =
        query.isEmpty() || text.contains(query, ignoreCase = true)

    fun books(query: String, filter: ExploreFilter, sort: ExploreSort): List<Book> {
        val q = query.trim()
        val progress = repo.user.progress
        val maxHours = ExploreFilter.LENGTH_BOUNDS.endInclusive
        val result = repo.books.filter { book ->
            val haystack = listOf(
                book.title, book.subtitle.orEmpty(),
                repo.author(book.authorId)?.name.orEmpty(),
                repo.narrator(book.narratorId)?.name.orEmpty(),
            ) + book.tags
            if (q.isNotEmpty() && haystack.none { matches(it, q) }) return@filter false
            filter.categoryId?.let { if (it !in book.categoryIds) return@filter false }
            filter.language?.let { if (book.language != it) return@filter false }
            val hours = book.durationSeconds / 3600f
            val upper = if (filter.lengthHours.endInclusive >= maxHours) Float.POSITIVE_INFINITY else filter.lengthHours.endInclusive
            if (hours < filter.lengthHours.start || hours > upper) return@filter false
            if (filter.friendsReading && (progress[book.id] ?: 0) == 0) return@filter false
            if (filter.mostListened && book.ratingCount < MOST_LISTENED_THRESHOLD) return@filter false
            true
        }
        val byTitle = compareBy<Book> { it.title.lowercase(Locale.getDefault()) }
        return when (sort) {
            ExploreSort.Popular -> result.sortedByDescending { it.ratingCount }
            ExploreSort.Rating -> result.sortedByDescending { it.rating }
            ExploreSort.Newest -> result.sortedByDescending { it.releaseYear }
            ExploreSort.Oldest -> result.sortedBy { it.releaseYear }
            ExploreSort.Shortest -> result.sortedBy { it.durationSeconds }
            ExploreSort.Longest -> result.sortedByDescending { it.durationSeconds }
            ExploreSort.TitleAscending -> result.sortedWith(byTitle)
            ExploreSort.TitleDescending -> result.sortedWith(byTitle.reversed())
        }
    }

    fun authors(query: String): List<Author> = repo.authors.filter { matches(it.name, query.trim()) }

    fun narrators(query: String): List<Narrator> = repo.narrators.filter { matches(it.name, query.trim()) }

    fun series(query: String): List<Series> = repo.series.filter { matches(it.title, query.trim()) }

    private companion object {
        const val MOST_LISTENED_THRESHOLD = 1000
    }
}

/** Compact count formatting used in search rows ("24.1k", "9k"). */
internal object ExploreCount {
    fun compact(value: Int): String {
        if (value < 1000) return value.toString()
        val thousands = Math.round(value / 100.0) / 10.0
        val text = if (thousands % 1.0 == 0.0) thousands.toInt().toString() else String.format(Locale.US, "%.1f", thousands)
        return text + "k"
    }
}
