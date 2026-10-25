import SwiftUI

/// Detail screen of a book series: full-bleed artwork, title, book names, rating,
/// tags and a "Listen" call to action.
struct SeriesDetailView: View {
    let series: Series
    var onSelectBook: (Book) -> Void = { _ in }
    @Environment(\.router) private var router

    @Environment(MockRepository.self) private var repo
    @Environment(PlayerStore.self) private var player
    @State private var isSaved = false

    private var books: [Book] { series.bookIds.compactMap(repo.book) }
    private var averageRating: Double {
        books.isEmpty ? 0 : books.reduce(0) { $0 + $1.rating } / Double(books.count)
    }
    private var ratingCount: Int { books.reduce(0) { $0 + $1.ratingCount } }
    private var topTags: [String] {
        var seen = Set<String>()
        return Array(books.flatMap(\.categoryIds).compactMap { repo.category($0)?.name }
            .filter { seen.insert($0).inserted }.prefix(3))
    }

    /// Dedicated key art and hero image per series. Series without an entry fall back to
    /// their lead cover, blurred, as key art.
    private static let artwork: [String: (background: String, hero: String?)] = [
        "series-lotr": ("lotr-hero-bg", "lotr-hero-ring"),
        "series-dune": ("series-dune-keyart", nil)
    ]

    private var art: (background: String, hero: String?)? { Self.artwork[series.id] }

    /// Full-bleed key art: dedicated art when available, otherwise the lead cover.
    private var keyArtName: String? { art?.background ?? books.first?.coverImage }

    var body: some View {
        VStack(spacing: 0) {
            heroImage
                .frame(height: 209)
                .appear(scale: 0.9, offset: 0, animation: Motion.pop)
            VStack(spacing: Spacing.sm) {
                Text(series.title)
                    .font(.custom("Cinzel", size: 30).weight(.medium))
                    .foregroundStyle(Color.white)
                    .multilineTextAlignment(.center)
                    .lineSpacing(6)
                    .minimumScaleFactor(0.7)
                    .frame(minHeight: 72, alignment: .top)
                    .appear(delay: 0.1)
                Text(books.map(\.title).formatted(.list(type: .and)))
                    .appFont(.sm)
                    .foregroundStyle(Color.white.opacity(0.9))
                    .multilineTextAlignment(.center)
                    .lineLimit(2)
                    .padding(.horizontal, Spacing.xl + Spacing.xxs)
                    .appear(delay: 0.15)
                HStack(spacing: Spacing.xxs) {
                    Image("icon-star-filled").renderingMode(.template).resizable().frame(width: 12, height: 12)
                        .foregroundStyle(Color.white)
                    Text("\(averageRating.formatted(.number.precision(.fractionLength(1)))) (\(ExploreCount.compact(ratingCount)))")
                        .appFont(.xs)
                    Image("icon-chevron-right").renderingMode(.template).resizable().frame(width: 12, height: 12)
                }
                .foregroundStyle(Color.white.opacity(0.9))
                .appear(delay: 0.2)
                Text(topTags.joined(separator: " • "))
                    .appFont(.xs)
                    .foregroundStyle(Color.white.opacity(0.7))
                    .appear(delay: 0.25)
            }
            .padding(.top, Spacing.xs + Spacing.xxs)
            .padding(.horizontal, Spacing.md)
            Spacer(minLength: 0)
            Button {
                if let first = books.first {
                    router?.push(AppRoute.bookDetail(first))
                    player.play(first)
                }
            } label: {
                HStack(spacing: Spacing.xs) {
                    Image("icon-play").renderingMode(.template).resizable().frame(width: 16, height: 16)
                    Text("Listen").appFont(.lgMedium)
                }
                .foregroundStyle(Color.black)
                .padding(.horizontal, Spacing.lg)
                .frame(height: 48)
                .background(Color(hex: 0xF3F3F3), in: Capsule())
            }
            .buttonStyle(.pressable)
            .padding(.bottom, Spacing.lg + Spacing.md)
            .appear(delay: 0.35)
        }
        .padding(.top, Spacing.md)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background { backdrop.ignoresSafeArea() }
        .navigationBarTitleDisplayMode(.inline)
        .toolbarColorScheme(.dark, for: .navigationBar)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                ToolbarIconButton(systemImage: isSaved ? "heart.fill" : "heart") {
                    withAnimation(Motion.pop) { isSaved.toggle() }
                }
                .sensoryFeedback(.impact(flexibility: .soft), trigger: isSaved)
            }
            ToolbarItem(placement: .topBarTrailing) {
                ShareLink(item: series.title) { KitIcon("square.and.arrow.up", size: 20) }
            }
        }
    }

    // MARK: Artwork

    @ViewBuilder
    private var heroImage: some View {
        if let hero = art?.hero {
            Image(hero).resizable().scaledToFit()
        } else {
            Color.clear
        }
    }

    private var backdrop: some View {
        GeometryReader { proxy in
            ZStack(alignment: .top) {
                Color.black
                if let name = keyArtName {
                    if art?.hero != nil {
                        // Tall portrait art: pin to the top at its natural proportions.
                        Image(name)
                            .resizable()
                            .scaledToFill()
                            .frame(width: proxy.size.width, height: proxy.size.width * 793 / 401, alignment: .top)
                            .clipped()
                    } else {
                        // Covers and square art: fill the whole screen, centered on the subject.
                        Image(name)
                            .resizable()
                            .scaledToFill()
                            .frame(width: proxy.size.width, height: proxy.size.height)
                            .clipped()
                    }
                }
                LinearGradient(
                    stops: [
                        .init(color: .black.opacity(0.35), location: 0),
                        .init(color: .black.opacity(0.25), location: 0.5),
                        .init(color: .black, location: 0.95)
                    ],
                    startPoint: .top, endPoint: .bottom
                )
            }
        }
        .accessibilityHidden(true)
    }
}

#Preview {
    let repo = MockRepository()
    NavigationStack {
        if let series = repo.series.first { SeriesDetailView(series: series) }
    }
    .environment(repo)
    .environment(PlayerStore())
}
