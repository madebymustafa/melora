package com.example.audiobook.feature.home

import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.PaddingValues
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.WindowInsets
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.navigationBars
import androidx.compose.foundation.layout.offset
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.statusBarsPadding
import androidx.compose.foundation.layout.windowInsetsPadding
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.LazyRow
import androidx.compose.foundation.lazy.itemsIndexed
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.verticalScroll
import androidx.compose.runtime.Composable
import androidx.compose.runtime.CompositionLocalProvider
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.semantics.contentDescription
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.unit.dp
import com.example.audiobook.app.BookListRoute
import com.example.audiobook.app.BookRoute
import com.example.audiobook.app.CategoryRoute
import com.example.audiobook.app.LocalNavigator
import com.example.audiobook.app.MessagesRoute
import com.example.audiobook.app.WrappedRoute
import com.example.audiobook.core.AppServices
import com.example.audiobook.core.Book
import com.example.audiobook.designsystem.AppTheme
import com.example.audiobook.designsystem.KitIcon
import com.example.audiobook.designsystem.LocalGlassBackdrop
import com.example.audiobook.designsystem.Motion
import com.example.audiobook.designsystem.Spacing
import com.example.audiobook.designsystem.appear
import com.example.audiobook.designsystem.components.AppScreen
import com.example.audiobook.designsystem.components.Avatar
import com.example.audiobook.designsystem.components.BookCover
import com.example.audiobook.designsystem.components.Format
import com.example.audiobook.designsystem.components.LocalBottomInset
import com.example.audiobook.designsystem.components.TitleStyle
import com.example.audiobook.designsystem.glass
import com.example.audiobook.designsystem.pressable
import com.example.audiobook.feature.categories.CategoriesRoute
import com.example.audiobook.feature.notifications.NotificationsRoute
import androidx.compose.material3.Text

/**
 * Home tab, laid out like the design: navigation row, week goals, Wrapped
 * banner, editor's pick card, then the shelves in design order.
 *
 * Book order, progress and the "Book of the Week" placement are mock data
 * ([HomeSection.design]); swap them for your own recommendation feed.
 */
@Composable
fun HomeScreen() {
    val repo = AppServices.repository
    val nav = LocalNavigator.current
    val colors = AppTheme.colors

    Column(
        Modifier
            .fillMaxSize()
            .background(colors.background)
            .verticalScroll(rememberScrollState())
            .statusBarsPadding()
            .padding(bottom = Spacing.md + LocalBottomInset.current)
            .windowInsetsPadding(WindowInsets.navigationBars),
        verticalArrangement = Arrangement.spacedBy(Spacing.md),
    ) {
        NavigationRow(Modifier.appear(0))
        Box(Modifier.appear(50)) { WeekGoals(repo.books) }
        WrappedBanner(
            books = listOf("book-oblomov", "book-dune", "book-1984").mapNotNull(repo::book),
            modifier = Modifier.padding(horizontal = Spacing.md).appear(80),
        ) { nav.present(WrappedRoute) }
        EditorsPickCard(
            books = listOf("book-sapiens", "book-the-antidote-for-everything", "book-the-burning-island").mapNotNull(repo::book),
            modifier = Modifier.padding(horizontal = Spacing.md).appear(100),
        )
        Column(verticalArrangement = Arrangement.spacedBy(44.dp)) {
            HomeSection.design.forEachIndexed { index, section ->
                Box(Modifier.appear(minOf(150 + index * 40, 400))) { SectionView(section) }
            }
        }
    }
}

/** Avatar on the left, mail and bell on the right (56 dp row). */
@Composable
private fun NavigationRow(modifier: Modifier = Modifier) {
    val nav = LocalNavigator.current
    val colors = AppTheme.colors
    val user = AppServices.repository.user
    Row(
        modifier
            .fillMaxWidth()
            .height(56.dp)
            .padding(horizontal = Spacing.md),
        verticalAlignment = Alignment.CenterVertically,
    ) {
        Avatar(
            image = user.avatarImage,
            symbol = user.avatarSymbol,
            size = 32.dp,
            modifier = Modifier.border(2.dp, colors.background, CircleShape),
        )
        Spacer(Modifier.weight(1f))
        // Mail and bell share one glass capsule. The row sits over the plain
        // background, so the translucent glass fill is used here.
        CompositionLocalProvider(LocalGlassBackdrop provides null) {
            Row(
                Modifier
                    .height(44.dp)
                    .glass(CircleShape)
                    .padding(horizontal = Spacing.md),
                horizontalArrangement = Arrangement.spacedBy(Spacing.md),
                verticalAlignment = Alignment.CenterVertically,
            ) {
                Box(Modifier.pressable { nav.push(MessagesRoute) }.semantics { contentDescription = "Messages" }) {
                    KitIcon("envelope", size = 20.dp, tint = colors.foreground)
                }
                Box(Modifier.pressable { nav.push(NotificationsRoute) }.semantics { contentDescription = "Notifications" }) {
                    KitIcon("bell", size = 20.dp, tint = colors.foreground)
                    Box(
                        Modifier
                            .align(Alignment.TopEnd)
                            .offset(x = 1.dp, y = (-1).dp)
                            .size(6.dp)
                            .background(colors.destructive, CircleShape),
                    )
                }
            }
        }
    }
}

