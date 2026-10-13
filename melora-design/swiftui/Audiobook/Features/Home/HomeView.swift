import SwiftUI

/// Home tab, laid out exactly like the design: navigation row, week goals,
/// editor's pick card, then the shelves in design order.
///
/// Book order, progress and the "Book of the Week" placement are mock data
/// (`HomeSection.design`); swap them for your own recommendation feed.
struct HomeView: View {
    @Environment(MockRepository.self) private var repo
    @Environment(PlayerStore.self) private var player
    @State private var showNotifications = false
    @State private var showMessages = false
    @Environment(\.router) private var router
    @State private var showWrapped = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Spacing.md) {
                navigation
                    .appear(delay: 0)
                WeekGoalsView(books: repo.books)
                    .appear(delay: 0.05)
                WrappedBanner(books: ["book-oblomov", "book-dune", "book-1984"].compactMap(repo.book)) {
                    showWrapped = true
                }
                .padding(.horizontal, Spacing.md)
                .appear(delay: 0.08)
                EditorsPickCard(books: ["book-sapiens", "book-the-antidote-for-everything", "book-the-burning-island"]
                    .compactMap(repo.book))
                    .padding(.horizontal, Spacing.md)
                    .appear(delay: 0.1)

                VStack(alignment: .leading, spacing: 44) {
                    ForEach(Array(HomeSection.design.enumerated()), id: \.element.id) { index, section in
                        sectionView(section)
                            .appear(delay: min(0.15 + Double(index) * 0.04, 0.4))
                    }
                }
            }
            .padding(.bottom, Spacing.md)
        }
        .scrollIndicators(.hidden)
        .background(Color.Theme.background)
        .toolbar(.hidden, for: .navigationBar)
        .sheet(isPresented: $showNotifications) {
            NavigationStack {
                NotificationsView()
                    .toolbar {
                        ToolbarItem(placement: .topBarLeading) {
                            Button(role: .close) { showNotifications = false }
                        }
                    }
            }
            .presentationDragIndicator(.visible)
        }
        .fullScreenCover(isPresented: $showWrapped) {
            WrappedView(onClose: { showWrapped = false })
        }
    }

    // MARK: Navigation row

    /// Avatar on the left, mail and bell on the right (56 pt row).
    private var navigation: some View {
        HStack {
            Avatar(image: repo.user?.avatarImage, symbol: repo.user?.avatarSymbol ?? "person.fill", size: 32)
                .overlay(Circle().strokeBorder(Color.Theme.background, lineWidth: 2))
            Spacer()
            // Mail and bell share one glass capsule, like the other screens' toolbar pairs.
            HStack(spacing: Spacing.md) {
                Button { showMessages = true } label: {
                    KitIcon("envelope", size: 20).foregroundStyle(Color.Theme.foreground)
                }
                .buttonStyle(.pressable)
                .accessibilityLabel("Messages")
                Button { showNotifications = true } label: {
                    KitIcon("bell", size: 20)
                        .foregroundStyle(Color.Theme.foreground)
                        .overlay(alignment: .topTrailing) {
                            Circle().fill(Color.Theme.destructive).frame(width: 6, height: 6).offset(x: 1, y: -1)
                        }
                }
                .buttonStyle(.pressable)
                .accessibilityLabel("Notifications")
            }
            .padding(.horizontal, Spacing.md)
            .frame(height: 44)
            .appGlass(in: Capsule(), interactive: true)
        }
        .padding(.horizontal, Spacing.md)
        .frame(height: 56)
        .navigationDestination(isPresented: $showMessages) { MessagesView() }
    }

    // MARK: Sections

    @ViewBuilder
    private func sectionView(_ section: HomeSection) -> some View {
        switch section.kind {
        case .categories:
            CategoryGrid(names: section.names)
        case .featured:
            if let book = repo.book(section.bookIds[0]) {
                VStack(alignment: .leading, spacing: Spacing.sm) {
                    HomeSectionHeader(title: LocalizedStringKey(section.title), subtitle: section.subtitle)
                    FeaturedBookCard(book: book)
                }
                .padding(.horizontal, Spacing.md)
            }
        case .progress, .ranked, .cover:
            VStack(alignment: .leading, spacing: Spacing.sm) {
                Button { router?.push(AppRoute.bookList(section.title, section.bookIds)) } label: {
                    HomeSectionHeader(title: LocalizedStringKey(section.title), subtitle: section.subtitle)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.pressable)
                .padding(.horizontal, Spacing.md)
                ScrollView(.horizontal) {
                    LazyHStack(alignment: .top, spacing: Spacing.md) {
                        ForEach(Array(section.bookIds.enumerated()), id: \.offset) { index, id in
                            if let book = repo.book(id) {
                                NavigationLink(value: book) { item(section, book: book, index: index) }
                                    .buttonStyle(.pressable)
                            }
                        }
                    }
                    .padding(.horizontal, Spacing.md)
                }
                .scrollIndicators(.hidden)
            }
        }
    }

    @ViewBuilder
    private func item(_ section: HomeSection, book: Book, index: Int) -> some View {
        switch section.kind {
        case .progress: KeepListeningItem(book: book, fraction: HomeSection.progress[index % HomeSection.progress.count])
        case .ranked: RankedItem(book: book, rank: index + 1)
        default: CoverItem(book: book)
        }
    }
}

