import AuthenticationServices
import SwiftUI

/// Steps of the sign-in flow, in navigation order.
enum AuthStep: Int {
    case welcome, signIn, forgotPassword, enterCode, newPassword
}

/// Entry point of the authentication flow.
///
/// A persistent hero sits above a card whose content morphs between steps:
/// welcome, email sign-in, forgot password, code verification and new password.
/// All validation is local; `onFinish` is called after a successful sign-in.
struct AuthFlowView: View {
    var onFinish: () -> Void = {}

    @State private var step: AuthStep = .welcome
    @State private var email = ""
    @State private var showTerms = false
    @State private var notice: LocalizedStringKey?
    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        NavigationStack {
            ZStack(alignment: .bottom) {
                Color.Theme.background.ignoresSafeArea()

                // The splash artwork, dimmed behind the sheet as in the design.
                SplashView(duration: 3600)
                    .offset(y: -20)
                    .allowsHitTesting(false)
                    .ignoresSafeArea(.keyboard)

                Color(p3Dark: (0.04, 0.04, 0.04), p3Light: (0.04, 0.04, 0.04))
                    .opacity(colorScheme == .dark ? 0.8 : 0.5)
                    .ignoresSafeArea()
                    .allowsHitTesting(false)

                card
                    .padding([.horizontal, .bottom], Spacing.md)
                    .appear(delay: 0.1, scale: 0.96, offset: 40)
            }
            .ignoresSafeArea(.container, edges: .bottom)
            .toolbar(.hidden, for: .navigationBar)
            .sheet(isPresented: $showTerms) { TermsSheet() }
        }
        .sensoryFeedback(.selection, trigger: step)
    }

    private var card: some View {
        AuthCard {
            Group {
                switch step {
                case .welcome:
                    WelcomeStep(onEmail: { go(.signIn) }, onFinish: onFinish, onTerms: { showTerms = true })
                case .signIn:
                    SignInStep(email: $email, notice: notice,
                               onForgot: { go(.forgotPassword) },
                               onBack: { go(.welcome) },
                               onFinish: onFinish,
                               onTerms: { showTerms = true })
                case .forgotPassword:
                    ForgotPasswordStep(email: $email, onSend: { go(.enterCode) }, onCancel: { go(.signIn) })
                case .enterCode:
                    EnterCodeStep(email: email, onVerify: { go(.newPassword) }, onCancel: { go(.signIn) })
                case .newPassword:
                    NewPasswordStep(onDone: {
                        notice = "Password updated. Sign in with your new password."
                        go(.signIn)
                    }, onBack: { go(.enterCode) })
                }
            }
            .id(step)
            .transition(.scale(scale: 0.96).combined(with: .opacity))
        }
        .animation(Motion.spring, value: step)
    }

    private func go(_ next: AuthStep) {
        withAnimation(Motion.spring) { step = next }
    }
}

// MARK: - Welcome

private struct WelcomeStep: View {
    let onEmail: () -> Void
    let onFinish: () -> Void
    let onTerms: () -> Void

    var body: some View {
        VStack(spacing: 36) {
            AuthHeader(title: "Sign in",
                       message: "Listen, read, and share, all in one place, with your books, badges, and friends.")
                .appear(delay: 0.05)

            VStack(spacing: Spacing.lg) {
                AppleSignInButton(onSuccess: onFinish)
                TermsNotice(onOpen: onTerms)
            }
            .appear(delay: 0.13)

            VStack(spacing: 20) {
                HStack(spacing: Spacing.sm) {
                    Rectangle().fill(Color.Theme.border).frame(height: 0.5)
                    Text("or").font(.system(size: 12, weight: .medium))
                        .foregroundStyle(Color.Theme.foreground(0.7))
                    Rectangle().fill(Color.Theme.border).frame(height: 0.5)
                }
                .frame(width: 200)

                Button(action: onEmail) {
                    Text("SIGN IN WITH EMAIL")
                        .font(.system(size: 11, weight: .medium))
                        .foregroundStyle(Color.Theme.foreground(0.7))
                        .frame(maxWidth: .infinity)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.pressable)
            }
            .appear(delay: 0.21)
        }
    }
}

// MARK: - Sign in with email

private struct SignInStep: View {
    @Binding var email: String
    let notice: LocalizedStringKey?
    let onForgot: () -> Void
    let onBack: () -> Void
    let onFinish: () -> Void
    let onTerms: () -> Void

    @State private var password = ""
    @State private var emailError: String?
    @State private var passwordError: String?
    @State private var failures = 0
    @FocusState private var focus: AuthFieldID?

