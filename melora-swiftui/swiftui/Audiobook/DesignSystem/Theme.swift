import SwiftUI

// MARK: - Colors
//
// Semantic color tokens mirrored from the Figma variables (see `shared/tokens.json`).
// Every token has a dark and a light value and resolves automatically with the
// system appearance. Screens should only use these tokens, never raw hex values.

extension Color {
    enum Theme {
        // Backgrounds
        static let background        = Color(dark: 0x121316, light: 0xF8FAFC)
        static let layout            = Color(dark: 0x121316, light: 0xF8FAFC)
        static let elevated          = Color(dark: 0x1C1D20, light: 0xFFFFFF)
        static let card              = Color(dark: 0x2B2E35, darkAlpha: 0.30, light: 0xFFFFFF)
        static let cardInner         = Color(dark: 0x0C0C10, darkAlpha: 0.30, light: 0x0A0A0A, lightAlpha: 0.04)
        static let muted             = Color(dark: 0x26292D, light: 0xE6E6E6)
        static let mask              = Color(dark: 0x121316, darkAlpha: 0.80, light: 0xFFFFFF, lightAlpha: 0.80)
        static let playerBackground  = Color(dark: 0x121316, darkAlpha: 0.40, light: 0xFFFFFF, lightAlpha: 0.20)

        // Content
        static let foreground        = Color(dark: 0xFAFAFA, light: 0x0A0A0A)
        static let foregroundMuted   = Color(dark: 0x96989E, light: 0x6B6E75)
        static func foreground(_ opacity: Double) -> Color { foreground.opacity(opacity) }

        // Actions
        static let primary           = Color(dark: 0xF3F3F3, light: 0x000000)
        static let primaryForeground = Color(dark: 0x000000, light: 0xFAFAFA)

        // Lines
        static let border            = Color(dark: 0x373942, light: 0xE5E5E5)

        // Status — defined in Display P3 for more vivid color on modern iPhone screens.
        static let success           = Color(p3Dark: (0.00, 0.62, 0.42), p3Light: (0.00, 0.55, 0.37))
        static let successBright     = Color(p3Dark: (0.10, 0.82, 0.48), p3Light: (0.00, 0.68, 0.40))
        static let warning           = Color(p3Dark: (1.00, 0.72, 0.00), p3Light: (0.93, 0.58, 0.00))
        static let info              = Color(p3Dark: (0.18, 0.42, 1.00), p3Light: (0.10, 0.32, 0.92))
        static let destructive       = Color(p3Dark: (1.00, 0.27, 0.25), p3Light: (0.90, 0.16, 0.16))
        /// Rating stars and highlights (vivid P3 gold).
        static let star              = Color(p3Dark: (1.00, 0.78, 0.05), p3Light: (0.98, 0.64, 0.00))
    }
}

extension Color {
    /// Hex initializer, e.g. `Color(hex: 0x121316)`.
    init(hex: UInt32, alpha: Double = 1) {
        self.init(
            .sRGB,
            red: Double((hex >> 16) & 0xFF) / 255,
            green: Double((hex >> 8) & 0xFF) / 255,
            blue: Double(hex & 0xFF) / 255,
            opacity: alpha
        )
    }

    /// A color that resolves to different values in dark and light appearance.
    init(dark: UInt32, darkAlpha: Double = 1, light: UInt32, lightAlpha: Double = 1) {
        self.init(uiColor: Self.dynamicColor(dark: dark, darkAlpha: darkAlpha, light: light, lightAlpha: lightAlpha))
    }

    /// A Display P3 color with dark/light variants. Components are 0…1.
    init(p3Dark dark: (Double, Double, Double), p3Light light: (Double, Double, Double)) {
        self.init(uiColor: Self.dynamicP3(dark: dark, light: light))
    }

    private nonisolated static func dynamicP3(dark: (Double, Double, Double), light: (Double, Double, Double)) -> UIColor {
        let darkColor = UIColor(displayP3Red: dark.0, green: dark.1, blue: dark.2, alpha: 1)
        let lightColor = UIColor(displayP3Red: light.0, green: light.1, blue: light.2, alpha: 1)
        return UIColor { @Sendable traits in traits.userInterfaceStyle == .light ? lightColor : darkColor }
    }

    /// The system may resolve dynamic colors on a background thread (e.g. while
    /// rendering glass during transitions), so the provider must not be main-actor isolated.
    private nonisolated static func dynamicColor(dark: UInt32, darkAlpha: Double, light: UInt32, lightAlpha: Double) -> UIColor {
        let darkColor = uiColor(hex: dark, alpha: darkAlpha)
        let lightColor = uiColor(hex: light, alpha: lightAlpha)
        return UIColor { @Sendable traits in
            traits.userInterfaceStyle == .light ? lightColor : darkColor
        }
    }

    private nonisolated static func uiColor(hex: UInt32, alpha: Double) -> UIColor {
        UIColor(
            red: CGFloat((hex >> 16) & 0xFF) / 255,
            green: CGFloat((hex >> 8) & 0xFF) / 255,
            blue: CGFloat(hex & 0xFF) / 255,
            alpha: alpha
        )
    }
}

// MARK: - Typography
//
// Type scale from the Figma style guide (SF Pro). Names follow the
// `size/weight` convention used in the design file.

enum AppFont {
    case xs, xsMedium, sm, smMedium, base, baseMedium, baseSemibold
    case lg, lgMedium, xl, xlSemibold, title2, title, largeTitle, display

    var font: Font {
        switch self {
        case .xs:           .system(size: 12, weight: .regular)
        case .xsMedium:     .system(size: 12, weight: .medium)
        case .sm:           .system(size: 13, weight: .regular)
        case .smMedium:     .system(size: 13, weight: .medium)
        case .base:         .system(size: 14, weight: .regular)
        case .baseMedium:   .system(size: 14, weight: .medium)
        case .baseSemibold: .system(size: 14, weight: .semibold)
        case .lg:           .system(size: 16, weight: .regular)
        case .lgMedium:     .system(size: 16, weight: .medium)
        case .xl:           .system(size: 18, weight: .regular)
        case .xlSemibold:   .system(size: 18, weight: .semibold)
        case .title2:       .system(size: 20, weight: .semibold)
        case .title:        .system(size: 24, weight: .semibold)
        case .largeTitle:   .system(size: 30, weight: .semibold)
        case .display:      .system(size: 36, weight: .bold)
        }
    }

    var lineSpacing: CGFloat {
        switch self {
        case .xs, .xsMedium, .sm, .smMedium: 4
        case .base, .baseMedium, .baseSemibold: 6
        case .lg, .lgMedium: 8
        case .xl, .xlSemibold, .title2: 8
        case .title, .largeTitle, .display: 6
        }
    }
}

extension View {
    func appFont(_ style: AppFont) -> some View {
        font(style.font).lineSpacing(style.lineSpacing)
    }
}

// MARK: - Spacing & Radius (Tailwind-style scale from the style guide, 1 unit = 4pt)

enum Spacing {
    static let xxs: CGFloat = 4
    static let xs: CGFloat = 8
    static let sm: CGFloat = 12
    static let md: CGFloat = 16
    static let lg: CGFloat = 24
    static let xl: CGFloat = 32
    static let xxl: CGFloat = 48
}

enum Radius {
    static let sm: CGFloat = 8
    static let md: CGFloat = 12
    static let lg: CGFloat = 16
    static let xl: CGFloat = 24
    static let xxl: CGFloat = 32
}