// MARK: Sections

@Composable
private fun SectionView(section: HomeSection) {
    val repo = AppServices.repository
    val nav = LocalNavigator.current
    when (section.kind) {
        HomeSection.Kind.Categories -> CategoryGrid(section.names)
        HomeSection.Kind.Featured -> {
            val book = repo.book(section.bookIds[0]) ?: return
            Column(Modifier.padding(horizontal = Spacing.md), verticalArrangement = Arrangement.spacedBy(Spacing.sm)) {
                HomeSectionHeader(
                    section.title,
                    section.subtitle,
                    Modifier.pressable { nav.push(BookListRoute(section.title, section.bookIds)) },
                )
                FeaturedBookCard(book)
            }
        }
        else -> Column(verticalArrangement = Arrangement.spacedBy(Spacing.sm)) {
            HomeSectionHeader(
                section.title,
                section.subtitle,
                Modifier
                    .padding(horizontal = Spacing.md)
                    .pressable { nav.push(BookListRoute(section.title, section.bookIds)) },
            )
            val books = section.bookIds.mapNotNull(repo::book)
            LazyRow(
                contentPadding = PaddingValues(horizontal = Spacing.md),
                horizontalArrangement = Arrangement.spacedBy(Spacing.md),
                verticalAlignment = Alignment.Top,
            ) {
                itemsIndexed(books) { index, book ->
                    Box(Modifier.pressable { nav.push(BookRoute(book.id)) }) {
                        when (section.kind) {
                            HomeSection.Kind.Progress ->
                                KeepListeningItem(book, HomeSection.progress[index % HomeSection.progress.size])
                            HomeSection.Kind.Ranked -> RankedItem(book, index + 1)
                            else -> CoverItem(book)
                        }
                    }
                }
            }
        }
    }
}

/** Two-column grid of category chips with a faint art texture behind each name. */
@Composable
private fun CategoryGrid(names: List<String>) {
    val repo = AppServices.repository
    val nav = LocalNavigator.current
    val crops = listOf(
        ArtCrop("home-category-art-1", 1.6396f, 5.2723f, -0.5333f, -0.8108f, 0.2f),
        ArtCrop("home-category-art-1", 1.4833f, 5.1346f, 0f, -0.1731f, 0.4f),
        ArtCrop("home-category-art-1", 1.7722f, 5.0979f, -0.1889f, -1.5402f, 0.2f),
        ArtCrop("home-category-art-2", 1.6396f, 4.5416f, -0.5333f, -2.7339f, 0.2f),
        ArtCrop("home-category-art-2", 1.6146f, 4.3639f, 0f, -1.3255f, 0.2f),
        ArtCrop("home-category-art-2", -1.2137f, -3.9429f, 1.0692f, 3.2692f, 0.2f),
    )
    Column(Modifier.padding(horizontal = Spacing.md), verticalArrangement = Arrangement.spacedBy(Spacing.sm)) {
        HomeSectionHeader("Categories", modifier = Modifier.pressable { nav.push(CategoriesRoute) })
        Column(verticalArrangement = Arrangement.spacedBy(10.dp)) {
            names.chunked(2).forEachIndexed { row, pair ->
                Row(horizontalArrangement = Arrangement.spacedBy(10.dp)) {
                    pair.forEachIndexed { column, name ->
                        val index = row * 2 + column
                        val category = repo.categories.firstOrNull { it.name == name }
                        CategoryArtChip(
                            name,
                            crops[index % crops.size],
                            Modifier
                                .weight(1f)
                                .then(if (category != null) Modifier.pressable { nav.push(CategoryRoute(category.id)) } else Modifier),
                        )
                    }
                    if (pair.size == 1) Spacer(Modifier.weight(1f))
                }
            }
        }
    }
}

// MARK: Section data

