import SwiftUI

/// App appearance choices stored under the `"appearance"` key.
enum AppearanceOption: String, CaseIterable, Identifiable {
    case dark, light, system

    var id: String { rawValue }

    var title: LocalizedStringKey {
        switch self {
        case .dark: "Dark"
        case .light: "Light"
        case .system: "System"
        }
    }

    /// Value to pass to `.preferredColorScheme(_:)` at the app root.
    var colorScheme: ColorScheme? {
        switch self {
        case .system: nil
        case .dark: .dark
        case .light: .light
        }
    }
}

/// Appearance, accent, brightness, text size, playback skip, language and download preferences.
struct PreferencesView: View {
    @AppStorage("appearance") private var appearanceRaw = AppearanceOption.system.rawValue
    @AppStorage("preferences.accentEnabled") private var accentEnabled = true
    @AppStorage("preferences.accentIndex") private var accentIndex = 0
    @AppStorage("preferences.brightnessAuto") private var brightnessAuto = true
    @AppStorage("preferences.brightness") private var brightness = 0.5
    @AppStorage("preferences.textSize") private var textSize = 0.25
    @AppStorage("playback.skipForward") private var skipForward = 15
    @AppStorage("playback.skipBackward") private var skipBackward = 15
    @AppStorage("preferences.language") private var language = "English"
    @AppStorage("downloads.mobileData") private var mobileData = false

    private let skips = [10, 15, 30, 45, 60]
    private let languages = ["English", "Español", "Deutsch", "Français", "Türkçe"]

    /// Accent swatches (Tailwind 500 hues), two rows of eight.
    private let accents: [Color] = [
        Color(hex: 0xF43F5E), Color(hex: 0xF97316), Color(hex: 0xF59E0B), Color(hex: 0xEAB308),
        Color(hex: 0x84CC16), Color(hex: 0x22C55E), Color(hex: 0x10B981), Color(hex: 0x14B8A6),
        Color(hex: 0x06B6D4), Color(hex: 0x0EA5E9), Color(hex: 0x3B82F6), Color(hex: 0x8B5CF6),
        Color(hex: 0xA855F7), Color(hex: 0xD946EF), Color(hex: 0xEC4899), Color(hex: 0xEF4444)
    ]

    var body: some View {
        ScrollView {
            VStack(spacing: Spacing.md) {
                AccountCard {
                    VStack(spacing: 0) {
                        themeRow
                        divider
                        accentRow
                        divider
                        brightnessRow
                        divider
                        textSizeRow
                    }
                    .padding(.horizontal, Spacing.md)
                }
                .appear(delay: 0)

                AccountCard {
                    VStack(spacing: 0) {
                        menuRow("Skip Forward", selection: $skipForward, options: skips) { "\($0) Seconds" }
                        divider
                        menuRow("Skip Backward", selection: $skipBackward, options: skips) { "\($0) Seconds" }
                    }
                    .padding(.horizontal, Spacing.md)
                }
                .appear(delay: Motion.stagger)

                AccountCard {
                    VStack(spacing: 0) {
                        menuRow("Language", selection: $language, options: languages, chevron: true) { $0 }
                        divider
                        AccountToggleRow(
                            title: "Use Mobile Data for Downloads",
                            subtitle: "Allow downloads when not connected to Wi-Fi. May use mobile data and incur charges.",
                            isOn: $mobileData
                        )
                    }
                    .padding(.horizontal, Spacing.md)
                }
                .appear(delay: Motion.stagger * 2)
            }
            .padding(.horizontal, Spacing.md)
            .padding(.vertical, Spacing.sm)
        }
        .background(Color.Theme.background)
        .navigationTitle("Preferences")
        .navigationBarTitleDisplayMode(.inline)
        .preferredColorScheme((AppearanceOption(rawValue: appearanceRaw) ?? .system).colorScheme)
        .sensoryFeedback(.selection, trigger: appearanceRaw)
        .sensoryFeedback(.selection, trigger: accentIndex)
        .onChange(of: brightness) { _, value in applyBrightness(value) }
        .onChange(of: brightnessAuto) { _, auto in if !auto { applyBrightness(brightness) } }
    }

    private var divider: some View {
        Rectangle().fill(Color.Theme.border).frame(height: 0.5)
    }

    private func applyBrightness(_ value: Double) {
        guard !brightnessAuto else { return }
        UIScreen.main.brightness = CGFloat(value)
    }

