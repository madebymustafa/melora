import SwiftUI

/// "Sign in with Apple" styled like the kit's primary button.
///
/// The kit signs in with mock data, so tapping it continues straight into the app.
/// To add real Sign in with Apple, enable the *Sign in with Apple* capability and
/// run an `ASAuthorizationController` request (`ASAuthorizationAppleIDProvider`)
/// here, calling `onSuccess` from its delegate's success callback.
struct AppleSignInButton: View {
    var onSuccess: () -> Void

    var body: some View {
        Button(action: onSuccess) {
            HStack(spacing: Spacing.xs) {
                Image(systemName: "apple.logo").font(.system(size: 14))
                Text("Sign in with Apple")
            }
            .font(.system(size: 14, weight: .medium))
            .foregroundStyle(Color.Theme.primaryForeground)
            .padding(.horizontal, 28)
            .frame(height: 48)
            .background(Color.Theme.primary, in: Capsule())
        }
        .buttonStyle(.pressable)
        .accessibilityLabel("Sign in with Apple")
    }
}