// MARK: - Section data

/// One block of the home feed, in design order.
private struct HomeSection: Identifiable {
    enum Kind { case progress, ranked, featured, categories, cover }

    let id: String
    let title: String
    var subtitle: String?
    let kind: Kind
    var bookIds: [String] = []
    var names: [String] = []

    /// Listening progress of the "Keep Listening" items.
    static let progress: [Double] = [0.18, 0.62, 0.87, 0.05, 0.92, 0.88, 0.56]

    static let design: [HomeSection] = [
        .init(id: "keep", title: "Keep Listening", kind: .progress, bookIds: [
            "book-ikigai", "book-the-lord-of-the-rings", "book-1984", "book-the-art-of-war",
            "book-oblomov", "book-happy-you-know-it", "book-the-queen-of-hearts"]),
        .init(id: "trending", title: "Trending Now", kind: .ranked, bookIds: [
            "book-sapiens", "book-dune", "book-the-queen-of-hearts", "book-oblomov", "book-1984"]),
        .init(id: "botw", title: "Book of the Week", kind: .featured, bookIds: ["book-oblomov"]),
        .init(id: "categories", title: "Categories", kind: .categories, names: [
            "Non-fiction", "Classics", "Mystery & Crime", "Psychology", "Fantasy", "Historical Fiction"]),
        .init(id: "editors", title: "Editor's Pick", kind: .cover, bookIds: [
            "book-the-queen-of-hearts", "book-the-lord-of-the-rings", "book-the-art-of-war",
            "book-sapiens", "book-ikigai", "book-dune"]),
        .init(id: "for-you", title: "Just for You", kind: .cover, bookIds: [
            "book-dune", "book-1984", "book-the-art-of-war", "book-oblomov", "book-ikigai", "book-the-lord-of-the-rings"]),
        .init(id: "next-week", title: "Coming Next Week", kind: .featured, bookIds: ["book-dune"]),
        .init(id: "botw-2", title: "Book of the Week", kind: .cover, bookIds: [
            "book-the-art-of-war", "book-sapiens", "book-dune", "book-the-queen-of-hearts", "book-1984", "book-ikigai"]),
        .init(id: "finished", title: "Because You Finished", subtitle: "Dune - Part Two", kind: .cover, bookIds: [
            "book-1984", "book-the-lord-of-the-rings", "book-ikigai", "book-happy-you-know-it", "book-oblomov"]),
        .init(id: "might-like", title: "You Might Also Like", kind: .cover, bookIds: [
            "book-dune", "book-happy-you-know-it", "book-the-art-of-war", "book-the-queen-of-hearts", "book-oblomov"]),
        .init(id: "discover", title: "Discover New Reads", kind: .cover, bookIds: [
            "book-the-queen-of-hearts", "book-the-art-of-war", "book-sapiens", "book-ikigai", "book-the-burning-island"]),
        .init(id: "short", title: "Short Reads (Under 3 Hours)", kind: .cover, bookIds: [
            "book-the-burning-island", "book-the-antidote-for-everything", "book-sapiens", "book-1984"]),
    ]
}

/// Section title (18 semibold) with a trailing chevron and optional subtitle.
private struct HomeSectionHeader: View {
    let title: LocalizedStringKey
    var subtitle: String?

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Text(title)
                    .font(.system(size: 18, weight: .semibold))
                    .frame(height: 28)
                Spacer()
                KitIcon("chevron.right", size: 20)
            }
            .foregroundStyle(Color.Theme.foreground)
            if let subtitle {
                Text(subtitle)
                    .font(.system(size: 13))
                    .foregroundStyle(Color.Theme.foreground(0.7))
                    .frame(height: 16)
            }
        }
    }
}

