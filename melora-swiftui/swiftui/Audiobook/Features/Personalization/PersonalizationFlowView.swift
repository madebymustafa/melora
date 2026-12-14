import SwiftUI

// MARK: - Draft

/// The answers collected while the user moves through the personalization steps.
struct PersonalizationDraft: Equatable {
    enum Format: String, CaseIterable { case all = "All", audio = "Audio", ebook = "Ebook" }
    enum Kind: String, CaseIterable { case all = "All", stories = "Stories", novels = "Novels" }
    enum GoalMode: String, CaseIterable { case period = "Period", daily = "Daily" }
    enum Theme: String, CaseIterable { case dark = "Dark", light = "Light", system = "System" }

    var genres: Set<String> = ["Sci-Fi", "Mystery", "Non-fiction"]
    var format: Format = .all
    var kind: Kind = .all
    var goalMode: GoalMode = .period
    var periodDays = 30
    var dailyMinutes = 30
    var booksCount = 80.0
    var chaptersPerDay = 3.0
    var theme: Theme = .dark
    var accentEnabled = true
    var accentIndex = 0
    var autoBrightness = true
    var brightness = 0.42
    var textSize = 0.26

    /// Picked genres in the order the chips are laid out.
    var selectedGenres: [String] {
        PersonalizationGenresStep.genres.map(\.name).filter(genres.contains)
    }
}

// MARK: - Flow

/// Four-step personalization flow (genres, habits, goal, appearance) with a shared
/// title, four-segment stepper and primary button, anchored to the bottom edge.
///
/// Answers live in a local `PersonalizationDraft`; hand them to your own
/// persistence layer inside `onFinish`. Swipe from the left edge to go back.
struct PersonalizationFlowView: View {
    var onFinish: () -> Void

    @Environment(\.colorScheme) private var colorScheme
    @State private var step = 0
    @State private var goingForward = true
    @State private var draft = PersonalizationDraft()
    @State private var themeChosen = false
    @State private var seedingTheme = false

    private let stepCount = 4

    private static let titles: [LocalizedStringKey] = [
        "Pick your favorite genres", "How do you enjoy your books?", "Set Your Goal", "Make it yours",
    ]
    private static let subtitles: [LocalizedStringKey] = [
        "Tell us what you like so we can recommend the perfect stories for you.",
        "We'll tailor your experience to match your habits.",
        "Select your theme and reading style.",
        "Select your theme and reading style.",
    ]

    var body: some View {
        ZStack {
            Color.Theme.background.ignoresSafeArea()

            VStack(spacing: 0) {
                // Picked genres float above the panel in glass bubbles.
                GenreBubbles(genres: step == 0 ? draft.selectedGenres : [])
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                VStack(alignment: .leading, spacing: 0) {
                    header
                    stepContent
                        .id(step)
                        .transition(stepTransition)
                        .padding(.top, step == 0 ? 40 : 32)
                    PrimaryAction(title: step == stepCount - 1 ? "Next" : step == 2 ? "Set Goal" : "Next", action: next)
                        .padding(.top, step == 0 ? 40 : 32)
                }
                .padding(.horizontal, Spacing.md)
                .padding(.top, 24)
                .padding(.bottom, Spacing.md)
                .appear(delay: 0.05, scale: 1, offset: 24, animation: Motion.smooth)
            }
            .ignoresSafeArea(edges: .bottom)
            .gesture(edgeSwipe)
        }
        .preferredColorScheme(themeChosen ? draft.theme.colorScheme : nil)
        .animation(Motion.spring, value: draft.theme)
        .sensoryFeedback(.selection, trigger: step)
        .onChange(of: colorScheme, initial: true) { _, scheme in
            // Mirror the system appearance until the user picks a theme.
            let seeded: PersonalizationDraft.Theme = scheme == .dark ? .dark : .light
            guard !themeChosen, draft.theme != seeded else { return }
            seedingTheme = true
            draft.theme = seeded
        }
        .onChange(of: draft.theme) { _, _ in
            if seedingTheme { seedingTheme = false } else { themeChosen = true }
        }
    }

    // MARK: Header

