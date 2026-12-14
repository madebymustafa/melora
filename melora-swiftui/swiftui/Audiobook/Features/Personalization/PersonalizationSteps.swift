import SwiftUI

/// Small section label ("Choose Duration", "Theme"...).
private func sectionLabel(_ text: LocalizedStringKey) -> some View {
    Text(text)
        .font(.system(size: 13, weight: .medium))
        .foregroundStyle(Color.Theme.foreground(0.7))
}

private func divider() -> some View {
    Rectangle().fill(Color.Theme.border).frame(height: 0.5)
}

// MARK: - Step 1: Genres

/// Multi-select genre chips, three per row.
struct PersonalizationGenresStep: View {
    @Binding var draft: PersonalizationDraft

    static let rows: [[(name: String, emoji: String)]] = [
        [("Classics", "📚"), ("Sci-Fi", "🚀"), ("Mystery", "🕵️‍♂️")],
        [("Fantasy", "🐉"), ("Romance", "💖"), ("Historical", "🏰")],
        [("Non-fiction", "📖"), ("Thriller", "🔪"), ("Horror", "👻")],
        [("Poetry", "✒️"), ("Biography", "🧑‍🎤"), ("Philosophy", "🧠")],
    ]

    static var genres: [(name: String, emoji: String)] { rows.flatMap { $0 } }

    static func emoji(for name: String) -> String {
        genres.first { $0.name == name }?.emoji ?? "📚"
    }

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.sm) {
            ForEach(Array(Self.rows.enumerated()), id: \.offset) { rowIndex, row in
                HStack(spacing: Spacing.sm) {
                    ForEach(row, id: \.name) { genre in
                        chip(genre.name, emoji: genre.emoji)
                    }
                }
                .appear(delay: Double(rowIndex) * 0.04, scale: 1, offset: 6, animation: Motion.smooth)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .sensoryFeedback(.selection, trigger: draft.genres)
    }

    private func chip(_ name: String, emoji: String) -> some View {
        let isSelected = draft.genres.contains(name)
        return Button {
            withAnimation(Motion.spring) {
                if isSelected { draft.genres.remove(name) } else { draft.genres.insert(name) }
            }
        } label: {
            Text("\(name) \(emoji)")
                .font(.system(size: 14))
                .foregroundStyle(isSelected ? Color.Theme.foreground : Color.Theme.foreground(0.7))
                .lineLimit(1)
                .fixedSize()
                .padding(.horizontal, Spacing.md)
                .frame(height: 44)
                .background(Color.Theme.elevated, in: Capsule())
                .overlay {
                    Capsule().strokeBorder(isSelected ? Color.Theme.foreground(0.6) : Color.Theme.border,
                                           lineWidth: isSelected ? 1 : 0.5)
                }
        }
        .buttonStyle(.pressable)
    }
}

// MARK: - Step 2: Habits

/// Format and content-type preferences.
struct PersonalizationHabitsStep: View {
    @Binding var draft: PersonalizationDraft

    var body: some View {
        PersonalizationCard {
            VStack(alignment: .leading, spacing: 36) {
                PersonalizationSegmented(options: PersonalizationDraft.Format.allCases, selection: $draft.format) { $0.rawValue }
                PersonalizationSegmented(options: PersonalizationDraft.Kind.allCases, selection: $draft.kind) { $0.rawValue }
            }
        }
        .appear(delay: 0.02)
    }
}

// MARK: - Step 3: Goal

/// Reading goal: period or daily target with a slider.
struct PersonalizationGoalStep: View {
    @Binding var draft: PersonalizationDraft

    private let periods = [30, 90, 180, 365]
    private let minutes = [15, 30, 45, 60]

    var body: some View {
        PersonalizationCard(bottomPadding: Spacing.lg) {
            VStack(alignment: .leading, spacing: Spacing.lg) {
                PersonalizationSegmented(options: PersonalizationDraft.GoalMode.allCases, selection: $draft.goalMode) { $0.rawValue }

                if draft.goalMode == .period {
                    VStack(alignment: .leading, spacing: 10) {
                        sectionLabel("Choose Duration")
                        PersonalizationSegmented(options: periods, selection: $draft.periodDays) { "\($0) Days" }
                    }
                    .transition(.opacity.combined(with: .move(edge: .leading)))
                    GoalRange(title: "Number of Books", value: $draft.booksCount, range: 1...190)
                        .transition(.opacity.combined(with: .move(edge: .leading)))
                } else {
                    VStack(alignment: .leading, spacing: 10) {
                        sectionLabel("Minutes per Day")
                        PersonalizationSegmented(options: minutes, selection: $draft.dailyMinutes) { "\($0) min" }
                    }
                    .transition(.opacity.combined(with: .move(edge: .trailing)))
                    GoalRange(title: "Chapters per Day", value: $draft.chaptersPerDay, range: 1...10)
                        .transition(.opacity.combined(with: .move(edge: .trailing)))
                }
            }
            .animation(Motion.spring, value: draft.goalMode)
        }
        .appear(delay: 0.02)
    }
}

/// Labelled native slider with a glass value bubble just above the thumb and
/// 🐌 / 🧠 end markers.
private struct GoalRange: View {
    let title: LocalizedStringKey
    @Binding var value: Double
    let range: ClosedRange<Double>

    /// Width of the native slider thumb, used to keep the bubble centered on it.
    private let thumb: CGFloat = 38

