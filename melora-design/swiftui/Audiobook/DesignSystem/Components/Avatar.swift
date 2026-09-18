import SwiftUI

/// A circular avatar: a photo from the asset catalog, or an SF Symbol in a vivid
/// color on a soft tint of the same color (picked from `seed`) when no photo is set.
///
/// ```swift
/// Avatar(image: user.avatarImage, symbol: user.avatarSymbol, size: 44)
/// ```
struct Avatar: View {
    /// Asset catalog name of the photo. `nil` shows the symbol fallback.
    let image: String?
    var symbol: String = "person.fill"
    var size: CGFloat = 40
    /// Chooses the fallback gradient; the same seed always gets the same colors.
    var seed: String? = nil

    var body: some View {
        Group {
            if let image {
                Image(image)
                    .resizable()
                    .scaledToFill()
                    .frame(width: size, height: size)
                    .clipShape(Circle())
                    .overlay { Circle().strokeBorder(Color.Theme.border, lineWidth: 0.5) }
            } else {
                let tint = Self.palette(for: seed ?? symbol)[0]
                Image(systemName: symbol)
                    .font(.system(size: size * 0.42, weight: .semibold))
                    .foregroundStyle(tint)
                    .frame(width: size, height: size)
                    .background(tint.opacity(0.16), in: Circle())
                    .overlay { Circle().strokeBorder(tint.opacity(0.3), lineWidth: 0.5) }
            }
        }
        .frame(width: size, height: size)
        .accessibilityHidden(true)
    }

    /// Vivid Display P3 colors for avatars without a photo (first of each pair is used).
    static let palettes: [[Color]] = [
        [Color(p3Dark: (1.0, 0.45, 0.35), p3Light: (0.95, 0.38, 0.28)), Color(p3Dark: (0.95, 0.2, 0.55), p3Light: (0.88, 0.15, 0.5))],
        [Color(p3Dark: (0.35, 0.55, 1.0), p3Light: (0.25, 0.45, 0.95)), Color(p3Dark: (0.55, 0.3, 1.0), p3Light: (0.48, 0.24, 0.92))],
        [Color(p3Dark: (0.1, 0.8, 0.65), p3Light: (0.05, 0.7, 0.55)), Color(p3Dark: (0.1, 0.55, 0.9), p3Light: (0.05, 0.48, 0.85))],
        [Color(p3Dark: (1.0, 0.75, 0.15), p3Light: (0.97, 0.66, 0.05)), Color(p3Dark: (1.0, 0.45, 0.1), p3Light: (0.95, 0.38, 0.05))],
        [Color(p3Dark: (0.75, 0.4, 1.0), p3Light: (0.66, 0.32, 0.95)), Color(p3Dark: (1.0, 0.35, 0.75), p3Light: (0.92, 0.28, 0.68))],
    ]

    /// Stable palette for a seed string.
    static func palette(for seed: String) -> [Color] {
        let hash = seed.unicodeScalars.reduce(0) { ($0 &* 31 &+ Int($1.value)) & 0x7FFFFFFF }
        return palettes[hash % palettes.count]
    }
}

#Preview {
    HStack(spacing: Spacing.md) {
        Avatar(image: "avatar-person-01", size: 56)
        Avatar(image: nil, size: 56)
    }
    .padding()
    .background(Color.Theme.background)
}
