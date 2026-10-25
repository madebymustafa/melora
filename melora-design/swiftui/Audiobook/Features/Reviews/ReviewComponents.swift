import SwiftUI

// MARK: - Shared building blocks for the review screens

/// Interactive 1–5 star input. Tap or drag across the stars to set a score;
/// each newly selected star bounces and fires a selection haptic.
struct StarRatingInput: View {
    @Binding var rating: Int
    var size: CGFloat = 40
    var spacing: CGFloat = 12
    var filledColor: Color = Color.Theme.warning
    var emptyColor: Color = Color.Theme.foreground(0.25)

    @State private var popped: Int?

    var body: some View {
        HStack(spacing: spacing) {
            ForEach(1...5, id: \.self) { index in
                Image(index <= rating ? "icon-star-filled" : "icon-star")
                    .renderingMode(.template)
                    .resizable()
                    .scaledToFit()
                    .frame(width: size * 0.6, height: size * 0.6)
                    .foregroundStyle(index <= rating ? filledColor : emptyColor)
                    .frame(width: size, height: size)
                    .scaleEffect(popped == index ? 1.4 : 1)
                    .rotationEffect(.degrees(popped == index ? -14 : 0))
                    .appear(delay: Double(index) * 0.06, scale: 0.4, offset: 0, animation: Motion.pop)
            }
        }
        .contentShape(Rectangle())
        .gesture(
            DragGesture(minimumDistance: 0)
                .onChanged { select(at: $0.location.x) }
        )
        .sensoryFeedback(.selection, trigger: rating)
        .accessibilityElement()
        .accessibilityLabel("Rating")
        .accessibilityValue("\(rating) of 5 stars")
        .accessibilityAdjustableAction { direction in
            switch direction {
            case .increment: rating = min(5, rating + 1)
            case .decrement: rating = max(1, rating - 1)
            @unknown default: break
            }
        }
    }

    private func select(at x: CGFloat) {
        let pitch = size + spacing
        let index = min(5, max(1, Int(x / pitch) + 1))
        guard index != rating else { return }
        withAnimation(Motion.pop) {
            rating = index
            popped = index
        }
        Task {
            try? await Task.sleep(for: .milliseconds(180))
            withAnimation(Motion.spring) {
                if popped == index { popped = nil }
            }
        }
    }
}

/// Read-only row of stars drawn with the kit's star icon. Supports a trailing half star.
/// Empty positions are left out, as in the design.
struct StarRatingDisplay: View {
    let rating: Double
    var size: CGFloat = 14
    var spacing: CGFloat = 2
    var color: Color = Color.Theme.foreground

    var body: some View {
        HStack(spacing: spacing) {
            ForEach(1...5, id: \.self) { index in
                let value = rating - Double(index - 1)
                if value >= 0.75 {
                    star
                } else if value >= 0.25 {
                    star.mask(alignment: .leading) { Rectangle().frame(width: size / 2) }
                        .frame(width: size, height: size, alignment: .leading)
                        .background { outline }
                }
            }
        }
        .accessibilityElement()
        .accessibilityLabel("Rated \(rating.formatted(.number.precision(.fractionLength(1)))) out of 5")
    }

    private var star: some View {
        Image("icon-star-filled").renderingMode(.template).resizable()
            .frame(width: size, height: size)
            .foregroundStyle(color)
    }

    private var outline: some View {
        Image("icon-star").renderingMode(.template).resizable()
            .frame(width: size, height: size)
            .foregroundStyle(color)
    }
}

/// Text that counts smoothly between values when its value is animated.
struct CountingNumber: View, Animatable {
    var value: Double
    var fractionDigits = 1

    var animatableData: Double {
        get { value }
        set { value = newValue }
    }

    var body: some View {
        Text(value, format: .number.precision(.fractionLength(fractionDigits)))
            .monospacedDigit()
    }
}

/// Circular reviewer avatar. Picks one of the reviewer photos from the name so
/// each user keeps a stable look.
struct ReviewAvatar: View {
    let name: String
    var size: CGFloat = 44

    private static let images = (1...5).map { "avatar-person-0\($0)" }

    var body: some View {
        let seed = name.unicodeScalars.reduce(0) { $0 &+ Int($1.value) }
        Avatar(image: Self.images[seed % Self.images.count], size: size)
    }
}

/// Flow layout that wraps children onto centered rows.
struct ReviewWrapLayout: Layout {
    var spacing: CGFloat = 10
    var lineSpacing: CGFloat = 12

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let rows = makeRows(width: proposal.width ?? .infinity, subviews: subviews)
        let height = rows.reduce(0) { $0 + $1.height } + CGFloat(max(0, rows.count - 1)) * lineSpacing
        let width = rows.map(\.width).max() ?? 0
        return CGSize(width: proposal.width ?? width, height: height)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        var y = bounds.minY
        for row in makeRows(width: bounds.width, subviews: subviews) {
            var x = bounds.minX + (bounds.width - row.width) / 2
            for index in row.indices {
                let size = subviews[index].sizeThatFits(.unspecified)
                subviews[index].place(
                    at: CGPoint(x: x, y: y + (row.height - size.height) / 2),
                    proposal: ProposedViewSize(size)
                )
                x += size.width + spacing
            }
            y += row.height + lineSpacing
        }
    }

    private struct Row {
        var indices: [Int] = []
        var width: CGFloat = 0
        var height: CGFloat = 0
    }

    private func makeRows(width: CGFloat, subviews: Subviews) -> [Row] {
        var rows: [Row] = [Row()]
        for index in subviews.indices {
            let size = subviews[index].sizeThatFits(.unspecified)
            let extra = rows[rows.count - 1].indices.isEmpty ? 0 : spacing
            if rows[rows.count - 1].width + extra + size.width > width, !rows[rows.count - 1].indices.isEmpty {
                rows.append(Row())
            }
            let gap = rows[rows.count - 1].indices.isEmpty ? 0 : spacing
            rows[rows.count - 1].indices.append(index)
            rows[rows.count - 1].width += gap + size.width
            rows[rows.count - 1].height = max(rows[rows.count - 1].height, size.height)
        }
        return rows
    }
}
