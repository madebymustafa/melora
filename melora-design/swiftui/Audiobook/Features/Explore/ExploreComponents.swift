import SwiftUI

/// Compact count formatting used in search rows ("24.1k", "9k").
enum ExploreCount {
    static func compact(_ value: Int) -> String {
        guard value >= 1000 else { return "\(value)" }
        let thousands = (Double(value) / 100).rounded() / 10
        let text = thousands.truncatingRemainder(dividingBy: 1) == 0
            ? String(Int(thousands)) : String(format: "%.1f", thousands)
        return text + "k"
    }
}

/// Filter and sort controls shown above the results list.
struct ExploreToolbar: View {
    var onFilter: () -> Void
    var onSort: () -> Void

    var body: some View {
        HStack {
            Button(action: onFilter) {
                HStack(spacing: Spacing.xs) {
                    Image("icon-filter").renderingMode(.template).resizable().frame(width: 16, height: 16)
                    Text("Filter").appFont(.smMedium)
                }
                .foregroundStyle(Color.Theme.foreground(0.9))
            }
            Spacer()
            Button(action: onSort) {
                Image("icon-sort").renderingMode(.template).resizable().frame(width: 16, height: 16)
                    .foregroundStyle(Color.Theme.foreground(0.9))
            }
            .accessibilityLabel("Sort")
        }
        .buttonStyle(.pressable)
        .frame(height: 16)
    }
}

/// Small vertical "more" glyph at the trailing end of a result title.
struct ExploreMoreIcon: View {
    var size: CGFloat = 12

    var body: some View {
        Image("icon-ellipsis-vertical")
            .renderingMode(.template)
            .resizable()
            .frame(width: size, height: size)
            .foregroundStyle(Color.Theme.foreground(0.9))
    }
}

/// Result row chrome: leading visual, content column and a hairline divider
/// that starts at the content edge.
struct ExploreRow<Leading: View, Content: View>: View {
    var spacing: CGFloat = Spacing.xxs
    var showsDivider = true
    @ViewBuilder var leading: Leading
    @ViewBuilder var content: Content

    var body: some View {
        HStack(spacing: Spacing.md) {
            leading
            VStack(alignment: .leading, spacing: spacing) { content }
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(.vertical, Spacing.sm)
        .contentShape(Rectangle())
        .overlay(alignment: .bottom) {
            if showsDivider {
                Rectangle()
                    .fill(Color.Theme.border)
                    .frame(height: 0.5)
                    .padding(.leading, 80)
            }
        }
    }
}

/// Title line with the trailing more icon.
struct ExploreTitleLine<Title: View>: View {
    var iconSize: CGFloat = 12
    @ViewBuilder var title: Title

    var body: some View {
        HStack(spacing: Spacing.md) {
            title.frame(maxWidth: .infinity, alignment: .leading)
            ExploreMoreIcon(size: iconSize)
        }
    }
}

/// Fades and scales list items as they scroll in and out.
extension View {
    func exploreScrollFade() -> some View {
        scrollTransition { content, phase in
            content
                .opacity(phase.isIdentity ? 1 : 0.35)
                .scaleEffect(phase.isIdentity ? 1 : 0.96)
        }
    }
}

/// Capsule button used in the empty state and sheets.
struct ExplorePillButton: View {
    let title: LocalizedStringKey
    var height: CGFloat = 40
    var fillsWidth = false
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .appFont(.baseMedium)
                .foregroundStyle(Color.Theme.primaryForeground)
                .padding(.horizontal, Spacing.lg)
                .frame(maxWidth: fillsWidth ? .infinity : nil)
                .frame(height: height)
                .background(Color.Theme.primary, in: Capsule())
        }
        .buttonStyle(.pressable)
    }
}

/// Stacked placeholder cards shown when a search finds nothing.
struct ExploreEmptyIllustration: View {
    /// Asset name of a template icon drawn on the front card instead of the dashed placeholder.
    var frontIcon: String? = nil

