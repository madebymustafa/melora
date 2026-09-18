import SwiftUI

/// Full-width capsule button used for primary actions ("Next", "Start Listening").
struct PrimaryButton: View {
    let title: LocalizedStringKey
    var systemImage: String?
    let action: () -> Void

    init(_ title: LocalizedStringKey, systemImage: String? = nil, action: @escaping () -> Void) {
        self.title = title
        self.systemImage = systemImage
        self.action = action
    }

    var body: some View {
        Button(action: action) {
            HStack(spacing: Spacing.xs) {
                if let systemImage { Image(systemName: systemImage) }
                Text(title)
            }
            .appFont(.lgMedium)
            .foregroundStyle(Color.Theme.primaryForeground)
            .frame(maxWidth: .infinity)
            .frame(height: 56)
            .background(Color.Theme.primary, in: Capsule())
        }
        .buttonStyle(.pressable)
    }
}

/// Secondary capsule button with a glass background.
struct GlassButton: View {
    let title: LocalizedStringKey
    var systemImage: String?
    let action: () -> Void

    init(_ title: LocalizedStringKey, systemImage: String? = nil, action: @escaping () -> Void) {
        self.title = title
        self.systemImage = systemImage
        self.action = action
    }

    var body: some View {
        Button(action: action) {
            HStack(spacing: Spacing.xs) {
                if let systemImage { Image(systemName: systemImage) }
                Text(title)
            }
            .appFont(.lgMedium)
            .foregroundStyle(Color.Theme.foreground)
            .padding(.horizontal, Spacing.lg)
            .frame(height: 52)
        }
        .buttonStyle(.pressable)
        .appGlass(in: Capsule(), interactive: true)
    }
}