// MARK: - Week goals

/// Seven day items: weekday letter above a 36 pt day circle with a progress ring.
private struct WeekGoalsView: View {
    let books: [Book]

    /// The window shows four past days, today and two upcoming days.
    private let today = 4
    /// Mock daily goal progress (1 = reached).
    private let progress: [Double] = [0.87, 1, 1, 0.25, 0.97, 0, 0]

    var body: some View {
        // Justified: first and last day touch the margins on every screen width.
        HStack(spacing: 0) {
            ForEach(0..<7, id: \.self) { index in
                if index > 0 { Spacer(minLength: Spacing.xs) }
                VStack(spacing: Spacing.sm) {
                    Text(letter(index))
                        .font(.system(size: 12, weight: .medium))
                        .foregroundStyle(Color.Theme.foreground(0.5))
                        .frame(height: 16)
                    day(index)
                }
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.horizontal, Spacing.md + 4)
        .padding(.vertical, Spacing.xs)
    }

    private func day(_ index: Int) -> some View {
        let value = progress[index]
        return ZStack {
            if value > 0, !books.isEmpty {
                Image(books[index % books.count].coverImage)
                    .resizable()
                    .scaledToFill()
                    .frame(width: 36, height: 36)
                    .clipShape(Circle())
                    .opacity(0.4)
            } else {
                Circle().fill(Color.Theme.card)
            }
            if value >= 1 {
                KitIcon("checkmark", size: 16).foregroundStyle(Color.Theme.foreground)
            } else {
                Text("\(dayNumber(index))")
                    .font(.system(size: 13, weight: .medium))
                    .foregroundStyle(Color.Theme.foreground(0.6))
            }
        }
        .frame(width: 36, height: 36)
        .overlay {
            ZStack {
                Circle().strokeBorder(Color.Theme.foreground(0.15), lineWidth: 1.5)
                Circle().trim(from: 0, to: value)
                    .stroke(Color.Theme.foreground, style: StrokeStyle(lineWidth: 1.5, lineCap: .round))
                    .rotationEffect(.degrees(-90))
                    .padding(0.75)
            }
            .frame(width: 44, height: 44)
        }
    }

    private func date(_ index: Int) -> Date {
        Calendar.current.date(byAdding: .day, value: index - today, to: .now) ?? .now
    }

    private func dayNumber(_ index: Int) -> Int { Calendar.current.component(.day, from: date(index)) }

    private func letter(_ index: Int) -> String {
        let weekday = Calendar.current.component(.weekday, from: date(index)) - 1
        return Calendar.current.veryShortWeekdaySymbols[weekday]
    }
}

// MARK: - Editor's pick card

private struct EditorsPickCard: View {
    let books: [Book]
    @Environment(MockRepository.self) private var repo
    @Environment(\.router) private var router

    /// The full Editor's Pick shelf from the mock data, shown by "Show All".
    private static let allPicks = ["book-sapiens", "book-the-antidote-for-everything", "book-the-burning-island",
                                   "book-1984", "book-the-art-of-war", "book-the-queen-of-hearts", "book-ikigai"]

