import SwiftUI

// MARK: - Card

/// Rounded surface that hosts the content of every auth step
/// (56 pt top inset, 16 pt sides and bottom, 28 pt corners, hairline border).
struct AuthCard<Content: View>: View {
    @ViewBuilder var content: Content

    var body: some View {
        content
            .padding(.top, 56)
            .padding([.horizontal, .bottom], Spacing.md)
            .frame(maxWidth: .infinity)
            .background(Color.Theme.elevated, in: RoundedRectangle(cornerRadius: 28, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: 28, style: .continuous)
                    .strokeBorder(Color.Theme.border, lineWidth: 0.5)
            }
    }
}

/// Centered title and subtitle pair at the top of a card.
struct AuthHeader: View {
    let title: LocalizedStringKey
    let message: LocalizedStringKey

    var body: some View {
        VStack(spacing: Spacing.sm) {
            Text(title)
                .font(.system(size: 20, weight: .medium))
                .foregroundStyle(Color.Theme.foreground)
            Text(message)
                .font(.system(size: 13))
                .lineSpacing(1)
                .foregroundStyle(Color.Theme.foreground(0.7))
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity)
    }
}

/// 48 pt capsule action (14 pt medium) used for the main action of every step.
struct AuthPrimaryButton<Label: View>: View {
    let action: () -> Void
    @ViewBuilder var label: Label

    var body: some View {
        Button(action: action) {
            label
                .font(.system(size: 14, weight: .medium))
                .foregroundStyle(Color.Theme.primaryForeground)
                .padding(.horizontal, 28)
                .frame(maxWidth: .infinity)
                .frame(height: 48)
                .background(Color.Theme.primary, in: Capsule())
        }
        .buttonStyle(.pressable)
    }
}

extension AuthPrimaryButton where Label == Text {
    init(_ title: LocalizedStringKey, action: @escaping () -> Void) {
        self.init(action: action) { Text(title) }
    }
}

/// 40 pt borderless text button ("Back", "Cancel").
struct AuthTextButton: View {
    let title: LocalizedStringKey
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 13, weight: .medium))
                .foregroundStyle(Color.Theme.foreground)
                .frame(maxWidth: .infinity)
                .frame(height: 40)
                .contentShape(Rectangle())
        }
        .buttonStyle(.pressable)
    }
}

// MARK: - Text field

/// Identifies a text field inside a step so focus can move between them.
enum AuthFieldID: Hashable {
    case email, password, newPassword, confirmPassword
}

/// Inset text field with focus ring, optional password reveal and inline error.
struct AuthField: View {
    let placeholder: LocalizedStringKey
    @Binding var text: String
    let id: AuthFieldID
    var focus: FocusState<AuthFieldID?>.Binding
    var isSecure = false
    var contentType: UITextContentType?
    var keyboard: UIKeyboardType = .default
    var submitLabel: SubmitLabel = .next
    var error: String?
    var onSubmit: () -> Void = {}

    @State private var revealed = false

    private var focused: Bool { focus.wrappedValue == id }

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.xs) {
            HStack(spacing: Spacing.xs) {
                field
                    .focused(focus, equals: id)
                    .textContentType(contentType)
                    .keyboardType(keyboard)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
                    .submitLabel(submitLabel)
                    .onSubmit(onSubmit)
                    .font(.system(size: 14))
                    .foregroundStyle(Color.Theme.foreground)
                    .tint(Color.Theme.foreground)

                if isSecure {
                    Button {
                        revealed.toggle()
                    } label: {
                        Group {
                            if revealed {
                                Image(systemName: "eye").font(.system(size: 14, weight: .medium))
                            } else {
                                Image("icon-eye-off").renderingMode(.template).resizable().scaledToFit()
                            }
                        }
                        .foregroundStyle(Color.Theme.foregroundMuted)
                        .frame(width: 16, height: 16)
                        .frame(width: 28, height: 28)
                    }
                    .buttonStyle(.pressable)
                    .accessibilityLabel(revealed ? "Hide password" : "Show password")
                }
            }
            .padding(.horizontal, Spacing.sm)
            .frame(height: 40)
            .background(Color.Theme.layout, in: RoundedRectangle(cornerRadius: Radius.md, style: .continuous))
            .shadow(color: Color(red: 11 / 255, green: 12 / 255, blue: 14 / 255).opacity(0.02), radius: 2, y: 1)
            .overlay {
                RoundedRectangle(cornerRadius: Radius.md, style: .continuous)
                    .strokeBorder(borderColor, lineWidth: 1)
            }
            .contentShape(Rectangle())
            .onTapGesture { focus.wrappedValue = id }
            .animation(.easeOut(duration: 0.2), value: focused)

            if let error {
                Text(error)
                    .appFont(.xs)
                    .foregroundStyle(Color.Theme.destructive)
                    .padding(.horizontal, Spacing.xs)
                    .transition(.move(edge: .top).combined(with: .opacity))
            }
        }
        .animation(Motion.spring, value: error)
    }

    @ViewBuilder private var field: some View {
        if isSecure && !revealed {
            SecureField(text: $text) { placeholderText }
        } else {
            TextField(text: $text) { placeholderText }
        }
    }

    private var placeholderText: some View {
        Text(placeholder).foregroundStyle(Color.Theme.foregroundMuted)
    }

    private var borderColor: Color {
        if error != nil { return Color.Theme.destructive.opacity(0.8) }
        return focused ? Color.Theme.foreground(0.45) : .clear
    }
}

