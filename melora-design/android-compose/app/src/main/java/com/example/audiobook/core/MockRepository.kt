package com.example.audiobook.core

import android.content.Context
import kotlinx.serialization.json.Json

/**
 * Loads the bundled mock data (`assets/mock-data/<name>.json`, synced from
 * `shared/mock-data`) and exposes simple lookups.
 *
 * This is the single data source for the whole app. To connect a real
 * backend, keep this API and replace the loading code with network calls.
 */
class MockRepository(context: Context) {
    private val json = Json { ignoreUnknownKeys = true }
    private val assets = context.applicationContext.assets

    private inline fun <reified T> load(name: String): T =
        assets.open("mock-data/$name.json").bufferedReader().use { json.decodeFromString(it.readText()) }

    val books: List<Book> = load("books")
    val authors: List<Author> = load("authors")
    val narrators: List<Narrator> = load("narrators")
    val series: List<Series> = load("series")
    val categories: List<Category> = load("categories")
    val reviews: List<Review> = load("reviews")
    val shelves: List<Shelf> = load("shelves")
    val user: UserProfile = load("user")

    private val booksById = books.associateBy { it.id }

    fun book(id: String): Book? = booksById[id]
    fun author(id: String): Author? = authors.firstOrNull { it.id == id }
    fun narrator(id: String): Narrator? = narrators.firstOrNull { it.id == id }
    fun category(id: String): Category? = categories.firstOrNull { it.id == id }
    fun seriesOf(book: Book): Series? = series.firstOrNull { book.id in it.bookIds }
    fun books(shelf: Shelf): List<Book> = shelf.bookIds.mapNotNull(::book)
    fun books(ids: List<String>): List<Book> = ids.mapNotNull(::book)
    fun booksByAuthor(authorId: String): List<Book> = books.filter { it.authorId == authorId }
    fun booksByNarrator(narratorId: String): List<Book> = books.filter { it.narratorId == narratorId }
    fun booksInCategory(id: String): List<Book> = books.filter { id in it.categoryIds }
    fun reviews(bookId: String): List<Review> = reviews.filter { it.bookId == bookId }
}
