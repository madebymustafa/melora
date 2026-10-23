import SwiftUI
import UIKit

// MARK: - Shared profile building blocks
//
// Small views and in-file mock data used by the profile, notes, reviews,
// leaderboard and badge screens.

// MARK: Avatar

/// Glass circle that shows an SF Symbol in place of a photo.
struct ProfileAvatar: View {
    let symbol: String
    var image: String? = nil
    var size: CGFloat = 96
    var showsOnlineDot = false

    var body: some View {
        Avatar(image: image, symbol: symbol, size: size)
            .overlay(alignment: .bottomTrailing) {
                if showsOnlineDot {
                    Circle()
                        .fill(Color.Theme.successBright)
                        .frame(width: size * 0.16, height: size * 0.16)
                        .overlay(Circle().strokeBorder(Color.Theme.background, lineWidth: 2))
                        .offset(x: -size * 0.06, y: -size * 0.06)
                }
            }
    }
}

// MARK: Count-up text

/// Integer that counts up from zero when it appears and animates on change.
struct ProfileCountText: View {
    let value: Int
    @State private var shown = 0

    var body: some View {
        Text(shown, format: .number)
            .monospacedDigit()
            .contentTransition(.numericText(value: Double(shown)))
            .task(id: value) {
                try? await Task.sleep(for: .milliseconds(250))
                let steps = 24
                for step in 1...steps {
                    withAnimation(.snappy(duration: 0.2)) { shown = value * step / steps }
                    try? await Task.sleep(for: .milliseconds(26))
                }
            }
    }
}

// MARK: Glass segmented control

/// Native segmented control (system Liquid Glass style).
struct ProfileSegmentedControl<Value: Hashable>: View {
    let options: [Value]
    let title: (Value) -> LocalizedStringKey
    @Binding var selection: Value

    var body: some View {
        Picker("", selection: $selection) {
            ForEach(options, id: \.self) { Text(title($0)).tag($0) }
        }
        .pickerStyle(.segmented)
        .controlSize(.large)
        .labelsHidden()
        .sensoryFeedback(.selection, trigger: selection)
    }
}

// MARK: Scroll transition

extension View {
    /// Shrinks content slightly as it scrolls toward the screen edges.
    func profileScrollFade() -> some View {
        scrollTransition(.animated) { content, phase in
            content
                .opacity(phase.isIdentity ? 1 : 0.85)
                .scaleEffect(phase.isIdentity ? 1 : 0.96)
        }
    }
}

// MARK: Medal shape

/// A rounded, scalloped medal outline.
struct ProfileMedalShape: Shape {
    let lobes: Int

    init(lobes: Int = 12) { self.lobes = lobes }

    nonisolated func path(in rect: CGRect) -> Path {
        var path = Path()
        let center = CGPoint(x: rect.midX, y: rect.midY)
        let radius = Double(min(rect.width, rect.height)) / 2
        let amplitude = radius * 0.05
        let steps = 240
        for step in 0...steps {
            let angle = Double(step) / Double(steps) * 2 * .pi
            let r = radius - amplitude + amplitude * cos(Double(lobes) * angle)
            let point = CGPoint(
                x: center.x + CGFloat(cos(angle) * r),
                y: center.y + CGFloat(sin(angle) * r)
            )
            if step == 0 { path.move(to: point) } else { path.addLine(to: point) }
        }
        path.closeSubpath()
        return path
    }
}

// MARK: Share sheet

/// Presents the system share sheet for a piece of text.
struct ProfileShareSheet: UIViewControllerRepresentable {
    let text: String

    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: [text], applicationActivities: nil)
    }

    func updateUIViewController(_ controller: UIActivityViewController, context: Context) {}
}

// MARK: - Badge mock

/// An achievement shown on the profile, the goals screen and in the unlock celebration.
struct ProfileBadge: Identifiable, Hashable {
    let id: String
    let name: String
    /// Asset catalog name of the 3D badge art (`Badges/badge-<id>`).
    let imageName: String
    let message: String
    let isUnlocked: Bool

    init(id: String, name: String, message: String, isUnlocked: Bool = true) {
        self.id = id
        self.name = name
        self.imageName = "badge-\(id)"
        self.message = message
        self.isUnlocked = isUnlocked
    }

    static let sciFiVoyager = ProfileBadge(
        id: "sci-fi-voyager", name: "Sci-Fi Voyager",
        message: "Explore the stars, one story at a time."
    )

    static let nightOwl = ProfileBadge(
        id: "night-owl", name: "Night Owl",
        message: "Late chapters make the best company."
    )

    /// Achievements in the order they appear on the goals screen.
    static let samples: [ProfileBadge] = [
        ProfileBadge(id: "page-turner", name: "Page Turner", message: "Finish your first book."),
        ProfileBadge(id: "classics", name: "Classics", message: "Listen to five timeless classics."),
        ProfileBadge(id: "golden-ear", name: "Golden Ear", message: "Listen for a hundred hours.", isUnlocked: false),
        sciFiVoyager,
        ProfileBadge(id: "100-club", name: "100 Club", message: "Finish a hundred titles."),
        nightOwl,
        ProfileBadge(id: "marathoner", name: "Marathoner", message: "Listen for ten hours in a week."),
        ProfileBadge(id: "russian-classics", name: "Russian Classics", message: "Dive into the great Russian novels."),
        ProfileBadge(id: "the-historian", name: "The Historian", message: "Explore history, one era at a time.", isUnlocked: false),
        ProfileBadge(id: "early-bird", name: "Early Bird", message: "Start your day with a story."),
        ProfileBadge(id: "recommender", name: "Recommender", message: "Share books your friends will love."),
        ProfileBadge(id: "reviewer", name: "Reviewer", message: "Share thoughtful reviews.", isUnlocked: false)
    ]
}

