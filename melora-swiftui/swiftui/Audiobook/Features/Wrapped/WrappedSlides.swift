import SwiftUI

/// Renders one Wrapped slide on its flat color.
struct WrappedSlideView: View {
    let slide: WrappedSlide
    let stats: WrappedStats
    /// Safe-area insets to keep the content clear of; the color fills them.
    var insets = EdgeInsets()

    var body: some View {
        let palette = slide.palette
        Group {
            switch slide {
            case .intro: IntroSlide(stats: stats, palette: palette)
            case .topShelf: TopShelfSlide(stats: stats, palette: palette)
            case .authors: AuthorsSlide(stats: stats, palette: palette)
            case .genres: GenresSlide(stats: stats, palette: palette)
            case .narrators: NarratorsSlide(stats: stats, palette: palette)
            case .badges: BadgesSlide(stats: stats, palette: palette)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        // Content stays inside the safe area; the color runs edge to edge. The
        // insets are applied here (not with ignoresSafeArea) so the color stays
        // full screen while the slide is turned by the cube transition.
        .padding(insets)
        .background(palette.background)
    }
}

/// Shared layout: content area below the header with a footer pinned to the bottom.
private struct SlideFrame<Content: View, Footer: View>: View {
    @ViewBuilder let content: Content
    @ViewBuilder let footer: Footer

    var body: some View {
        VStack(spacing: 0) {
            content
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
            footer
                .padding(.horizontal, Spacing.lg)
                .padding(.bottom, Spacing.md)
        }
        .padding(.top, 70)
    }
}

// MARK: - 1 · Intro

private struct IntroSlide: View {
    let stats: WrappedStats
    let palette: WrappedSlide.Palette

    var body: some View {
        SlideFrame {
            VStack(alignment: .leading, spacing: Spacing.xs) {
                Text(String(stats.year))
                    .font(.system(size: 88, weight: .heavy))
                    .foregroundStyle(palette.accent)
                    .appear(delay: 0.05)
                Text("wrapped")
                    .font(.system(size: 56, weight: .light))
                    .foregroundStyle(palette.accent)
                    .overlay(alignment: .bottom) {
                        WrappedWave()
                            .stroke(Color(hex: 0xF9A8D4), lineWidth: 2)
                            .frame(height: 6)
                            .offset(y: 4)
                    }
                    .appear(delay: 0.12)
                    .padding(.bottom, Spacing.sm)
                Text("A Year of Listening")
                    .appFont(.title2)
                    .foregroundStyle(palette.ink)
                    .appear(delay: 0.2)
                Text("From epic adventures to timeless classics, here\u{2019}s your \(String(stats.year)) listening journey.")
                    .font(.system(size: 18))
                    .foregroundStyle(palette.ink.opacity(0.95))
                    .appear(delay: 0.28)
            }
            .padding(.horizontal, Spacing.lg)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
            .padding(.top, 130)
        } footer: {
            EmptyView()
        }
    }
}

// MARK: - 2 · Top shelf

private struct TopShelfSlide: View {
    let stats: WrappedStats
    let palette: WrappedSlide.Palette

    private let columns = Array(repeating: GridItem(.flexible(), spacing: 8), count: 3)

    var body: some View {
        SlideFrame {
            VStack(alignment: .leading, spacing: Spacing.md) {
                LazyVGrid(columns: columns, spacing: 8) {
                    ForEach(Array(WrappedContent.covers.enumerated()), id: \.offset) { index, cover in
                        // Fixed 0.73 frame first, image fills and is clipped inside it (no overlap).
                        Color.clear
                            .aspectRatio(0.73, contentMode: .fit)
                            .overlay { Image(cover).resizable().scaledToFill() }
                            .clipShape(RoundedRectangle(cornerRadius: 6, style: .continuous))
                            .shadow(color: .black.opacity(0.12), radius: 4, y: 2)
                            .appear(delay: 0.05 + Double(index) * Motion.stagger, scale: 0.92)
                    }
                }
                VStack(alignment: .leading, spacing: Spacing.xs) {
                    Text("Russian Classics Addict")
                        .font(.system(size: 20, weight: .bold))
                        .foregroundStyle(palette.ink)
                    Text("You completed \(stats.completedCount) Russian novels this year. Heavy, deep, unforgettable.")
                        .font(.system(size: 18))
                        .foregroundStyle(palette.ink.opacity(0.85))
                }
                .appear(delay: 0.4)
            }
            .padding(.horizontal, Spacing.lg + Spacing.xs)
            .frame(maxHeight: .infinity, alignment: .center)
            .padding(.bottom, 40)
        } footer: {
            WrappedShareButton(text: stats.shareText)
        }
    }
}

// MARK: - 3 · Authors

private struct AuthorsSlide: View {
    let stats: WrappedStats
    let palette: WrappedSlide.Palette

    private let columns = Array(repeating: GridItem(.flexible(), spacing: 12), count: 3)

    var body: some View {
        SlideFrame {
            VStack(spacing: Spacing.md + Spacing.xxs) {
                WrappedLaurelTitle(title: "Top Authors", ink: palette.ink)
                    .padding(.top, 40)
                VStack(spacing: Spacing.xs) {
                    Image(WrappedContent.topAuthor.image)
                        .resizable().scaledToFill()
                        .frame(width: 112, height: 112)
                        .clipShape(Circle())
                        .overlay { Circle().strokeBorder(palette.ink, lineWidth: 2) }
                        .overlay(alignment: .topTrailing) {
                            WrappedRankSeal(rank: 1, fill: palette.accent, ink: .black.opacity(0.8), size: 44)
                                .offset(x: 10, y: -8)
                        }
                    Text(WrappedContent.topAuthor.name)
                        .font(.system(size: 20, weight: .bold))
                        .foregroundStyle(palette.ink)
                        .multilineTextAlignment(.center)
                        .frame(width: 130)
                }
                .appear(delay: 0.1, scale: 0.92)
                .padding(.top, Spacing.xs)

                LazyVGrid(columns: columns, spacing: 14) {
                    ForEach(Array(WrappedContent.authors.enumerated()), id: \.element.id) { index, author in
                        VStack(spacing: Spacing.xs) {
                            Image(author.image)
                                .resizable().scaledToFill()
                                .frame(width: 64, height: 64)
                                .clipShape(Circle())
                                .overlay { Circle().strokeBorder(palette.ink, lineWidth: 1.5) }
                                .overlay(alignment: .bottom) {
                                    WrappedRankSeal(rank: index + 2, fill: palette.accent, ink: .black.opacity(0.8), size: 24)
                                        .offset(y: 8)
                                }
                            Text(author.name)
                                .font(.system(size: 11, weight: .regular))
                                .foregroundStyle(Color(hex: 0x7C2D12))
                                .multilineTextAlignment(.center)
                                .lineLimit(2)
                                .padding(.top, Spacing.xxs)
                        }
                        .appear(delay: 0.25 + Double(index) * Motion.stagger)
                    }
                }
                .padding(.horizontal, Spacing.md)
                .padding(.vertical, Spacing.lg)
                .background(palette.surface, in: RoundedRectangle(cornerRadius: 24, style: .continuous))
                .padding(.horizontal, Spacing.md)
            }
        } footer: {
            WrappedShareButton(text: stats.shareText)
        }
    }
}

// MARK: - 4 · Genres

private struct GenresSlide: View {
    let stats: WrappedStats
    let palette: WrappedSlide.Palette

    var body: some View {
        SlideFrame {
            VStack(spacing: Spacing.xl) {
                WrappedLaurelTitle(title: "Top Genres", ink: palette.ink).padding(.top, 40)
                WrappedRankedList(rows: WrappedContent.genres, palette: palette)
                    .padding(.horizontal, Spacing.lg)
                    .padding(.top, Spacing.md)
            }
        } footer: {
            WrappedShareButton(text: stats.shareText)
        }
    }
}

// MARK: - 5 · Narrators

private struct NarratorsSlide: View {
    let stats: WrappedStats
    let palette: WrappedSlide.Palette

    var body: some View {
        SlideFrame {
            VStack(spacing: Spacing.xl) {
                WrappedLaurelTitle(title: "Top Narrators", ink: palette.ink).padding(.top, 40)
                WrappedRankedList(rows: WrappedContent.narrators, palette: palette)
                    .padding(.horizontal, Spacing.lg)
                    .padding(.top, Spacing.md)
            }
        } footer: {
            WrappedShareButton(text: stats.shareText)
        }
    }
}

// MARK: - 6 · Badges

private struct BadgesSlide: View {
    let stats: WrappedStats
    let palette: WrappedSlide.Palette

    private var rows: [[WrappedContent.Badge]] {
        let all = WrappedContent.badges
        return [Array(all[0..<2]), Array(all[2..<4]), Array(all[4...])]
    }

    var body: some View {
        SlideFrame {
            VStack(spacing: Spacing.lg) {
                WrappedLaurelTitle(title: "Badges Unlocked", ink: palette.ink).padding(.top, 40)
                VStack(spacing: Spacing.md) {
                    ForEach(Array(rows.enumerated()), id: \.offset) { rowIndex, row in
                        HStack(spacing: Spacing.xl + Spacing.md) {
                            ForEach(Array(row.enumerated()), id: \.element.id) { index, badge in
                                VStack(spacing: Spacing.xxs) {
                                    Image(badge.image).resizable().scaledToFit()
                                        .frame(width: 88, height: 88)
                                    Text(badge.name)
                                        .font(.system(size: 11, weight: .medium))
                                        .foregroundStyle(Color.white)
                                        .padding(.horizontal, Spacing.xs).padding(.vertical, 2)
                                        .background(Color(hex: 0xE9B79F), in: Capsule())
                                }
                                .appear(delay: 0.1 + Double(rowIndex * 2 + index) * Motion.stagger, scale: 0.85)
                            }
                        }
                    }
                }
                .padding(.top, Spacing.lg)
            }
        } footer: {
            WrappedShareButton(text: stats.shareText)
        }
    }
}

/// A horizontal wavy line used as a decorative underline.
struct WrappedWave: Shape {
    var wavelength: CGFloat = 8

    nonisolated func path(in rect: CGRect) -> Path {
        var path = Path()
        let mid = rect.midY, amp = rect.height / 2
        path.move(to: CGPoint(x: rect.minX, y: mid))
        var x = rect.minX
        while x < rect.maxX {
            path.addQuadCurve(to: CGPoint(x: min(x + wavelength, rect.maxX), y: mid),
                              control: CGPoint(x: x + wavelength / 2, y: mid + (Int((x - rect.minX) / wavelength) % 2 == 0 ? -amp : amp) * 2))
            x += wavelength
        }
        return path
    }
}
