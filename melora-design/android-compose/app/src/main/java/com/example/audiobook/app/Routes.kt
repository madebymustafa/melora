package com.example.audiobook.app

import androidx.compose.runtime.Composable
import com.example.audiobook.core.AppServices
import com.example.audiobook.feature.aichat.AskAuthorScreen
import com.example.audiobook.feature.aichat.CharacterChatScreen
import com.example.audiobook.feature.aichat.MeetCharactersScreen
import com.example.audiobook.feature.bookdetail.BookDetailScreen
import com.example.audiobook.feature.categories.CategoryDetailScreen
import com.example.audiobook.feature.goals.ListeningGoalsScreen
import com.example.audiobook.feature.home.BookListScreen
import com.example.audiobook.feature.people.AuthorProfileScreen
import com.example.audiobook.feature.people.NarratorProfileScreen
import com.example.audiobook.feature.premium.GetPremiumScreen
import com.example.audiobook.feature.reviews.RatingReviewsScreen
import com.example.audiobook.feature.reviews.WriteReviewFlowScreen
import com.example.audiobook.feature.series.SeriesDetailScreen
import com.example.audiobook.feature.wrapped.WrappedScreen

// App-wide destinations that any screen can open. Feature-internal
// destinations are declared next to their screens.

/**
 * Opening a book: books that belong to a series open the series page first
 * (its Listen button continues to the book detail); others open the detail.
 */
data class BookRoute(val bookId: String) : Screen {
    @Composable
    override fun Content() {
        val repo = AppServices.repository
        val book = repo.book(bookId) ?: return
        val series = repo.seriesOf(book)
        if (series != null) SeriesDetailScreen(series.id) else BookDetailScreen(bookId)
    }
}

/** Always the book detail, even for books in a series. */
data class BookDetailRoute(val bookId: String) : Screen {
    @Composable override fun Content() = BookDetailScreen(bookId)
}

data class AuthorRoute(val authorId: String) : Screen {
    @Composable override fun Content() = AuthorProfileScreen(authorId)
}

data class NarratorRoute(val narratorId: String) : Screen {
    @Composable override fun Content() = NarratorProfileScreen(narratorId)
}

data class SeriesRoute(val seriesId: String) : Screen {
    @Composable override fun Content() = SeriesDetailScreen(seriesId)
}

data class CategoryRoute(val categoryId: String) : Screen {
    @Composable override fun Content() = CategoryDetailScreen(categoryId)
}

data class ReviewsRoute(val bookId: String) : Screen {
    @Composable override fun Content() = RatingReviewsScreen(bookId)
}

data class CharactersRoute(val bookId: String) : Screen {
    @Composable override fun Content() = MeetCharactersScreen(bookId)
}

data class AskAuthorRoute(val bookId: String) : Screen {
    @Composable override fun Content() = AskAuthorScreen(bookId)
}

/** Chat with one character of a book (character avatars open this directly). */
data class CharacterChatRoute(val bookId: String, val characterId: String) : Screen {
    @Composable override fun Content() = CharacterChatScreen(bookId, characterId)
}

/** Full list of books ("Show All" and section chevrons). */
data class BookListRoute(val title: String, val bookIds: List<String>) : Screen {
    @Composable override fun Content() = BookListScreen(title, bookIds)
}

data object ListeningGoalsRoute : Screen {
    @Composable override fun Content() = ListeningGoalsScreen()
}

// Full-screen presentations (use `navigator.present(...)`).

data object PremiumRoute : Screen {
    @Composable
    override fun Content() {
        val navigator = LocalNavigator.current
        GetPremiumScreen(onPurchase = { navigator.dismiss() }, onClose = { navigator.dismiss() })
    }
}

data object WrappedRoute : Screen {
    @Composable
    override fun Content() {
        val navigator = LocalNavigator.current
        WrappedScreen(onClose = { navigator.dismiss() })
    }
}

data class WriteReviewRoute(val bookId: String) : Screen {
    @Composable
    override fun Content() {
        val navigator = LocalNavigator.current
        WriteReviewFlowScreen(bookId, onFinish = { navigator.dismiss() })
    }
}

data object MessagesRoute : Screen {
    @Composable override fun Content() = com.example.audiobook.feature.messages.MessagesScreen()
}

/** Gift a book (or a subscription when [bookId] is null). */
data class GiftRoute(val bookId: String?) : Screen {
    @Composable override fun Content() = com.example.audiobook.feature.gift.GiftScreen(bookId)
}

data object AppRatingRoute : Screen {
    @Composable
    override fun Content() {
        val navigator = LocalNavigator.current
        com.example.audiobook.feature.reviews.AppRatingScreen(onClose = { navigator.dismiss() })
    }
}
