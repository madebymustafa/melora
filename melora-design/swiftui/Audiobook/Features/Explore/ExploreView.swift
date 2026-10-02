import SwiftUI

/// Explore tab: category landing page plus full-screen search with scopes,
/// filter and sort. Place inside a `NavigationStack` (typically the search tab).
struct ExploreView: View {
    @Environment(\.router) private var router
    var onSelectBook: (Book) -> Void = { _ in }
    var onSelectAuthor: (Author) -> Void = { _ in }
    var onSelectNarrator: (Narrator) -> Void = { _ in }
    var onSelectSeries: (Series) -> Void = { _ in }

    @Environment(MockRepository.self) private var repo
    @State private var query = ""
    @State private var isSearching = false
    @State private var scope: ExploreScope = .books
    @State private var filter = ExploreFilter()
    @State private var sort: ExploreSort = .popular

    private var showsResults: Bool { isSearching || !query.isEmpty }

    var body: some View {
        ZStack {
            Color.Theme.background.ignoresSafeArea()
            if showsResults {
                ExploreResultsView(
                    query: query, scope: scope, filter: $filter, sort: $sort,
                    onSelectBook: onSelectBook, onSelectAuthor: onSelectAuthor,
                    onSelectNarrator: onSelectNarrator, onSelectSeries: onSelectSeries,
                    onBrowse: {
                        query = ""
                        isSearching = false
                        scope = .books
                        filter = ExploreFilter()
                    }
                )
                .id(scope)
                .transition(.opacity)
            } else {
                landing
                    .transition(.opacity)
            }
        }
        .animation(.smooth(duration: 0.3), value: showsResults)
        .animation(.smooth(duration: 0.3), value: scope)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar { navigationItems }
        .searchable(text: $query, isPresented: $isSearching,
                    placement: .navigationBarDrawer(displayMode: .always), prompt: "Search")
        .searchScopes($scope) {
            ForEach(ExploreScope.allCases) { scope in
                Text(scope.title).tag(scope)
            }
        }
        .sensoryFeedback(.selection, trigger: scope)
        .navigationDestination(for: Category.self) { category in
            CategoryDetailView(category: category, onSelectBook: onSelectBook)
        }
    }

    // MARK: Navigation

    @ToolbarContentBuilder
    private var navigationItems: some ToolbarContent {
        ToolbarItem(placement: .topBarLeading) {
            Text("Explore")
                .appFont(.xlSemibold)
                .foregroundStyle(Color.Theme.foreground)
                .fixedSize()
        }
        .sharedBackgroundVisibility(.hidden)
        ToolbarItemGroup(placement: .topBarTrailing) {
            ToolbarIconButton(systemImage: "envelope") {}
                .accessibilityLabel("Messages")
            ToolbarIconButton(systemImage: "bell") {}
                .accessibilityLabel("Notifications")
                .overlay(alignment: .topTrailing) {
                    Circle().fill(Color.Theme.destructive).frame(width: 4, height: 4)
                        .offset(x: -2, y: 4)
                        .allowsHitTesting(false)
                }
        }
    }

    // MARK: Landing

    private var landing: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Spacing.lg) {
                VStack(alignment: .leading, spacing: Spacing.sm) {
                    Text("CATEGORIES")
                        .appFont(.smMedium)
                        .foregroundStyle(Color.Theme.foreground(0.6))
                    LazyVGrid(columns: [GridItem(.flexible(), spacing: 10), GridItem(.flexible(), spacing: 10)], spacing: Spacing.sm) {
                        ForEach(Array(repo.categories.enumerated()), id: \.element.id) { index, category in
                            NavigationLink(value: category) {
                                CategoryChip(category: category, index: index)
                            }
                            .buttonStyle(.pressable)
                            .appear(delay: min(Double(index) * 0.04, 0.4))
                        }
                    }
                }

                if let shelf = repo.shelves.first {
                    VStack(alignment: .leading, spacing: Spacing.sm) {
                        SectionHeader(title: "Just for You", action: {})
                        ScrollView(.horizontal) {
                            LazyHStack(spacing: Spacing.md) {
                                ForEach(repo.books(in: shelf)) { book in
                                    Button { onSelectBook(book); router?.push(book) } label: {
                                        VStack(alignment: .leading, spacing: Spacing.xs) {
                                            BookCover(book: book, width: 158, cornerRadius: Radius.sm)
                                            VStack(alignment: .leading, spacing: Spacing.xxs) {
                                                Text(book.title)
                                                    .appFont(.smMedium)
                                                    .foregroundStyle(Color.Theme.foreground)
                                                    .lineLimit(1)
                                                Text(repo.author(book.authorId)?.name ?? "")
                                                    .appFont(.xs)
                                                    .foregroundStyle(Color.Theme.foreground(0.6))
                                                    .lineLimit(1)
                                            }
                                        }
                                        .frame(width: 158, alignment: .leading)
                                    }
                                    .buttonStyle(.pressable)
                                }
                            }
                            .scrollTargetLayout()
                        }
                        .scrollIndicators(.hidden)
                        .scrollTargetBehavior(.viewAligned)
                        .padding(.horizontal, -Spacing.md)
                        .contentMargins(.horizontal, Spacing.md, for: .scrollContent)
                    }
                    .appear(delay: 0.4)
                }
            }
            .padding(.horizontal, Spacing.md)
            .padding(.vertical, Spacing.sm)
        }
    }
}