    var body: some View {
        VStack(spacing: Spacing.lg) {
            HStack(spacing: Spacing.md) {
                AnimatedLaurel(side: .leading, height: 68.4, delay: 0.25)
                VStack(spacing: 4) {
                    Text("Editor's Pick")
                        .font(.system(size: 16, weight: .medium))
                        .foregroundStyle(Color.Theme.foreground(0.9))
                    Text("Peaceful, immersive stories for\nyour quiet time.")
                        .font(.system(size: 12))
                        .foregroundStyle(Color.Theme.foreground(0.7))
                        .multilineTextAlignment(.center)
                }
                AnimatedLaurel(side: .trailing, height: 68.4, delay: 0.25)
            }

            VStack(spacing: 10) {
                ForEach(Array(books.enumerated()), id: \.element.id) { index, book in
                    NavigationLink(value: book) {
                        HStack(spacing: Spacing.md) {
                            BookCover(book: book, width: 44, cornerRadius: Radius.sm)
                            VStack(alignment: .leading, spacing: 4) {
                                Text(book.title)
                                    .font(.system(size: 13, weight: .medium))
                                    .foregroundStyle(Color.Theme.foreground)
                                Text(repo.author(book.authorId)?.name ?? "")
                                    .font(.system(size: 13))
                                    .foregroundStyle(Color.Theme.foreground(0.7))
                            }
                            .lineLimit(1)
                            Spacer(minLength: 0)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                    }
                    .buttonStyle(.pressable)

                    Rectangle()
                        .fill(Color.Theme.border)
                        .frame(height: 0.5)
                        .padding(.leading, 60)
                }
                Button { router?.push(AppRoute.bookList("Editor's Pick", Self.allPicks)) } label: {
                    Text("Show All")
                        .font(.system(size: 13))
                        .foregroundStyle(Color.Theme.foreground(0.7))
                        .frame(maxWidth: .infinity)
                        .frame(height: 16)
                        .padding(.top, Spacing.xs)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.pressable)
            }
        }
        .padding(Spacing.md)
        .background(Color.Theme.elevated, in: RoundedRectangle(cornerRadius: Radius.lg, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: Radius.lg, style: .continuous)
                .strokeBorder(Color.Theme.border, lineWidth: 0.5)
        }
    }
}

// MARK: - Shelf items

/// 158 pt cover with title and author.
private struct CoverItem: View {
    let book: Book
    @Environment(MockRepository.self) private var repo

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.xs) {
            BookCover(book: book, width: 158, cornerRadius: Radius.sm)
            VStack(alignment: .leading, spacing: 4) {
                Text(book.title)
                    .font(.system(size: 13, weight: .medium))
                    .foregroundStyle(Color.Theme.foreground)
                Text(repo.author(book.authorId)?.name ?? "")
                    .font(.system(size: 12))
                    .foregroundStyle(Color.Theme.foreground(0.6))
            }
            .lineLimit(1)
        }
        .frame(width: 158, alignment: .leading)
    }
}

/// Cover, thin progress bar, time left and title.
private struct KeepListeningItem: View {
    let book: Book
    let fraction: Double
    @State private var shownProgress: Double = 0

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.xs) {
            BookCover(book: book, width: 158, cornerRadius: Radius.sm)

            ProgressView(value: shownProgress)
                .tint(Color.Theme.primary)

            Text("\(DurationFormat.short(Int(Double(book.durationSeconds) * (1 - fraction)))) left")
                .font(.system(size: 12))
                .foregroundStyle(Color.Theme.foreground(0.6))
                .lineLimit(1)
                .frame(height: 16)
            Text(book.title)
                .font(.system(size: 13, weight: .medium))
                .foregroundStyle(Color.Theme.foreground)
                .lineLimit(1)
                .frame(height: 16)
        }
        .frame(width: 158, alignment: .leading)
        .onAppear {
            withAnimation(.easeOut(duration: 0.9).delay(0.3)) { shownProgress = fraction }
        }
    }
}

/// 200 pt card: big rank number next to a portrait cover, title and author below.
/// Big rank number that tucks behind the cover's lower-left corner.
private struct RankedItem: View {
    let book: Book
    let rank: Int
    @Environment(MockRepository.self) private var repo

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.xs) {
            HStack(alignment: .bottom, spacing: -18) {
                Text("\(rank)")
                    .font(.system(size: 120, weight: .heavy, design: .rounded))
                    .foregroundStyle(
                        LinearGradient(colors: [Color.Theme.foreground(0.4), Color.Theme.foreground(0.06)],
                                       startPoint: .top, endPoint: .bottom)
                    )
                    .offset(y: 22)
                BookCover(book: book, width: 120, cornerRadius: Radius.sm)
                    .shadow(color: .black.opacity(0.25), radius: 10, y: 8)
            }
            .frame(height: 150, alignment: .bottom)

            VStack(alignment: .leading, spacing: 2) {
                Text(book.title)
                    .appFont(.smMedium)
                    .foregroundStyle(Color.Theme.foreground)
                Text(repo.author(book.authorId)?.name ?? "")
                    .appFont(.xs)
                    .foregroundStyle(Color.Theme.foreground(0.6))
            }
            .lineLimit(1)
            .padding(.leading, 56)
        }
    }
}

/// Large card with cover, synopsis, rating and a Listen button.
private struct FeaturedBookCard: View {
    let book: Book
    @Environment(PlayerStore.self) private var player
    @Environment(\.router) private var router

