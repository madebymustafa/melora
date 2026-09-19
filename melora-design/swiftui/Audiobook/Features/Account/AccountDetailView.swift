import SwiftUI

/// Edit name and email, change password, delete account.
struct AccountDetailView: View {
    @Environment(MockRepository.self) private var repo
    @Environment(\.dismiss) private var dismiss

    @State private var name = ""
    @State private var email = "hello@example.com"
    @State private var confirmDelete = false
    @FocusState private var focus: Field?

    private enum Field { case name, email }

    var body: some View {
        ScrollView {
            VStack(spacing: 48) {
                AccountCard {
                    VStack(spacing: 0) {
                        field("Name", text: $name, focus: .name, content: .name)
                        divider
                        field("Email", text: $email, focus: .email, content: .emailAddress)
                        divider
                        NavigationLink { ChangePasswordView() } label: {
                            HStack {
                                Text("Change Password")
                                    .appFont(.base)
                                    .foregroundStyle(Color.Theme.foreground(0.7))
                                Spacer()
                                LucideIcon("chevron-right")
                                    .foregroundStyle(Color.Theme.foreground(0.7))
                            }
                            .frame(minHeight: 48)
                            .contentShape(Rectangle())
                        }
                        .buttonStyle(.pressable)
                    }
                    .padding(.horizontal, Spacing.md)
                }
                .appear(delay: 0)

                AccountCard {
                    VStack(alignment: .leading, spacing: Spacing.sm) {
                        Text("Permanently remove your account and all data. This action cannot be undone.")
                            .appFont(.xs)
                            .foregroundStyle(Color.Theme.foregroundMuted)
                        Button { confirmDelete = true } label: {
                            Text("Delete Account")
                                .appFont(.smMedium)
                                .foregroundStyle(Color.Theme.destructive)
                                .padding(.horizontal, Spacing.md)
                                .frame(height: 36)
                                .background(Color.Theme.destructive.opacity(0.14), in: Capsule())
                        }
                        .buttonStyle(.pressable)
                    }
                    .padding(Spacing.md)
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
                .appear(delay: Motion.stagger)
            }
            .padding(.horizontal, Spacing.md)
            .padding(.vertical, Spacing.sm)
        }
        .scrollDismissesKeyboard(.interactively)
        .background(Color.Theme.background)
        .navigationTitle("Account")
        .navigationBarTitleDisplayMode(.inline)
        .confirmationDialog("Delete your account?", isPresented: $confirmDelete, titleVisibility: .visible) {
            Button("Delete Account", role: .destructive) { dismiss() }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("All your data will be permanently removed.")
        }
        .sensoryFeedback(.warning, trigger: confirmDelete) { _, new in new }
        .task {
            if name.isEmpty { name = repo.user?.name ?? "" }
        }
    }

    private var divider: some View {
        Rectangle().fill(Color.Theme.border).frame(height: 0.5)
    }

    private func field(_ title: LocalizedStringKey, text: Binding<String>, focus target: Field, content: UITextContentType) -> some View {
        HStack(spacing: Spacing.sm) {
            Text(title)
                .appFont(.base)
                .foregroundStyle(Color.Theme.foreground(0.7))
            TextField("", text: text)
                .appFont(.base)
                .foregroundStyle(Color.Theme.foregroundMuted)
                .multilineTextAlignment(.trailing)
                .textContentType(content)
                .keyboardType(target == .email ? .emailAddress : .default)
                .textInputAutocapitalization(target == .email ? .never : .words)
                .autocorrectionDisabled(target == .email)
                .focused($focus, equals: target)
                .submitLabel(.done)
                .onSubmit { focus = nil }
        }
        .frame(minHeight: 48)
        .contentShape(Rectangle())
        .onTapGesture { focus = target }
    }
}

/// Mock change-password form.
private struct ChangePasswordView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var current = ""
    @State private var new = ""
    @State private var confirm = ""
    @State private var doneTick = 0

    private var isValid: Bool { !current.isEmpty && new.count >= 8 && new == confirm }

    var body: some View {
        ScrollView {
            VStack(spacing: Spacing.md) {
                AccountCard {
                    secure("Current", text: $current)
                    AccountDivider()
                    secure("New", text: $new)
                    AccountDivider()
                    secure("Confirm", text: $confirm)
                }
                AccountFootnote("Use at least 8 characters.")
                    .frame(maxWidth: .infinity, alignment: .leading)
                PrimaryButton("Update Password") {
                    doneTick += 1
                    dismiss()
                }
                .opacity(isValid ? 1 : 0.4)
                .disabled(!isValid)
            }
            .padding(Spacing.md)
        }
        .background(Color.Theme.background)
        .navigationTitle("Change Password")
        .navigationBarTitleDisplayMode(.inline)
        .sensoryFeedback(.success, trigger: doneTick)
    }

    private func secure(_ title: LocalizedStringKey, text: Binding<String>) -> some View {
        HStack {
            Text(title).appFont(.base).foregroundStyle(Color.Theme.foreground)
            SecureField("", text: text)
                .appFont(.base)
                .multilineTextAlignment(.trailing)
                .textContentType(.password)
        }
        .padding(.horizontal, Spacing.md)
        .frame(minHeight: 52)
    }
}

#Preview {
    NavigationStack { AccountDetailView() }
        .environment(MockRepository())
}