/// Category tile: elevated card with a decorative pattern showing through at low opacity.
private struct CategoryChip: View {
    let category: Category
    let index: Int

    /// Placement of the pattern image inside a chip, in fractions of the chip size.
    /// Negative width/height values mirror the image, as in the design file.
    private struct Pattern {
        let image: String
        let opacity: Double
        let w: CGFloat, h: CGFloat, left: CGFloat, top: CGFloat
    }

    private static let patterns: [Pattern] = [
        Pattern(image: "category-pattern-a", opacity: 0.2, w: 1.6396, h: 5.2723, left: -0.5333, top: -0.8108),
        Pattern(image: "category-pattern-a", opacity: 0.4, w: 1.4833, h: 5.1346, left: 0, top: -0.1731),
        Pattern(image: "category-pattern-a", opacity: 0.2, w: 1.7722, h: 5.0979, left: -0.1889, top: -1.5402),
        Pattern(image: "category-pattern-b", opacity: 0.2, w: 1.6396, h: 4.5416, left: -0.5333, top: -2.7339),
        Pattern(image: "category-pattern-b", opacity: 0.2, w: 1.6146, h: 4.3639, left: 0, top: -1.3255),
        Pattern(image: "category-pattern-b", opacity: 0.2, w: -1.2137, h: -3.9429, left: 1.0692, top: 3.2692),
        Pattern(image: "category-pattern-b", opacity: 0.2, w: 1.6146, h: 4.3639, left: -0.2849, top: -2.4019),
        Pattern(image: "category-pattern-b", opacity: 0.2, w: -1.2137, h: -3.9429, left: 1.1512, top: 2.47),
        Pattern(image: "category-pattern-b", opacity: 0.2, w: 1.6146, h: 4.3639, left: -0.607, top: -1.087),
        Pattern(image: "category-pattern-b", opacity: 0.2, w: -1.2137, h: -3.9429, left: 1.2013, top: 1.4674),
    ]

    private var pattern: Pattern { Self.patterns[index % Self.patterns.count] }

    var body: some View {
        Text(category.name)
            .appFont(.baseMedium)
            .foregroundStyle(Color.Theme.foreground(0.9))
            .lineLimit(1)
            .minimumScaleFactor(0.85)
            .padding(Spacing.md)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background {
                GeometryReader { proxy in
                    let p = pattern
                    let width = abs(p.w) * proxy.size.width
                    let height = abs(p.h) * proxy.size.height
                    let x = (p.w < 0 ? p.left + p.w : p.left) * proxy.size.width
                    let y = (p.h < 0 ? p.top + p.h : p.top) * proxy.size.height
                    Image(p.image)
                        .resizable()
                        .scaleEffect(x: p.w < 0 ? -1 : 1, y: p.h < 0 ? -1 : 1)
                        .frame(width: width, height: height)
                        .offset(x: x, y: y)
                        .opacity(p.opacity)
                        .frame(width: proxy.size.width, height: proxy.size.height, alignment: .topLeading)
                        .clipShape(RoundedRectangle(cornerRadius: Radius.lg, style: .continuous))
                }
            }
            .glassEffect(.regular.tint(category.accent.opacity(0.22)).interactive(),
                         in: RoundedRectangle(cornerRadius: Radius.lg, style: .continuous))
    }
}

#Preview {
    NavigationStack { ExploreView() }
        .environment(MockRepository())
        .environment(PlayerStore())
}