    var body: some View {
        VStack(spacing: 36) {
            AuthHeader(title: "Sign in",
                       message: "Listen, read, and share, all in one place, with your books, badges, and friends.")
                .appear(delay: 0.05)

            if let notice {
                Label(notice, systemImage: "checkmark.circle.fill")
                    .font(.system(size: 13))
                    .foregroundStyle(Color.Theme.successBright)
                    .multilineTextAlignment(.center)
                    .appear(delay: 0.08, animation: Motion.pop)
            }

            VStack(spacing: Spacing.lg) {
                AuthField(placeholder: "Email", text: $email, id: .email, focus: $focus,
                          contentType: .username, keyboard: .emailAddress, error: emailError) {
                    focus = .password
                }

                VStack(spacing: Spacing.sm) {
                    AuthField(placeholder: "Password", text: $password, id: .password, focus: $focus,
                              isSecure: true, contentType: .password, submitLabel: .go, error: passwordError,
                              onSubmit: submit)

                    Button("Forgot password?", action: onForgot)
                        .font(.system(size: 12))
                        .foregroundStyle(Color.Theme.foreground(0.8))
                        .frame(maxWidth: .infinity, alignment: .trailing)
                        .buttonStyle(.pressable)
                }
            }
            .appear(delay: 0.13)

            VStack(spacing: Spacing.lg) {
                AuthPrimaryButton("Sign in", action: submit)
                TermsNotice(onOpen: onTerms)
            }
            .appear(delay: 0.21)

            AuthTextButton(title: "Back", action: onBack)
                .appear(delay: 0.29)
        }
        .sensoryFeedback(.error, trigger: failures)
    }

    private func submit() {
        emailError = AuthValidation.isValidEmail(email) ? nil : "Enter a valid email address."
        passwordError = password.isEmpty ? "Enter your password." : nil
        if emailError == nil, passwordError == nil {
            focus = nil
            onFinish()
        } else {
            failures += 1
        }
    }
}

// MARK: - Forgot password

private struct ForgotPasswordStep: View {
    @Binding var email: String
    let onSend: () -> Void
    let onCancel: () -> Void

    @State private var emailError: String?
    @State private var failures = 0
    @FocusState private var focus: AuthFieldID?

    var body: some View {
        VStack(spacing: 36) {
            AuthHeader(title: "Forgot password",
                       message: "Please enter your email and we'll send you a 4-digit code.")
                .appear(delay: 0.05)

            AuthField(placeholder: "Email", text: $email, id: .email, focus: $focus,
                      contentType: .emailAddress, keyboard: .emailAddress, submitLabel: .send,
                      error: emailError, onSubmit: submit)
                .appear(delay: 0.13)

            VStack(spacing: Spacing.lg) {
                AuthPrimaryButton("Get 4-digit code", action: submit)
                AuthTextButton(title: "Cancel", action: onCancel)
            }
            .appear(delay: 0.21)
        }
        .sensoryFeedback(.error, trigger: failures)
    }

    private func submit() {
        guard AuthValidation.isValidEmail(email) else {
            emailError = "Enter a valid email address."
            failures += 1
            return
        }
        emailError = nil
        focus = nil
        onSend()
    }
}

// MARK: - Enter code

private struct EnterCodeStep: View {
    let email: String
    let onVerify: () -> Void
    let onCancel: () -> Void

    /// Any complete code is accepted in this mock flow.
    @State private var code = ""
    @State private var hasError = false

    var body: some View {
        VStack(spacing: 36) {
            AuthHeader(title: "Enter code",
                       message: "Check your email for the 4-digit code.")
                .appear(delay: 0.05)

            CodeInput(code: $code, hasError: hasError)
                .appear(delay: 0.13)
                .onChange(of: code) { _, _ in hasError = false }

            VStack(spacing: Spacing.lg) {
                AuthPrimaryButton("Verify", action: verify)
                AuthTextButton(title: "Cancel", action: onCancel)
            }
            .appear(delay: 0.21)
        }
        .sensoryFeedback(.error, trigger: hasError) { _, new in new }
    }

    private func verify() {
        if code.count == AuthValidation.codeLength {
            onVerify()
        } else {
            hasError = true
        }
    }
}

// MARK: - New password

private struct NewPasswordStep: View {
    let onDone: () -> Void
    let onBack: () -> Void

    @State private var password = ""
    @State private var confirmation = ""
    @State private var passwordError: String?
    @State private var confirmError: String?
    @State private var failures = 0
    @FocusState private var focus: AuthFieldID?

    var body: some View {
        VStack(spacing: 36) {
            AuthHeader(title: "Create password",
                       message: "Enter and confirm your new password.")
                .appear(delay: 0.05)

            VStack(spacing: Spacing.lg) {
                AuthField(placeholder: "New password", text: $password, id: .newPassword, focus: $focus,
                          isSecure: true, contentType: .newPassword, error: passwordError) {
                    focus = .confirmPassword
                }
                .appear(delay: 0.13)

                AuthField(placeholder: "Confirm new password", text: $confirmation, id: .confirmPassword, focus: $focus,
                          isSecure: true, contentType: .newPassword, submitLabel: .done, error: confirmError,
                          onSubmit: submit)
                    .appear(delay: 0.21)
            }

            VStack(spacing: Spacing.lg) {
                AuthPrimaryButton("Change Password", action: submit)
                AuthTextButton(title: "Back", action: onBack)
            }
            .appear(delay: 0.29)
        }
        .sensoryFeedback(.error, trigger: failures)
    }

    private func submit() {
        passwordError = AuthValidation.passwordIssue(password)
        confirmError = confirmation == password ? nil : "Passwords don't match."
        if passwordError == nil, confirmError == nil {
            focus = nil
            onDone()
        } else {
            failures += 1
        }
    }
}

#Preview("Auth flow") {
    AuthFlowView()
        .preferredColorScheme(.dark)
}

#Preview("Auth flow, light") {
    AuthFlowView()
        .preferredColorScheme(.light)
}