    var body: some View {
        let fraction = (value - range.lowerBound) / (range.upperBound - range.lowerBound)
        VStack(alignment: .leading, spacing: Spacing.sm) {
            sectionLabel(title)
            PersonalizationSlider(value: $value, range: range, step: 1)
                .padding(.top, 36)
                .overlay(alignment: .topLeading) {
                    GeometryReader { proxy in
                        let center = thumb / 2 + (proxy.size.width - thumb) * fraction
                        Text(Int(value), format: .number)
                            .font(.system(size: 16, weight: .semibold))
                            .monospacedDigit()
                            .foregroundStyle(Color.Theme.foreground)
                            .contentTransition(.numericText(value: value))
                            .padding(.horizontal, 14)
                            .frame(height: 32)
                            .appGlass(in: Capsule())
                            .fixedSize()
                            .position(x: center, y: 16)
                            .animation(.snappy, value: value)
                    }
                    .allowsHitTesting(false)
                }
            HStack {
                Text("🐌")
                Spacer()
                Text("🧠")
            }
            .font(.system(size: 24))
            .frame(height: 32)
        }
    }
}

// MARK: - Step 4: Appearance

/// Theme, accent color, brightness and text size.
struct PersonalizationAppearanceStep: View {
    @Binding var draft: PersonalizationDraft

    /// Tailwind 500 accents in the order the design lays them out (two rows of eight).
    static let accents: [Color] = ([
        0xEF4444, 0xF97316, 0xF59E0B, 0xEAB308, 0x84CC16, 0x22C55E, 0x10B981, 0x14B8A6,
        0x06B6D4, 0x0EA5E9, 0x3B82F6, 0x8B5CF6, 0xA855F7, 0xD946EF, 0xEC4899, 0xF43F5E,
    ] as [UInt32]).map { Color(hex: $0) }

    var body: some View {
        PersonalizationCard(bottomPadding: Spacing.lg) {
            VStack(alignment: .leading, spacing: Spacing.md) {
                HStack(spacing: Spacing.sm) {
                    sectionLabel("Theme").frame(maxWidth: .infinity, alignment: .leading)
                    PersonalizationSegmented(options: PersonalizationDraft.Theme.allCases, selection: $draft.theme) { $0.rawValue }
                }
                .appear(delay: 0.04)

                divider()

                VStack(alignment: .leading, spacing: Spacing.sm) {
                    HStack {
                        sectionLabel("Accent").frame(maxWidth: .infinity, alignment: .leading)
                        PersonalizationSwitch(isOn: $draft.accentEnabled)
                    }
                    .padding(.vertical, Spacing.xs)
                    swatches
                        .opacity(draft.accentEnabled ? 1 : 0.35)
                        .allowsHitTesting(draft.accentEnabled)
                }
                .appear(delay: 0.08)

                divider()

                VStack(alignment: .leading, spacing: Spacing.sm) {
                    HStack(spacing: Spacing.sm) {
                        sectionLabel("Brightness").frame(maxWidth: .infinity, alignment: .leading)
                        Text("Auto").font(.system(size: 12)).foregroundStyle(Color.Theme.foreground(0.6))
                        PersonalizationSwitch(isOn: $draft.autoBrightness)
                    }
                    .padding(.bottom, Spacing.xs)
                    adjust(value: $draft.brightness, leading: ("onb-sun-dim", 20), trailing: ("onb-sun", 20))
                }
                .appear(delay: 0.12)

                divider()

                VStack(alignment: .leading, spacing: Spacing.sm) {
                    sectionLabel("Text Size").padding(.bottom, Spacing.xs)
                    adjust(value: $draft.textSize, leading: ("onb-text-smaller", 18), trailing: ("onb-text-larger", 24))
                }
                .appear(delay: 0.16)
            }
        }
        .sensoryFeedback(.selection, trigger: draft.accentIndex)
    }

    private var swatches: some View {
        LazyVGrid(columns: Array(repeating: GridItem(.fixed(28), spacing: Spacing.md), count: 8), spacing: Spacing.md) {
            ForEach(Array(Self.accents.enumerated()), id: \.offset) { index, color in
                let isSelected = draft.accentIndex == index
                Button {
                    withAnimation(Motion.spring) { draft.accentIndex = index }
                } label: {
                    Circle()
                        .fill(color)
                        .frame(width: 28, height: 28)
                        .overlay {
                            Circle().strokeBorder(Color.Theme.elevated, lineWidth: 2).opacity(isSelected ? 1 : 0)
                        }
                        .overlay {
                            Circle().stroke(color, lineWidth: 1.5).padding(-1.5).opacity(isSelected ? 1 : 0)
                        }
                        .overlay {
                            Image("icon-check").renderingMode(.template).resizable().scaledToFit()
                                .frame(width: 16, height: 16)
                                .foregroundStyle(Color(hex: 0xFAFAFA))
                                .opacity(isSelected ? 1 : 0)
                        }
                }
                .buttonStyle(.plain)
            }
        }
        .frame(maxWidth: .infinity)
        .frame(height: 73, alignment: .top)
    }

    private func adjust(value: Binding<Double>, leading: (String, CGFloat), trailing: (String, CGFloat)) -> some View {
        HStack(spacing: 20) {
            icon(leading.0, size: leading.1)
            PersonalizationSlider(value: value)
            icon(trailing.0, size: trailing.1)
        }
    }

    private func icon(_ name: String, size: CGFloat) -> some View {
        Image(name).renderingMode(.template).resizable().scaledToFit()
            .frame(width: size, height: size)
            .foregroundStyle(Color.Theme.foregroundMuted)
    }
}
