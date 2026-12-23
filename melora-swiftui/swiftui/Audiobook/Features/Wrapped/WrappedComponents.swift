import SwiftUI

// MARK: - Slide palette

/// Flat color and identity of each Wrapped slide, in playback order.
enum WrappedSlide: Int, CaseIterable {
    case intro, topShelf, authors, genres, narrators, badges

    struct Palette {
        let background: Color
        let ink: Color
        let accent: Color
        let surface: Color
    }

    var palette: Palette {
        switch self {
        case .intro:
            Palette(background: Color(hex: 0x0F766E), ink: .white, accent: Color(hex: 0xFACC15), surface: .white.opacity(0.14))
        case .topShelf:
            Palette(background: Color(hex: 0xFEF3C7), ink: Color(hex: 0x7C2D12), accent: Color(hex: 0xB45309), surface: Color(hex: 0x7C2D12).opacity(0.08))
        case .authors:
            Palette(background: Color(hex: 0xD8B4FE), ink: Color(hex: 0x581C87), accent: Color(hex: 0xFACC15), surface: Color(hex: 0xFDE68A))
        case .genres:
            Palette(background: Color(hex: 0x4C1D95), ink: .white, accent: Color(hex: 0xE879F9), surface: .white.opacity(0.12))
        case .narrators:
            Palette(background: Color(hex: 0x047857), ink: .white, accent: Color(hex: 0xFBBF24), surface: .white.opacity(0.12))
        case .badges:
            Palette(background: Color(hex: 0xFFEDD5), ink: Color(hex: 0x7C2D12), accent: Color(hex: 0xEA580C), surface: Color(hex: 0x7C2D12).opacity(0.08))
        }
    }
}

// MARK: - Content

/// Copy and artwork shown on the Wrapped slides.
enum WrappedContent {
    struct Ranked: Identifiable {
        let id = UUID()
        let name: String
        let detail: String
    }

    struct Author: Identifiable {
        let id = UUID()
        let name: String
        let image: String
    }

    struct Badge: Identifiable {
        let id = UUID()
        let name: String
        let image: String
    }

    static let covers = [
        "wrapped-cover-oblomov", "wrapped-cover-war-and-peace", "wrapped-cover-diary-of-a-madman",
        "wrapped-cover-crime-and-punishment", "wrapped-cover-war-and-peace-audio", "wrapped-cover-notes-from-underground"
    ]

    static let topAuthor = Author(name: "Fyodor Dostoevsky", image: "wrapped-author-dostoevsky")

    static let authors = [
        Author(name: "Yuval Noah Harari", image: "wrapped-author-harari"),
        Author(name: "Frank Herbert", image: "wrapped-author-herbert"),
        Author(name: "George Orwell", image: "wrapped-author-orwell"),
        Author(name: "Ivan Goncharov", image: "wrapped-author-goncharov"),
        Author(name: "J.R.R. Tolkien", image: "wrapped-author-tolkien"),
        Author(name: "Leo Tolstoy", image: "wrapped-author-tolstoy")
    ]

    static let genres = [
        Ranked(name: "Fantasy", detail: "184 hours"), Ranked(name: "Classics", detail: "49 hours"),
        Ranked(name: "Sci-Fi", detail: "30 hours"), Ranked(name: "Non-Fiction", detail: "18 hours"),
        Ranked(name: "Philosophy", detail: "16 hours"), Ranked(name: "Adventure", detail: "2 hours")
    ]

    static let narrators = [
        Ranked(name: "Marisol Quinn", detail: "8 Book"), Ranked(name: "Theo Harlan", detail: "5 Book"),
        Ranked(name: "Priya Desai", detail: "3 Book"), Ranked(name: "Gideon Ashford", detail: "3 Book"),
        Ranked(name: "Lena Okafor", detail: "2 Book"), Ranked(name: "AI Voice \u{2013} Nova", detail: "1 Book")
    ]

    static let badges = [
        Badge(name: "Page Turner", image: "badge-page-turner"), Badge(name: "Classics", image: "badge-classics"),
        Badge(name: "Russian Classics", image: "badge-russian-classics"), Badge(name: "The Historian", image: "badge-the-historian"),
        Badge(name: "100 Club", image: "badge-100-club")
    ]
}

// MARK: - Shared pieces

/// Title flanked by laurel branches.
struct WrappedLaurelTitle: View {
    let title: String
    let ink: Color
    var font: Font = .system(size: 20, weight: .semibold)

    var body: some View {
        HStack(spacing: 0) {
            Image("wrapped-laurel").renderingMode(.template).resizable().scaledToFit()
                .frame(width: 28.7, height: 51.3)
            Spacer(minLength: Spacing.sm)
            Text(title).font(font).foregroundStyle(ink)
            Spacer(minLength: Spacing.sm)
            Image("wrapped-laurel").renderingMode(.template).resizable().scaledToFit()
                .frame(width: 28.7, height: 51.3)
                .scaleEffect(x: -1)
        }
        .foregroundStyle(ink)
        .padding(.horizontal, 46)
        .accessibilityElement(children: .combine)
        .accessibilityLabel(title)
        .accessibilityAddTraits(.isHeader)
    }
}

/// Scalloped rank seal such as "#1".
struct WrappedRankSeal: View {
    let rank: Int
    let fill: Color
    let ink: Color
    var size: CGFloat = 28

    var body: some View {
        Image("wrapped-seal").renderingMode(.template).resizable()
            .foregroundStyle(fill)
            .frame(width: size, height: size)
            .overlay {
                Text("#\(rank)")
                    .font(.system(size: size * 0.4, weight: .semibold))
                    .foregroundStyle(ink)
            }
    }
}

/// White capsule share button that sends the Wrapped summary.
struct WrappedShareButton: View {
    let text: String

    var body: some View {
        ShareLink(item: text) {
            HStack(spacing: Spacing.xs) {
                KitIcon("square.and.arrow.up", size: 16)
                Text("Share").appFont(.smMedium)
            }
            .foregroundStyle(Color.black)
            .frame(maxWidth: .infinity)
            .frame(height: 40)
            .background(Color.white, in: Capsule())
        }
        .buttonStyle(.pressable)
    }
}

/// Ranked rows with dividers, used by genres and narrators.
struct WrappedRankedList: View {
    let rows: [WrappedContent.Ranked]
    let palette: WrappedSlide.Palette

    var body: some View {
        VStack(spacing: 0) {
            ForEach(Array(rows.enumerated()), id: \.element.id) { index, row in
                HStack(spacing: Spacing.sm) {
                    WrappedRankSeal(rank: index + 1, fill: palette.accent, ink: .black.opacity(0.8), size: 32)
                    VStack(alignment: .leading, spacing: Spacing.xxs) {
                        Text(row.name).appFont(.baseMedium).foregroundStyle(palette.ink)
                        Text(row.detail).appFont(.xs).foregroundStyle(palette.ink.opacity(0.6))
                    }
                    Spacer(minLength: 0)
                }
                .padding(.vertical, Spacing.sm)
                .overlay(alignment: .bottom) {
                    if index < rows.count - 1 {
                        Rectangle().fill(palette.ink.opacity(0.18)).frame(height: 0.5).padding(.leading, 44)
                    }
                }
                .appear(delay: 0.1 + Double(index) * Motion.stagger)
            }
        }
    }
}