// MARK: - Code input

/// Row of single-digit boxes backed by one hidden text field.
///
/// Typing fills boxes left to right (auto-advance), backspace walks back and
/// pasted codes are filtered to digits and trimmed to `length`.
struct CodeInput: View {
    @Binding var code: String
    var length = AuthValidation.codeLength
    var hasError = false

    @FocusState private var focused: Bool

    var body: some View {
        ZStack {
            TextField("", text: $code)
                .keyboardType(.numberPad)
                .textContentType(.oneTimeCode)
                .focused($focused)
                .opacity(0.01)
                .frame(width: 1, height: 1)
                .onChange(of: code) { _, newValue in
                    let digits = String(newValue.filter(\.isNumber).prefix(length))
                    if digits != newValue { code = digits }
                }

            HStack(spacing: Spacing.md) {
                ForEach(0..<length, id: \.self) { index in
                    box(at: index)
                }
            }
        }
        .contentShape(Rectangle())
        .onTapGesture { focused = true }
        .task {
            try? await Task.sleep(for: .milliseconds(450))
            focused = true
        }
        .sensoryFeedback(.selection, trigger: code.count)
        .modifier(Shake(trigger: hasError))
    }

    private func box(at index: Int) -> some View {
        let chars = Array(code)
        let isActive = focused && index == min(chars.count, length - 1)
        return ZStack {
            if index < chars.count {
                Text(String(chars[index]))
                    .font(.system(size: 18, weight: .medium))
                    .foregroundStyle(Color.Theme.foreground)
                    .transition(.scale(scale: 0.5).combined(with: .opacity))
            }
        }
        .frame(width: 48, height: 48)
        .background(Color.Theme.layout, in: RoundedRectangle(cornerRadius: Radius.md, style: .continuous))
        .shadow(color: Color(red: 11 / 255, green: 12 / 255, blue: 14 / 255).opacity(0.02), radius: 2, y: 1)
        .overlay {
            RoundedRectangle(cornerRadius: Radius.md, style: .continuous)
                .strokeBorder(hasError ? Color.Theme.destructive : (isActive ? Color.Theme.foreground(0.6) : .clear), lineWidth: 1.5)
        }
        .scaleEffect(isActive ? 1.06 : 1)
        .animation(Motion.pop, value: code)
        .animation(Motion.spring, value: isActive)
    }
}

/// Horizontal shake played whenever `trigger` flips to `true`.
private struct Shake: ViewModifier {
    let trigger: Bool
    @State private var amount: CGFloat = 0

    func body(content: Content) -> some View {
        content
            .offset(x: amount)
            .onChange(of: trigger) { _, isOn in
                guard isOn else { return }
                withAnimation(.linear(duration: 0.05).repeatCount(5, autoreverses: true)) { amount = 8 }
                Task {
                    try? await Task.sleep(for: .milliseconds(280))
                    withAnimation(Motion.spring) { amount = 0 }
                }
            }
    }
}

// MARK: - Terms

/// "By signing up you'll be accepted our terms and policies." with a tappable link.
struct TermsNotice: View {
    let onOpen: () -> Void

    var body: some View {
        Text(attributed)
            .font(.system(size: 12))
            .lineSpacing(1)
            .foregroundStyle(Color.Theme.foreground(0.5))
            .multilineTextAlignment(.center)
            .tint(Color.Theme.foreground(0.5))
            .environment(\.openURL, OpenURLAction { _ in
                onOpen()
                return .handled
            })
    }

    private var attributed: AttributedString {
        var text = AttributedString("By signing up you'll be accepted\nour ")
        var link = AttributedString("terms and policies.")
        link.link = URL(string: "app://terms")
        link.underlineStyle = .single
        text.append(link)
        return text
    }
}

/// Sheet with placeholder legal copy. Replace the text with your own policies.
struct TermsSheet: View {
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: Spacing.md) {
                    section("Terms of use", "Replace this text with your terms of use. It is shown from the sign-in screens.")
                    section("Privacy policy", "Replace this text with your privacy policy. Describe what data the app collects and why.")
                    section("Content", "Describe how audiobooks, subscriptions and user-generated content are handled.")
                }
                .padding(Spacing.md)
            }
            .background(Color.Theme.background)
            .navigationTitle("Terms and policies")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") { dismiss() }
                }
            }
        }
        .presentationDetents([.medium, .large])
        .presentationDragIndicator(.visible)
    }

    private func section(_ title: LocalizedStringKey, _ body: LocalizedStringKey) -> some View {
        VStack(alignment: .leading, spacing: Spacing.xs) {
            Text(title).appFont(.xlSemibold).foregroundStyle(Color.Theme.foreground)
            Text(body).appFont(.base).foregroundStyle(Color.Theme.foregroundMuted)
        }
    }
}