    private struct Card {
        let x: CGFloat, y: CGFloat, w: CGFloat, h: CGFloat
        let icon: CGFloat, iconX: CGFloat, iconY: CGFloat
        let barX: CGFloat, barY: CGFloat, barH: CGFloat, bar1: CGFloat, bar2: CGFloat
        let isFront: Bool
        let opacity: Double
    }

    private let cards: [Card] = [
        Card(x: 100.5, y: -5.5, w: 140.9, h: 47.7, icon: 19.9, iconX: 11.6, iconY: 13.1,
             barX: 40.9, barY: 14.8, barH: 5.7, bar1: 46.6, bar2: 80.6, isFront: false, opacity: 0.45),
        Card(x: 85.6, y: 17.7, w: 170.7, h: 57.8, icon: 20.1, iconX: 15.8, iconY: 16.4,
             barX: 49.5, barY: 17.9, barH: 6.9, bar1: 56.4, bar2: 97.7, isFront: false, opacity: 1),
        Card(x: 85.6, y: 92, w: 170.7, h: 57.8, icon: 20.1, iconX: 18.8, iconY: 18,
             barX: 49.5, barY: 17.9, barH: 6.9, bar1: 56.4, bar2: 97.7, isFront: false, opacity: 1),
        Card(x: 66.5, y: 48.3, w: 208.9, h: 70.7, icon: 21.3, iconX: 24.4, iconY: 24.7,
             barX: 66, barY: 21.9, barH: 8.4, bar1: 69, bar2: 119.5, isFront: true, opacity: 1),
    ]

    var body: some View {
        ZStack(alignment: .topLeading) {
            ForEach(cards.indices, id: \.self) { index in
                card(cards[index])
            }
        }
        .frame(width: 342, height: 149, alignment: .topLeading)
    }

    private func card(_ card: Card) -> some View {
        let radius = card.h * 0.3
        let bars = VStack(alignment: .leading, spacing: card.barH * 1.2) {
            Capsule().fill(Color.Theme.foreground(0.12)).frame(width: card.bar1, height: card.barH)
            Capsule().fill(Color.Theme.foreground(0.08)).frame(width: card.bar2, height: card.barH)
        }
        return ZStack(alignment: .topLeading) {
            RoundedRectangle(cornerRadius: radius, style: .continuous)
                .fill(card.isFront ? Color.Theme.background : Color.Theme.elevated)
                .overlay {
                    RoundedRectangle(cornerRadius: radius, style: .continuous)
                        .strokeBorder(Color.Theme.border, lineWidth: 0.5)
                }
            if card.isFront, let frontIcon {
                Image(frontIcon).renderingMode(.template).resizable()
                    .frame(width: card.icon, height: card.icon)
                    .foregroundStyle(Color.Theme.foreground(0.5))
                    .offset(x: card.iconX, y: card.iconY)
            } else {
                RoundedRectangle(cornerRadius: 4, style: .continuous)
                    .strokeBorder(Color.Theme.foreground(0.35), style: StrokeStyle(lineWidth: 1.5, dash: [3, 3]))
                    .frame(width: card.icon * 0.85, height: card.icon * 0.85)
                    .offset(x: card.iconX, y: card.iconY)
            }
            bars.offset(x: card.barX, y: card.barY)
        }
        .frame(width: card.w, height: card.h)
        .opacity(card.opacity)
        .offset(x: card.x, y: card.y)
    }
}

/// 100 pt native progress bar used under in-progress book rows.
struct ExploreProgressBar: View {
    let fraction: Double

    var body: some View {
        ProgressView(value: min(max(fraction, 0), 1))
            .tint(Color.Theme.primary)
            .frame(width: 100)
    }
}

/// Solid verified seal with the check cut out, as drawn for authors and narrators.
struct PersonVerifiedBadge: View {
    var size: CGFloat = 18

    var body: some View {
        Image("icon-badge-check").renderingMode(.template).resizable()
            .frame(width: size, height: size)
            .foregroundStyle(Color.Theme.foreground)
            .overlay {
                Image("icon-check").renderingMode(.template).resizable()
                    .frame(width: size * 0.5, height: size * 0.5)
                    .foregroundStyle(Color.Theme.background)
            }
            .accessibilityLabel("Verified")
    }
}