    var body: some View {
        Group {
            VStack(alignment: .leading, spacing: Spacing.sm) {
                // Cover flanked by laurel branches at its lower corners.
                BookCover(book: book, width: 128, cornerRadius: Radius.md)
                    .shadow(color: .black.opacity(0.4), radius: 16, y: 8)
                    .overlay(alignment: .bottomLeading) {
                        AnimatedLaurel(side: .leading, color: Self.laurelColor, height: 52, delay: 0.2)
                            .offset(x: -26, y: 6)
                    }
                    .overlay(alignment: .bottomTrailing) {
                        AnimatedLaurel(side: .trailing, color: Self.laurelColor, height: 52, delay: 0.2)
                            .offset(x: 26, y: 6)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.top, Spacing.xs)
                    .padding(.bottom, Spacing.xxs)

                Text(book.title).appFont(.lgMedium).foregroundStyle(Color.Theme.foreground)
                Text(book.synopsis)
                    .appFont(.sm)
                    .foregroundStyle(Color.Theme.foreground(0.7))
                    .lineLimit(4)
                    .multilineTextAlignment(.leading)
                HStack(spacing: Spacing.sm) {
                    RatingLabel(rating: book.rating, count: book.ratingCount)
                    Text("·").foregroundStyle(Color.Theme.foreground(0.4))
                    Label(DurationFormat.short(book.durationSeconds), systemImage: "clock")
                        .appFont(.xs).foregroundStyle(Color.Theme.foreground(0.6))
                }
                PrimaryButton("Listen", systemImage: "play.fill") {
                    router?.push(book)
                    player.play(book)
                }
                    .padding(.top, Spacing.xxs)
            }
            .padding(Spacing.md)
            .background {
                // The cover art as a faint texture behind the whole card.
                ZStack {
                    Color.Theme.elevated
                    Image(book.coverImage)
                        .resizable()
                        .scaledToFill()
                        .opacity(0.18)
                        .blur(radius: 2)
                    LinearGradient(colors: [.clear, Color.Theme.elevated.opacity(0.85)], startPoint: .top, endPoint: .bottom)
                }
                .clipShape(RoundedRectangle(cornerRadius: Radius.xl, style: .continuous))
            }
            .overlay(
                RoundedRectangle(cornerRadius: Radius.xl, style: .continuous)
                    .strokeBorder(Color.Theme.border, lineWidth: 0.5)
            )
        }
        .contentShape(RoundedRectangle(cornerRadius: Radius.xl, style: .continuous))
        .onTapGesture { router?.push(book) }
    }

    /// Violet laurel used for the weekly pick (P3).
    static let laurelColor = Color(p3Dark: (0.68, 0.55, 1.0), p3Light: (0.55, 0.38, 0.95))
}

// MARK: - Categories

/// Two-column grid of category chips with a faint art texture behind each name.
private struct CategoryGrid: View {
    let names: [String]
    @Environment(MockRepository.self) private var repo

    /// Crop of the shared art texture per chip, in fractions of the chip size
    /// (a negative width or height mirrors the art).
    private struct Crop {
        let art: String
        let width: CGFloat, height: CGFloat, left: CGFloat, top: CGFloat
        let opacity: Double
    }

