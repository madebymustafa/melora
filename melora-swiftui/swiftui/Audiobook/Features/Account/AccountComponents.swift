import SwiftUI

// MARK: - Shared building blocks for the Account screens

/// Rounded themed container that groups rows.
struct AccountCard<Content: View>: View {
    @ViewBuilder var content: Content

    var body: some View {
        VStack(spacing: 0) { content }
            .frame(maxWidth: .infinity)
            .background(Color.Theme.card, in: RoundedRectangle(cornerRadius: Radius.lg, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: Radius.lg, style: .continuous)
                    .strokeBorder(Color.Theme.border, lineWidth: 0.5)
            }
    }
}

/// Hairline separator between rows inside an `AccountCard`.
struct AccountDivider: View {
    var body: some View {
        Rectangle()
            .fill(Color.Theme.border.opacity(0.6))
            .frame(height: 0.5)
            .padding(.horizontal, Spacing.md)
    }
}

/// A Lucide icon exported from the design kit (asset `lucide-<name>`), drawn as a template image.
struct LucideIcon: View {
    let name: String
    var size: CGFloat = 20

    init(_ name: String, size: CGFloat = 20) {
        self.name = name
        self.size = size
    }

    var body: some View {
        Image("lucide-\(name)")
            .renderingMode(.template)
            .resizable()
            .scaledToFit()
            .frame(width: size, height: size)
    }
}

/// Standard row content: optional icon, title, trailing value, badge and chevron.
struct AccountRowLabel: View {
    /// Lucide asset name (without the `lucide-` prefix).
    var icon: String?
    let title: LocalizedStringKey
    var value: String?
    var badge: Int?
    var showsChevron = true

    var body: some View {
        HStack(spacing: Spacing.md) {
            if let icon {
                LucideIcon(icon)
                    .foregroundStyle(Color.Theme.foreground(0.7))
            }
            Text(title)
                .appFont(.base)
                .foregroundStyle(Color.Theme.foreground(0.7))
            Spacer(minLength: Spacing.xs)
            if let value {
                Text(value)
                    .appFont(.base)
                    .foregroundStyle(Color.Theme.foregroundMuted)
                    .lineLimit(1)
            }
            if let badge, badge > 0 {
                Text("\(badge)")
                    .appFont(.xsMedium)
                    .foregroundStyle(.white)
                    .padding(.horizontal, Spacing.xxs)
                    .frame(minWidth: 20, minHeight: 20)
                    .background(Color(p3Dark: (0.98, 0.44, 0.52), p3Light: (0.86, 0.15, 0.15)), in: Capsule())
            }
            if showsChevron {
                LucideIcon("chevron-right")
                    .foregroundStyle(Color.Theme.foreground(0.7))
            }
        }
        .padding(.vertical, Spacing.sm)
        .contentShape(Rectangle())
    }
}

/// Row with a native switch and an optional caption.
struct AccountToggleRow: View {
    let title: LocalizedStringKey
    var subtitle: LocalizedStringKey?
    @Binding var isOn: Bool

    var body: some View {
        Toggle(isOn: $isOn) {
            VStack(alignment: .leading, spacing: Spacing.xxs) {
                Text(title)
                    .appFont(.base)
                    .foregroundStyle(Color.Theme.foreground(0.7))
                if let subtitle {
                    Text(subtitle)
                        .appFont(.xs)
                        .foregroundStyle(Color.Theme.foregroundMuted)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
        }
        .toggleStyle(.switch)
        .padding(.vertical, Spacing.sm)
        .sensoryFeedback(.selection, trigger: isOn)
    }
}

/// Uppercase-free small caption above a card.
struct AccountSectionTitle: View {
    let title: LocalizedStringKey

    init(_ title: LocalizedStringKey) { self.title = title }

    var body: some View {
        Text(title)
            .appFont(.smMedium)
            .foregroundStyle(Color.Theme.foregroundMuted)
            .padding(.horizontal, Spacing.xs)
    }
}

/// Footnote shown below a card.
struct AccountFootnote: View {
    let text: LocalizedStringKey

    init(_ text: LocalizedStringKey) { self.text = text }

    var body: some View {
        Text(text)
            .appFont(.xs)
            .foregroundStyle(Color.Theme.foregroundMuted)
            .padding(.horizontal, Spacing.xs)
    }
}

/// Avatar that shows a picked photo, a catalog photo or an SF Symbol fallback.
struct AccountAvatar: View {
    var symbol: String
    /// Asset catalog photo used when no picked photo is set.
    var imageName: String? = nil
    var image: UIImage?
    var size: CGFloat = 72

    var body: some View {
        if let image {
            Image(uiImage: image)
                .resizable()
                .scaledToFill()
                .frame(width: size, height: size)
                .clipShape(Circle())
                .overlay { Circle().strokeBorder(Color.Theme.border, lineWidth: 0.5) }
                .accessibilityHidden(true)
        } else {
            Avatar(image: imageName, symbol: symbol, size: size)
        }
    }
}

// MARK: - Shimmer

private struct ShimmerModifier<S: Shape>: ViewModifier {
    let shape: S
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func body(content: Content) -> some View {
        if reduceMotion {
            content
        } else {
            content.overlay {
                TimelineView(.animation) { context in
                    let t = context.date.timeIntervalSinceReferenceDate
                        .truncatingRemainder(dividingBy: 3.6) / 3.6
                    GeometryReader { geo in
                        LinearGradient(
                            colors: [.clear, .white.opacity(0.28), .clear],
                            startPoint: .leading, endPoint: .trailing
                        )
                        .frame(width: geo.size.width * 0.5)
                        .rotationEffect(.degrees(18))
                        .offset(x: (t * 2 - 0.5) * geo.size.width)
                    }
                }
                .clipShape(shape)
                .allowsHitTesting(false)
            }
        }
    }
}

extension View {
    /// Slow highlight sweep, used on premium badges.
    func premiumShimmer<S: Shape>(in shape: S) -> some View {
        modifier(ShimmerModifier(shape: shape))
    }
}

/// Small "Get 35%" capsule: flat rose pill with a gift icon (no glass; the toolbar adds its own).
struct PremiumBadge: View {
    let title: LocalizedStringKey
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: Spacing.xxs) {
                Image("icon-gift").renderingMode(.template).resizable().frame(width: 14, height: 14)
                Text(title).appFont(.xs)
            }
            .foregroundStyle(Color(p3Dark: (1, 1, 1), p3Light: (0.62, 0.07, 0.22)))
            .padding(.horizontal, 6)
            .padding(.vertical, Spacing.xxs)
            .background(Color(p3Dark: (0.89, 0.11, 0.27), p3Light: (0.98, 0.44, 0.52)), in: Capsule())
        }
        .buttonStyle(.pressable)
    }
}
