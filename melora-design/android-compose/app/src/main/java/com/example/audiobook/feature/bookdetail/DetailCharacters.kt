package com.example.audiobook.feature.bookdetail

/** A character shown in the "Chat with Characters" row (ids match the character chat personas). */
internal data class DetailCharacter(val id: String, val name: String, val avatarImage: String)

/** Mock data: the characters readers can chat with for a book. */
internal object DetailCharacters {
    fun forBook(bookId: String): List<DetailCharacter> = when (bookId) {
        "book-dune" -> listOf(
            DetailCharacter("dune-paul", "Paul Atreides", "avatar-character-dune-paul"),
            DetailCharacter("dune-chani", "Chani", "avatar-character-dune-chani"),
            DetailCharacter("dune-duncan", "Duncan Idaho", "avatar-character-dune-duncan"),
            DetailCharacter("dune-jessica", "Lady Jessica", "avatar-character-dune-jessica"),
            DetailCharacter("dune-leto", "Duke Leto Atreides", "avatar-character-dune-leto"),
            DetailCharacter("dune-baron", "Baron Vladimir Harkonnen", "avatar-character-dune-baron"),
        )
        "book-oblomov" -> listOf(
            DetailCharacter("oblomov-ilya", "Ilya Oblomov", portrait("book-oblomov", 0)),
            DetailCharacter("oblomov-stolz", "Andrei Stolz", portrait("book-oblomov", 1)),
            DetailCharacter("oblomov-olga", "Olga Ilyinskaya", portrait("book-oblomov", 2)),
        )
        else -> listOf(
            "protagonist" to "The Protagonist",
            "mentor" to "The Mentor",
            "rival" to "The Rival",
        ).mapIndexed { index, (key, name) ->
            DetailCharacter("$bookId-$key", name, portrait(bookId, index))
        }
    }

    /** Stable people photo for a book and index (the same inputs always give the same photo). */
    fun portrait(bookId: String, index: Int): String {
        val pool = listOf(1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 13, 14, 15, 16, 17, 18)
        var seed = 0L
        bookId.codePoints().forEach { seed = (seed * 31 + it) and 0x7FFFFFFF }
        return "avatar-person-%02d".format(pool[((seed + index * 5) % pool.size).toInt()])
    }
}
