import SwiftUI

/// A book cover image with consistent corner radius and a subtle border.
///
/// ```swift
/// BookCover(book: book, width: 120)
/// ```
struct BookCover: View {
    let imageName: String
    var width: CGFloat
    var aspectRatio: CGFloat = 1   // width / height; covers in the kit are square
    var cornerRadius: CGFloat = Radius.sm

    init(book: Book, width: CGFloat, aspectRatio: CGFloat = 1, cornerRadius: CGFloat = Radius.sm) {
        self.imageName = book.coverImage
        self.width = width
        self.aspectRatio = aspectRatio
        self.cornerRadius = cornerRadius
    }

    init(imageName: String, width: CGFloat, aspectRatio: CGFloat = 1, cornerRadius: CGFloat = Radius.sm) {
        self.imageName = imageName
        self.width = width
        self.aspectRatio = aspectRatio
        self.cornerRadius = cornerRadius
    }

    var body: some View {
        Image(imageName)
            .resizable()
            .scaledToFill()
            .frame(width: width, height: width / aspectRatio)
            .clipShape(RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .strokeBorder(Color.Theme.foreground(0.08), lineWidth: 0.5)
            }
    }
}

extension Color {
    /// `Color(hexString: "#8E2DE2")`. Falls back to the theme background.
    init(hexString: String) {
        let cleaned = hexString.trimmingCharacters(in: CharacterSet(charactersIn: "#"))
        if let value = UInt32(cleaned, radix: 16) {
            self.init(hex: value)
        } else {
            self = Color.Theme.background
        }
    }
}

extension Color {
    /// `Color(p3HexString: "#FF2D6F")` — hex components interpreted in Display P3
    /// (more saturated than sRGB on wide-color screens).
    init(p3HexString: String) {
        let cleaned = p3HexString.trimmingCharacters(in: CharacterSet(charactersIn: "#"))
        let value = UInt32(cleaned, radix: 16) ?? 0
        self.init(.displayP3,
                  red: Double((value >> 16) & 0xFF) / 255,
                  green: Double((value >> 8) & 0xFF) / 255,
                  blue: Double(value & 0xFF) / 255)
    }
}

/// Small rating label: ★ 4.6 (1.2k)
struct RatingLabel: View {
    let rating: Double
    let count: Int

    var body: some View {
        HStack(spacing: 4) {
            Image(systemName: "star.fill")
                .foregroundStyle(Color.Theme.star)
            Text(rating, format: .number.precision(.fractionLength(1)))
                .foregroundStyle(Color.Theme.foreground(0.9))
            Text("(\(count, format: .number.notation(.compactName)))")
                .foregroundStyle(Color.Theme.foreground(0.5))
        }
        .appFont(.xs)
    }
}

/// Circular glass icon button, used for toolbar-style actions (back, share, more).
struct GlassIconButton: View {
    let systemImage: String
    var size: CGFloat = 40
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            KitIcon(systemImage, size: size * 0.45)
                .foregroundStyle(Color.Theme.foreground)
                .frame(width: size, height: size)
        }
        .buttonStyle(.pressable)
        .appGlass(in: Circle(), interactive: true)
    }
}

/// Icon-only button for navigation bars and toolbars. The system already draws
/// Liquid Glass behind toolbar items, so this adds no glass of its own.
struct ToolbarIconButton: View {
    let systemImage: String
    var size: CGFloat = 40
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            KitIcon(systemImage, size: 17)
                .foregroundStyle(Color.Theme.foreground)
        }
    }
}

/// Section header with an optional chevron action: "Keep Listening   ›"
struct SectionHeader: View {
    let title: LocalizedStringKey
    var action: (() -> Void)?

    var body: some View {
        HStack {
            Text(title)
                .appFont(.xlSemibold)
                .foregroundStyle(Color.Theme.foreground)
            Spacer()
            if let action {
                Button(action: action) {
                    KitIcon("chevron.right", size: 18)
                        .foregroundStyle(Color.Theme.foreground(0.6))
                }
                .buttonStyle(.pressable)
            }
        }
    }
}

/// Formats seconds as "14h 49m" or "21m".
enum DurationFormat {
    static func short(_ seconds: Int) -> String {
        let h = seconds / 3600, m = (seconds % 3600) / 60
        return h > 0 ? "\(h)h \(m)m" : "\(m)m"
    }

    /// "00:06:15"
    static func clock(_ seconds: Double) -> String {
        let s = max(0, Int(seconds))
        return String(format: "%02d:%02d:%02d", s / 3600, (s % 3600) / 60, s % 60)
    }
}


/// "Verified" seal: the seal uses the text color and the checkmark the background
/// color, so it reads correctly in dark and light.
struct VerifiedBadge: View {
    var size: CGFloat = 16

    var body: some View {
        Image(systemName: "checkmark.seal.fill")
            .font(.system(size: size))
            .symbolRenderingMode(.palette)
            .foregroundStyle(Color.Theme.background, Color.Theme.foreground)
            .accessibilityLabel("Verified")
    }
}