/// The 3D badge artwork.
struct BadgeArt: View {
    let badge: ProfileBadge
    var size: CGFloat = 100

    var body: some View {
        Image(badge.imageName)
            .resizable()
            .scaledToFit()
            .frame(width: size, height: size)
            .saturation(badge.isUnlocked ? 1 : 0.35)
            .opacity(badge.isUnlocked ? 1 : 0.55)
            .accessibilityHidden(true)
    }
}

/// Translucent label pill that sits on the lower edge of a badge.
/// Label pill under a badge: clear Liquid Glass tinted with the badge's color.
struct BadgeLabel: View {
    let title: String
    var font: AppFont = .xs

    var body: some View {
        Text(title)
            .appFont(font)
            .foregroundStyle(.white)
            .shadow(color: .black.opacity(0.25), radius: 2, y: 1)
            .lineLimit(1)
            .padding(.horizontal, Spacing.sm)
            .frame(height: 24)
            .glassEffect(.clear.tint(Self.tint(for: title).opacity(0.55)), in: Capsule())
    }

    /// Badge accent colors (Display P3), matched to the badge artwork.
    static func tint(for title: String) -> Color {
        switch title.lowercased() {
        case "page turner", "early bird": Color(p3Dark: (0.93, 0.52, 0.36), p3Light: (0.93, 0.52, 0.36))
        case "classics", "sci-fi voyager": Color(p3Dark: (0.68, 0.45, 0.92), p3Light: (0.68, 0.45, 0.92))
        case "golden ear", "marathoner": Color(p3Dark: (0.35, 0.68, 0.95), p3Light: (0.35, 0.68, 0.95))
        case "100 club": Color(p3Dark: (0.96, 0.5, 0.55), p3Light: (0.96, 0.5, 0.55))
        case "night owl": Color(p3Dark: (0.5, 0.46, 0.82), p3Light: (0.5, 0.46, 0.82))
        case "russian classics": Color(p3Dark: (0.72, 0.32, 0.32), p3Light: (0.72, 0.32, 0.32))
        case "the historian", "reviewer": Color(p3Dark: (0.85, 0.66, 0.32), p3Light: (0.85, 0.66, 0.32))
        case "recommender": Color(p3Dark: (0.4, 0.78, 0.5), p3Light: (0.4, 0.78, 0.5))
        default: Color(p3Dark: (0.6, 0.6, 0.65), p3Light: (0.6, 0.6, 0.65))
        }
    }
}

// MARK: - Notes mock

/// Pastel color options for a note.
enum NoteSwatch: String, CaseIterable, Identifiable {
    case yellow, green, blue, indigo, violet, pink, red

    var id: String { rawValue }

    /// Pastel note background (the same in dark and light, as in the design).
    var fill: Color {
        switch self {
        case .yellow: Color(hex: 0xFFF1B8)
        case .green:  Color(hex: 0xCDF7E1)
        case .blue:   Color(hex: 0xC9E9FB)
        case .indigo: Color(hex: 0xDDE2FF)
        case .violet: Color(hex: 0xEAD9FB)
        case .pink:   Color(hex: 0xF9D4FA)
        case .red:    Color(hex: 0xFFD5DA)
        }
    }

    /// Readable text color on top of `fill`.
    var ink: Color {
        switch self {
        case .yellow: Color(hex: 0x92400E)
        case .green:  Color(hex: 0x065F46)
        case .blue:   Color(hex: 0x075985)
        case .indigo: Color(hex: 0x3730A3)
        case .violet: Color(hex: 0x6B21A8)
        case .pink:   Color(hex: 0x86198F)
        case .red:    Color(hex: 0x9F1239)
        }
    }

    /// Color of the picker dot.
    var dot: Color {
        switch self {
        case .yellow: Color(hex: 0xFDE68A)
        case .green:  Color(hex: 0x6EE7B7)
        case .blue:   Color(hex: 0x7DD3FC)
        case .indigo: Color(hex: 0xA5B4FC)
        case .violet: Color(hex: 0xD8B4FE)
        case .pink:   Color(hex: 0xF0ABFC)
        case .red:    Color(hex: 0xFDA4AF)
        }
    }
}

/// A short personal note about a book.
struct ProfileNote: Identifiable, Hashable {
    let id: UUID
    var text: String
    var date: Date
    var swatch: NoteSwatch
    var isStarred: Bool

    init(id: UUID = UUID(), text: String, date: Date = .now, swatch: NoteSwatch, isStarred: Bool = false) {
        self.id = id
        self.text = text
        self.date = date
        self.swatch = swatch
        self.isStarred = isStarred
    }

    static let samples: [ProfileNote] = [
        ProfileNote(
            text: "Power is never given freely, it's always taken. The hero's transformation from a boy into a leader is both terrifying and fascinating. What struck me most is how destiny and personal choice blur.",
            date: Date(timeIntervalSinceNow: -86_400 * 2), swatch: .yellow, isStarred: true),
        ProfileNote(
            text: "Even the smallest person can change the course of the future, the journey proves it.",
            date: Date(timeIntervalSinceNow: -86_400 * 9), swatch: .indigo),
        ProfileNote(
            text: "The tragedy of wasted potential. The endless hesitation felt both painful and familiar.",
            date: Date(timeIntervalSinceNow: -86_400 * 16), swatch: .green)
    ]
}
