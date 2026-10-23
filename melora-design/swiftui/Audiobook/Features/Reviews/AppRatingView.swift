import SwiftUI

/// "Enjoying your listening journey?" prompt asking for an App Store rating.
///
/// Shown as a centered dialog; see `appRatingSheet(isPresented:)`.
struct AppRatingView: View {
    let onClose: () -> Void

    @State private var rating = 5
    @State private var thanked = false

    var body: some View {
        ZStack {
            Color.black.opacity(0.6).ignoresSafeArea()
            card
                .padding(.horizontal, Spacing.xl)
        }
        .sensoryFeedback(.success, trigger: thanked)
    }

    private var card: some View {
        VStack(spacing: Spacing.lg) {
            Text(thanked ? "Thank you!" : "Enjoying your\nlistening journey?")
                .font(.system(size: 28, weight: .medium))
                .foregroundStyle(Color.Theme.foreground)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
                .contentTransition(.interpolate)

            StarRatingInput(rating: $rating, size: 34, spacing: 4,
                            filledColor: Color(hex: 0xF48B3E))

            Text(thanked
                 ? "Your feedback means a lot to us."
                 : "If you're having a good experience, would you mind rating us in the App Store? It only takes a few seconds and helps us a lot.")
                .appFont(.base)
                .foregroundStyle(Color.Theme.foreground(0.8))
                .multilineTextAlignment(.center)
                .contentTransition(.interpolate)

            VStack(spacing: Spacing.sm) {
                ExplorePillButton(title: "Rate Now", height: 48, fillsWidth: true) {
                    withAnimation(Motion.spring) { thanked = true }
                    Task {
                        try? await Task.sleep(for: .milliseconds(1100))
                        onClose()
                    }
                }
                Button("Maybe later", action: onClose)
                    .appFont(.baseMedium)
                    .foregroundStyle(Color.Theme.foreground(0.7))
                    .frame(maxWidth: .infinity)
                    .frame(height: 48)
                    .overlay(Capsule().strokeBorder(Color.Theme.border, lineWidth: 1))
                    .contentShape(Capsule())
                    .buttonStyle(.pressable)
                Button("No, Thanks", action: onClose)
                    .appFont(.baseMedium)
                    .foregroundStyle(Color.Theme.foreground)
                    .frame(height: 40)
                    .buttonStyle(.pressable)
            }
            .disabled(thanked)
            .opacity(thanked ? 0.4 : 1)
        }
        .padding(Spacing.lg)
        .frame(maxWidth: .infinity)
        .background(Color.Theme.elevated, in: RoundedRectangle(cornerRadius: Radius.xl, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: Radius.xl, style: .continuous)
                .strokeBorder(Color.Theme.border, lineWidth: 0.5)
        }
    }
}

extension View {
    /// Presents `AppRatingView` as a centered dialog over a dimmed screen.
    func appRatingSheet(isPresented: Binding<Bool>) -> some View {
        fullScreenCover(isPresented: isPresented) {
            AppRatingView(onClose: { isPresented.wrappedValue = false })
                .presentationBackground(.clear)
        }
    }
}

#Preview {
    AppRatingView(onClose: {})
        .preferredColorScheme(.dark)
}