    private var themeRow: some View {
        HStack {
            Text("Theme")
                .appFont(.base)
                .foregroundStyle(Color.Theme.foreground(0.7))
            Spacer()
            Picker("Theme", selection: $appearanceRaw) {
                ForEach(AppearanceOption.allCases) { Text($0.title).tag($0.rawValue) }
            }
            .pickerStyle(.segmented)
            .controlSize(.large)
            .frame(width: 190)
        }
        .frame(minHeight: 60)
    }

    private var accentRow: some View {
        VStack(spacing: Spacing.sm) {
            Toggle(isOn: $accentEnabled) {
                Text("Accent")
                    .appFont(.base)
                    .foregroundStyle(Color.Theme.foreground(0.7))
            }
            .toggleStyle(.switch)
            .sensoryFeedback(.selection, trigger: accentEnabled)

            VStack(spacing: Spacing.sm) {
                ForEach(0..<2, id: \.self) { row in
                    HStack {
                        ForEach(0..<8, id: \.self) { col in
                            let index = row * 8 + col
                            Button {
                                withAnimation(Motion.spring) { accentIndex = index }
                            } label: {
                                Circle()
                                    .fill(accents[index])
                                    .frame(width: 28, height: 28)
                                    .overlay {
                                        if accentIndex == index {
                                            LucideIcon("check", size: 16).foregroundStyle(.white)
                                        }
                                    }
                                    .overlay {
                                        if accentIndex == index {
                                            Circle().strokeBorder(.white.opacity(0.8), lineWidth: 1.5).padding(-3)
                                        }
                                    }
                            }
                            .buttonStyle(.pressable)
                            if col < 7 { Spacer(minLength: 0) }
                        }
                    }
                }
            }
            .opacity(accentEnabled ? 1 : 0.4)
            .allowsHitTesting(accentEnabled)
        }
        .padding(.vertical, Spacing.sm)
    }

    private var brightnessRow: some View {
        VStack(spacing: Spacing.xs) {
            HStack {
                Text("Brightness")
                    .appFont(.base)
                    .foregroundStyle(Color.Theme.foreground(0.7))
                Spacer()
                Text("Auto")
                    .appFont(.xs)
                    .foregroundStyle(Color.Theme.foreground(0.7))
                Toggle("Auto brightness", isOn: $brightnessAuto)
                    .labelsHidden()
                    .accessibilityLabel("Auto brightness")
                    .fixedSize()
            }
            HStack(spacing: Spacing.sm) {
                LucideIcon("sun-dim", size: 16).foregroundStyle(Color.Theme.foreground(0.7))
                Slider(value: $brightness, in: 0...1)
                    .tint(Color.Theme.foreground)
                    .disabled(brightnessAuto)
                    .opacity(brightnessAuto ? 0.6 : 1)
                LucideIcon("sun", size: 16).foregroundStyle(Color.Theme.foreground(0.7))
            }
        }
        .padding(.vertical, Spacing.sm)
    }

    private var textSizeRow: some View {
        VStack(spacing: Spacing.xs) {
            HStack {
                Text("Text Size")
                    .appFont(.base)
                    .foregroundStyle(Color.Theme.foreground(0.7))
                Spacer()
            }
            HStack(spacing: Spacing.sm) {
                LucideIcon("a-arrow-down", size: 16).foregroundStyle(Color.Theme.foreground(0.7))
                Slider(value: $textSize, in: 0...1)
                    .tint(Color.Theme.foreground)
                LucideIcon("a-arrow-up", size: 16).foregroundStyle(Color.Theme.foreground(0.7))
            }
        }
        .padding(.vertical, Spacing.sm)
    }

    private func menuRow<V: Hashable>(
        _ title: LocalizedStringKey,
        selection: Binding<V>,
        options: [V],
        chevron: Bool = false,
        label: @escaping (V) -> String
    ) -> some View {
        HStack(spacing: Spacing.xs) {
            Text(title)
                .appFont(.base)
                .foregroundStyle(Color.Theme.foreground(0.7))
            Spacer()
            Menu {
                Picker(title, selection: selection) {
                    ForEach(options, id: \.self) { Text(label($0)).tag($0) }
                }
            } label: {
                HStack(spacing: Spacing.xs) {
                    Text(label(selection.wrappedValue))
                        .appFont(.base)
                        .foregroundStyle(Color.Theme.foregroundMuted)
                    if chevron {
                        LucideIcon("chevron-right").foregroundStyle(Color.Theme.foreground(0.7))
                    }
                }
            }
        }
        .frame(minHeight: 48)
        .sensoryFeedback(.selection, trigger: selection.wrappedValue)
    }
}

#Preview {
    NavigationStack { PreferencesView() }
        .environment(MockRepository())
}