/** One block of the home feed, in design order. */
private data class HomeSection(
    val id: String,
    val title: String,
    val kind: Kind,
    val subtitle: String? = null,
    val bookIds: List<String> = emptyList(),
    val names: List<String> = emptyList(),
) {
    enum class Kind { Progress, Ranked, Featured, Categories, Cover }

    companion object {
        /** Listening progress of the "Keep Listening" items. */
        val progress = listOf(0.18f, 0.62f, 0.87f, 0.05f, 0.92f, 0.88f, 0.56f)

        val design = listOf(
            HomeSection("keep", "Keep Listening", Kind.Progress, bookIds = listOf(
                "book-ikigai", "book-the-lord-of-the-rings", "book-1984", "book-the-art-of-war",
                "book-oblomov", "book-happy-you-know-it", "book-the-queen-of-hearts")),
            HomeSection("trending", "Trending Now", Kind.Ranked, bookIds = listOf(
                "book-sapiens", "book-dune", "book-the-queen-of-hearts", "book-oblomov", "book-1984")),
            HomeSection("botw", "Book of the Week", Kind.Featured, bookIds = listOf("book-oblomov")),
            HomeSection("categories", "Categories", Kind.Categories, names = listOf(
                "Non-fiction", "Classics", "Mystery & Crime", "Psychology", "Fantasy", "Historical Fiction")),
            HomeSection("editors", "Editor's Pick", Kind.Cover, bookIds = listOf(
                "book-the-queen-of-hearts", "book-the-lord-of-the-rings", "book-the-art-of-war",
                "book-sapiens", "book-ikigai", "book-dune")),
            HomeSection("for-you", "Just for You", Kind.Cover, bookIds = listOf(
                "book-dune", "book-1984", "book-the-art-of-war", "book-oblomov", "book-ikigai", "book-the-lord-of-the-rings")),
            HomeSection("next-week", "Coming Next Week", Kind.Featured, bookIds = listOf("book-dune")),
            HomeSection("botw-2", "Book of the Week", Kind.Cover, bookIds = listOf(
                "book-the-art-of-war", "book-sapiens", "book-dune", "book-the-queen-of-hearts", "book-1984", "book-ikigai")),
            HomeSection("finished", "Because You Finished", Kind.Cover, subtitle = "Dune - Part Two", bookIds = listOf(
                "book-1984", "book-the-lord-of-the-rings", "book-ikigai", "book-happy-you-know-it", "book-oblomov")),
            HomeSection("might-like", "You Might Also Like", Kind.Cover, bookIds = listOf(
                "book-dune", "book-happy-you-know-it", "book-the-art-of-war", "book-the-queen-of-hearts", "book-oblomov")),
            HomeSection("discover", "Discover New Reads", Kind.Cover, bookIds = listOf(
                "book-the-queen-of-hearts", "book-the-art-of-war", "book-sapiens", "book-ikigai", "book-the-burning-island")),
            HomeSection("short", "Short Reads (Under 3 Hours)", Kind.Cover, bookIds = listOf(
                "book-the-burning-island", "book-the-antidote-for-everything", "book-sapiens", "book-1984")),
        )
    }
}

// MARK: Book list

/** Full list behind a Home shelf's "Show All" or section chevron. */
@Composable
fun BookListScreen(title: String, bookIds: List<String>) {
    val repo = AppServices.repository
    val books = bookIds.mapNotNull(repo::book)
    AppScreen(title = title, titleStyle = TitleStyle.Inline) { padding ->
        LazyColumn(
            Modifier.fillMaxSize(),
            contentPadding = PaddingValues(
                start = Spacing.md,
                end = Spacing.md,
                top = padding.calculateTopPadding() + Spacing.xs,
                bottom = padding.calculateBottomPadding() + Spacing.xl,
            ),
        ) {
            itemsIndexed(books, key = { _, book -> book.id }) { index, book ->
                BookListRow(
                    book = book,
                    caption = repo.author(book.authorId)?.name ?: "",
                    showsDivider = index < books.size - 1,
                    modifier = Modifier.appear(minOf(index * Motion.STAGGER, 500)),
                )
            }
        }
    }
}

/** Cover, title, author and duration, with a hairline divider under the text. */
@Composable
private fun BookListRow(book: Book, caption: String, showsDivider: Boolean, modifier: Modifier = Modifier) {
    val nav = LocalNavigator.current
    val colors = AppTheme.colors
    Box(modifier.fillMaxWidth().pressable { nav.push(BookRoute(book.id)) }) {
        Row(
            Modifier.fillMaxWidth().padding(vertical = Spacing.sm),
            horizontalArrangement = Arrangement.spacedBy(Spacing.md),
            verticalAlignment = Alignment.CenterVertically,
        ) {
            BookCover(book, width = 64.dp)
            Column(Modifier.weight(1f), verticalArrangement = Arrangement.spacedBy(Spacing.xxs)) {
                Text(book.title, style = AppTheme.type.smMedium, color = colors.foreground, maxLines = 1, overflow = TextOverflow.Ellipsis)
                Text(caption, style = AppTheme.type.xs, color = colors.foreground(0.7f), maxLines = 1, overflow = TextOverflow.Ellipsis)
                Text(Format.duration(book.durationSeconds), style = AppTheme.type.xs, color = colors.foreground(0.6f))
            }
        }
        if (showsDivider) {
            Box(
                Modifier
                    .align(Alignment.BottomStart)
                    .fillMaxWidth()
                    .padding(start = 80.dp)
                    .height(0.5.dp)
                    .background(colors.border),
            )
        }
    }
}