    private static let crops: [Crop] = [
        .init(art: "home-category-art-1", width: 1.6396, height: 5.2723, left: -0.5333, top: -0.8108, opacity: 0.2),
        .init(art: "home-category-art-1", width: 1.4833, height: 5.1346, left: 0, top: -0.1731, opacity: 0.4),
        .init(art: "home-category-art-1", width: 1.7722, height: 5.0979, left: -0.1889, top: -1.5402, opacity: 0.2),
        .init(art: "home-category-art-2", width: 1.6396, height: 4.5416, left: -0.5333, top: -2.7339, opacity: 0.2),
        .init(art: "home-category-art-2", width: 1.6146, height: 4.3639, left: 0, top: -1.3255, opacity: 0.2),
        .init(art: "home-category-art-2", width: -1.2137, height: -3.9429, left: 1.0692, top: 3.2692, opacity: 0.2),
    ]

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.sm) {
            HomeSectionHeader(title: "Categories")
            VStack(spacing: 10) {
                ForEach(Array(stride(from: 0, to: names.count, by: 2)), id: \.self) { row in
                    HStack(spacing: 10) {
                        ForEach(row..<min(row + 2, names.count), id: \.self) { index in
                            chip(names[index], crop: Self.crops[index % Self.crops.count])
                        }
                    }
                }
            }
        }
        .padding(.horizontal, Spacing.md)
    }

    @ViewBuilder
    private func chip(_ name: String, crop: Crop) -> some View {
        if let category = repo.categories.first(where: { $0.name == name }) {
            NavigationLink(value: category) { label(name, crop: crop) }.buttonStyle(.pressable)
        } else {
            label(name, crop: crop)
        }
    }

    private func label(_ name: String, crop: Crop) -> some View {
        Text(name)
            .font(.system(size: 14, weight: .medium))
            .foregroundStyle(Color.Theme.foreground(0.9))
            .lineLimit(1)
            .padding(Spacing.md)
            .frame(maxWidth: .infinity, alignment: .leading)
            .frame(height: 52)
            .background {
                GeometryReader { proxy in
                    let w = abs(crop.width) * proxy.size.width
                    let h = abs(crop.height) * proxy.size.height
                    let x = min(crop.left, crop.left + crop.width) * proxy.size.width
                    let y = min(crop.top, crop.top + crop.height) * proxy.size.height
                    // The pattern is much larger than the tile: pin the frame to the
                    // tile size first so the clip uses the tile's bounds.
                    Color.Theme.elevated
                        .overlay(alignment: .topLeading) {
                            Image(crop.art)
                                .resizable()
                                .frame(width: w, height: h)
                                .scaleEffect(x: crop.width < 0 ? -1 : 1, y: crop.height < 0 ? -1 : 1)
                                .offset(x: x, y: y)
                                .opacity(crop.opacity)
                        }
                        .frame(width: proxy.size.width, height: proxy.size.height)
                        .clipShape(RoundedRectangle(cornerRadius: Radius.lg, style: .continuous))
                }
            }
            .overlay {
                RoundedRectangle(cornerRadius: Radius.lg, style: .continuous)
                    .strokeBorder(Color.Theme.border, lineWidth: 0.5)
            }
    }
}

#Preview {
    NavigationStack { HomeView() }
        .environment(MockRepository())
        .environment(PlayerStore())
}


// MARK: - Wrapped entry

/// Entry card for the yearly "Wrapped" story, styled like its first slide.
private struct WrappedBanner: View {
    let books: [Book]
    let action: () -> Void

    @State private var coversShown = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private static let teal = Color(p3Dark: (0.05, 0.47, 0.42), p3Light: (0.05, 0.47, 0.42))
    private static let yellow = Color(p3Dark: (1.0, 0.86, 0.25), p3Light: (1.0, 0.86, 0.25))

    var body: some View {
        Button(action: action) {
            HStack(spacing: Spacing.md) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(String(Calendar.current.component(.year, from: .now)))
                        .font(.system(size: 34, weight: .heavy))
                        .foregroundStyle(Self.yellow)
                    Text("wrapped")
                        .font(.system(size: 22, weight: .light))
                        .foregroundStyle(Self.yellow)
                    Text("A Year of Listening")
                        .appFont(.smMedium)
                        .foregroundStyle(.white)
                        .padding(.top, Spacing.xxs)
                }
                Spacer(minLength: 0)
                // Fanned covers that rise into place one after another.
                ZStack {
                    ForEach(Array(books.enumerated()), id: \.element.id) { index, book in
                        BookCover(book: book, width: 58, cornerRadius: 6)
                            .rotationEffect(.degrees(Double(index - 1) * 10))
                            .offset(x: CGFloat(index - 1) * 26, y: (index == 1 ? -6 : 4) + (coversShown ? 0 : 36))
                            .opacity(coversShown ? 1 : 0)
                            .shadow(color: .black.opacity(0.3), radius: 6, y: 4)
                            .animation(reduceMotion ? nil : .spring(response: 0.6, dampingFraction: 0.75).delay(0.15 + Double(index) * 0.12),
                                       value: coversShown)
                    }
                }
                .frame(width: 130)
                .padding(.trailing, Spacing.xs)
            }
            .padding(Spacing.md)
            .frame(height: 112)
            .background(
                LinearGradient(colors: [Self.teal, Self.teal.opacity(0.82)], startPoint: .topLeading, endPoint: .bottomTrailing),
                in: RoundedRectangle(cornerRadius: Radius.lg, style: .continuous)
            )
        }
        .buttonStyle(.pressable)
        .onAppear { coversShown = true }
        .accessibilityLabel("Open your listening Wrapped")
    }
}
