package com.example.audiobook.playback

import android.content.ContentResolver
import android.content.Context
import android.net.Uri
import android.os.Bundle
import androidx.media3.common.MediaItem
import androidx.media3.common.MediaMetadata
import com.example.audiobook.R
import com.example.audiobook.core.Book
import com.example.audiobook.core.MockRepository

/**
 * Builds Media3 media items for books and chapters, and the browse tree shown
 * by Android Auto (and any other media browser):
 *
 * ```
 * root
 * ├── Home       Keep Listening + featured shelves
 * ├── Library    every book
 * └── Browse     categories → books
 * ```
 *
 * Playable items are books (`book/<id>`); playing one queues its chapters
 * (`chapter/<book id>/<index>`).
 */
object MediaCatalog {
    const val ROOT = "root"
    const val HOME = "home"
    const val LIBRARY = "library"
    const val BROWSE = "browse"
    private const val CATEGORY = "category/"
    private const val BOOK = "book/"
    private const val CHAPTER = "chapter/"

    /** Content style hints understood by Android Auto. */
    private const val CONTENT_STYLE_BROWSABLE = "android.media.browse.CONTENT_STYLE_BROWSABLE_HINT"
    private const val CONTENT_STYLE_PLAYABLE = "android.media.browse.CONTENT_STYLE_PLAYABLE_HINT"
    private const val STYLE_LIST = 1
    private const val STYLE_GRID = 2

    fun rootItem(): MediaItem = folder(ROOT, "Audiobook")

    fun children(context: Context, repo: MockRepository, parentId: String): List<MediaItem> = when {
        parentId == ROOT -> listOf(
            folder(HOME, "Home", gridChildren = true),
            folder(LIBRARY, "Library"),
            folder(BROWSE, "Browse"),
        )
        parentId == HOME -> {
            val inProgress = repo.user.progress.keys.mapNotNull(repo::book)
            val featured = repo.shelves.firstOrNull { it.id != "keep-listening" }?.let(repo::books).orEmpty()
            (inProgress + featured).distinctBy { it.id }.map { bookItem(context, repo, it) }
        }
        parentId == LIBRARY -> repo.books.map { bookItem(context, repo, it) }
        parentId == BROWSE -> repo.categories.map { folder(CATEGORY + it.id, it.name, gridChildren = true) }
        parentId.startsWith(CATEGORY) ->
            repo.booksInCategory(parentId.removePrefix(CATEGORY)).map { bookItem(context, repo, it) }
        else -> emptyList()
    }

    /** A playable item for a book (resolved to its chapters when played). */
    fun bookItem(context: Context, repo: MockRepository, book: Book): MediaItem =
        MediaItem.Builder()
            .setMediaId(BOOK + book.id)
            .setMediaMetadata(
                MediaMetadata.Builder()
                    .setTitle(book.title)
                    .setArtist(repo.author(book.authorId)?.name)
                    .setArtworkUri(ArtworkProvider.uri(context, book.coverImage))
                    .setIsBrowsable(false)
                    .setIsPlayable(true)
                    .setMediaType(MediaMetadata.MEDIA_TYPE_AUDIO_BOOK)
                    .build()
            )
            .build()

    /** One media item per chapter, so next/previous work everywhere (notification, car, headset). */
    fun chapterItems(context: Context, repo: MockRepository, book: Book): List<MediaItem> {
        val author = repo.author(book.authorId)?.name
        return book.chapters.mapIndexed { index, chapter ->
            MediaItem.Builder()
                .setMediaId("$CHAPTER${book.id}/$index")
                .setUri(audioUri(context, book))
                .setMediaMetadata(
                    MediaMetadata.Builder()
                        .setTitle(chapter.title)
                        .setAlbumTitle(book.title)
                        .setArtist(author)
                        .setArtworkUri(ArtworkProvider.uri(context, book.coverImage))
                        .setIsBrowsable(false)
                        .setIsPlayable(true)
                        .setMediaType(MediaMetadata.MEDIA_TYPE_AUDIO_BOOK_CHAPTER)
                        .build()
                )
                .build()
        }
    }

    /** Expands requested items (books from a browser) into playable chapter items. */
    fun resolve(context: Context, repo: MockRepository, items: List<MediaItem>): List<MediaItem> =
        items.flatMap { item ->
            val id = item.mediaId
            when {
                id.startsWith(BOOK) -> repo.book(id.removePrefix(BOOK))?.let { chapterItems(context, repo, it) }.orEmpty()
                id.startsWith(CHAPTER) -> {
                    val (bookId, index) = parseChapterId(id)
                    bookId?.let(repo::book)?.let { chapterItems(context, repo, it).getOrNull(index) }
                        ?.let(::listOf).orEmpty()
                }
                else -> emptyList()
            }
        }

    fun item(context: Context, repo: MockRepository, mediaId: String): MediaItem? = when {
        mediaId == ROOT -> rootItem()
        mediaId.startsWith(BOOK) -> repo.book(mediaId.removePrefix(BOOK))?.let { bookItem(context, repo, it) }
        else -> null
    }

    /** `chapter/<book id>/<index>` → (book id, index). */
    fun parseChapterId(mediaId: String?): Pair<String?, Int> {
        if (mediaId == null || !mediaId.startsWith(CHAPTER)) return null to 0
        val rest = mediaId.removePrefix(CHAPTER)
        val bookId = rest.substringBeforeLast('/')
        return bookId to (rest.substringAfterLast('/').toIntOrNull() ?: 0)
    }

    /**
     * Book-specific audio if a raw resource named after the book exists
     * (e.g. `res/raw/book_dune.m4a`), otherwise the shared sample clip.
     * Replace this with streaming URLs when you connect a backend.
     */
    fun audioUri(context: Context, book: Book): Uri {
        val name = book.id.replace('-', '_')
        @Suppress("DiscouragedApi")
        val id = context.resources.getIdentifier(name, "raw", context.packageName).takeIf { it != 0 } ?: R.raw.sample
        return Uri.Builder()
            .scheme(ContentResolver.SCHEME_ANDROID_RESOURCE)
            .authority(context.packageName)
            .appendPath(id.toString())
            .build()
    }

    private fun folder(id: String, title: String, gridChildren: Boolean = false): MediaItem {
        val extras = Bundle().apply {
            putInt(CONTENT_STYLE_BROWSABLE, STYLE_GRID)
            putInt(CONTENT_STYLE_PLAYABLE, if (gridChildren) STYLE_GRID else STYLE_LIST)
        }
        return MediaItem.Builder()
            .setMediaId(id)
            .setMediaMetadata(
                MediaMetadata.Builder()
                    .setTitle(title)
                    .setIsBrowsable(true)
                    .setIsPlayable(false)
                    .setMediaType(MediaMetadata.MEDIA_TYPE_FOLDER_MIXED)
                    .setExtras(extras)
                    .build()
            )
            .build()
    }
}