    private var header: some View {
        VStack(alignment: .leading, spacing: 20) {
            VStack(alignment: .leading, spacing: Spacing.sm) {
                Text(Self.titles[step])
                    .font(.system(size: 20, weight: .medium))
                    .foregroundStyle(Color.Theme.foreground)
                Text(Self.subtitles[step])
                    .font(.system(size: 14))
                    .lineSpacing(2.5)
                    .foregroundStyle(Color.Theme.foreground(0.7))
                    .fixedSize(horizontal: false, vertical: true)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .id(step)
            .transition(.opacity)

            HStack(spacing: Spacing.sm) {
                ForEach(0..<stepCount, id: \.self) { index in
                    Capsule()
                        .fill(Color.Theme.foreground(index <= step ? 0.9 : 0.2))
                        .frame(height: 4)
                }
            }
            .animation(Motion.smooth, value: step)
        }
    }

    @ViewBuilder
    private var stepContent: some View {
        switch step {
        case 0: PersonalizationGenresStep(draft: $draft)
        case 1: PersonalizationHabitsStep(draft: $draft)
        case 2: PersonalizationGoalStep(draft: $draft)
        default: PersonalizationAppearanceStep(draft: $draft)
        }
    }

    /// A short cross-fade with a small slide in the direction of travel.
    private var stepTransition: AnyTransition {
        .asymmetric(
            insertion: .opacity.combined(with: .offset(x: goingForward ? 24 : -24)),
            removal: .opacity
        )
    }

    // MARK: Actions

    private var edgeSwipe: some Gesture {
        DragGesture(minimumDistance: 30)
            .onEnded { value in
                if value.startLocation.x < 28, value.translation.width > 80 { back() }
            }
    }

    private func next() {
        guard step < stepCount - 1 else { return onFinish() }
        goingForward = true
        withAnimation(Motion.smooth) { step += 1 }
    }

    private func back() {
        guard step > 0 else { return }
        goingForward = false
        withAnimation(Motion.smooth) { step -= 1 }
    }
}

extension PersonalizationDraft.Theme {
    var colorScheme: ColorScheme? {
        switch self {
        case .dark: .dark
        case .light: .light
        case .system: nil
        }
    }
}

/// 48 pt capsule button used by every step.
private struct PrimaryAction: View {
    let title: LocalizedStringKey
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 14, weight: .medium))
                .foregroundStyle(Color.Theme.primaryForeground)
                .frame(maxWidth: .infinity)
                .frame(height: 48)
                .background(Color.Theme.primary, in: Capsule())
        }
        .buttonStyle(.pressable)
    }
}

// MARK: - Shared controls

/// Native segmented control (system style), as required by the design system.
struct PersonalizationSegmented<Option: Hashable>: View {
    let options: [Option]
    @Binding var selection: Option
    let title: (Option) -> String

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

/// Elevated container used by steps two to four.
struct PersonalizationCard<Content: View>: View {
    var bottomPadding: CGFloat = Spacing.md
    @ViewBuilder var content: Content

    var body: some View {
        content
            .padding(.top, Spacing.md)
            .padding(.horizontal, Spacing.md)
            .padding(.bottom, bottomPadding)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Color.Theme.elevated, in: RoundedRectangle(cornerRadius: 28, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: 28, style: .continuous)
                    .strokeBorder(Color.Theme.border, lineWidth: 0.5)
            }
            .clipShape(RoundedRectangle(cornerRadius: 28, style: .continuous))
    }
}

/// Native slider that snaps to `step` and plays a selection haptic.
struct PersonalizationSlider: View {
    @Binding var value: Double
    var range: ClosedRange<Double> = 0...1
    var step: Double?

    var body: some View {
        Group {
            if let step {
                Slider(value: $value, in: range, step: step)
            } else {
                Slider(value: $value, in: range)
            }
        }
        .tint(Color.Theme.foreground(0.8))
        .sensoryFeedback(.selection, trigger: step == nil ? 0 : value)
    }
}

/// Native switch without a label.
struct PersonalizationSwitch: View {
    @Binding var isOn: Bool

    var body: some View {
        Toggle("", isOn: $isOn)
            .labelsHidden()
            .sensoryFeedback(.selection, trigger: isOn)
    }
}

// MARK: - Genre bubbles

/// Floating glass bubbles for the genres picked on the first step. A bubble pops
/// in when a chip is selected and out when it is deselected.
private struct GenreBubbles: View {
    let genres: [String]

    private static let slots: [(x: CGFloat, y: CGFloat, size: CGFloat)] = [
        (0, 8, 104), (-104, -40, 72), (100, -52, 76), (-118, 70, 60),
        (112, 62, 64), (-30, -96, 58), (46, 104, 56),
    ]
    private static let tints: [Color] = [
        Color(hex: 0x8B5CF6), Color(hex: 0x0EA5E9), Color(hex: 0xF59E0B), Color(hex: 0xEC4899),
        Color(hex: 0x10B981), Color(hex: 0xEF4444), Color(hex: 0x6366F1),
    ]

    var body: some View {
        let shown = Array(genres.prefix(Self.slots.count))
        ZStack {
            ForEach(Array(shown.enumerated()), id: \.element) { index, genre in
                let slot = Self.slots[index]
                let isOverflow = index == Self.slots.count - 1 && genres.count > Self.slots.count
                Group {
                    if isOverflow {
                        Text("+\(genres.count - index)")
                            .font(.system(size: slot.size * 0.3, weight: .semibold))
                            .foregroundStyle(Color.Theme.foreground)
                    } else {
                        Text(PersonalizationGenresStep.emoji(for: genre))
                            .font(.system(size: slot.size * 0.44))
                    }
                }
                .frame(width: slot.size, height: slot.size)
                .appGlass(in: Circle(), tint: Self.tints[index % Self.tints.count].opacity(0.18))
                .floating(amplitude: 6, rotation: 3, period: 4 + Double(index) * 0.6, phase: Double(index) * 0.37)
                .offset(x: slot.x, y: slot.y)
                .transition(.scale(scale: 0.3).combined(with: .opacity))
            }
        }
        .animation(Motion.pop, value: genres)
        .accessibilityHidden(true)
    }
}

#Preview("Flow") {
    PersonalizationFlowView(onFinish: {})
}

#Preview("Flow – Light") {
    PersonalizationFlowView(onFinish: {})
        .preferredColorScheme(.light)
}
