import SwiftUI

// MARK: - Shared goal building blocks

/// Native segmented control (system Liquid Glass style).
struct GoalSegmentedControl: View {
    let options: [LocalizedStringKey]
    @Binding var selection: Int

    var body: some View {
        Picker("", selection: $selection) {
            ForEach(options.indices, id: \.self) { Text(options[$0]).tag($0) }
        }
        .pickerStyle(.segmented)
        .controlSize(.large)
        .labelsHidden()
        .sensoryFeedback(.selection, trigger: selection)
    }
}

/// Glass chip that toggles between a selected and an unselected look.
struct GoalChip: View {
    let title: LocalizedStringKey
    var systemImage: String?
    var isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: Spacing.xxs) {
                if let systemImage { Image(systemName: systemImage) }
                Text(title)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
            }
            .appFont(.baseMedium)
            .foregroundStyle(isSelected ? Color.Theme.primaryForeground : Color.Theme.foreground)
            .padding(.horizontal, Spacing.sm)
            .frame(minWidth: 40, minHeight: 40)
            .background {
                if isSelected { Capsule().fill(Color.Theme.primary) }
            }
        }
        .buttonStyle(.pressable)
        .appGlass(in: Capsule(), interactive: true)
        .animation(Motion.spring, value: isSelected)
        .sensoryFeedback(.selection, trigger: isSelected)
    }
}

/// Header used by goal and parental sheets: centered title and a close button.
struct GoalSheetHeader: View {
    let title: LocalizedStringKey
    let onClose: () -> Void

    var body: some View {
        ZStack {
            Text(title)
                .appFont(.baseMedium)
                .foregroundStyle(Color.Theme.foreground)
            HStack {
                Spacer()
                GlassIconButton(systemImage: "xmark", action: onClose)
            }
        }
    }
}

extension View {
    /// Rounded card surface used by goal screens.
    func goalCard() -> some View {
        padding(Spacing.md)
            .background(Color.Theme.card, in: RoundedRectangle(cornerRadius: Radius.xl, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: Radius.xl, style: .continuous)
                    .strokeBorder(Color.Theme.border, lineWidth: 0.5)
            }
    }
}
