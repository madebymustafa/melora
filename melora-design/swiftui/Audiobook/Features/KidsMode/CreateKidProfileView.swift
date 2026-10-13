import SwiftUI

/// Sheet to create a child profile: picture, name and age range.
struct CreateKidProfileView: View {
    var onCreate: (KidProfile) -> Void = { _ in }
    @Environment(\.dismiss) private var dismiss

    @State private var name = ""
    @State private var age: KidAgeRange?
    @FocusState private var nameFocused: Bool

    private var canCreate: Bool { !name.trimmingCharacters(in: .whitespaces).isEmpty && age != nil }

    var body: some View {
        ScrollView {
            VStack(spacing: Spacing.lg) {
                GoalSheetHeader(title: "Create Profile") { dismiss() }

                VStack(spacing: Spacing.xs) {
                    KidAvatarView(size: 64)
                    Text("Add Profile Picture")
                        .appFont(.xs)
                        .foregroundStyle(Color.Theme.foreground(0.7))
                }

                VStack(spacing: Spacing.md) {
                    TextField("", text: $name, prompt: Text("Name").foregroundStyle(Color.Theme.foreground(0.7)))
                        .appFont(.sm)
                        .focused($nameFocused)
                        .submitLabel(.done)
                        .padding(.horizontal, Spacing.md)
                        .frame(height: 40)
                        .background(Color.Theme.cardInner, in: RoundedRectangle(cornerRadius: Radius.md, style: .continuous))

                    Menu {
                        Picker("Age", selection: $age) {
                            ForEach(KidAgeRange.allCases) { Text($0.rawValue).tag(Optional($0)) }
                        }
                    } label: {
                        HStack {
                            Text(age?.rawValue ?? "Age")
                                .foregroundStyle(age == nil ? Color.Theme.foreground(0.7) : Color.Theme.foreground)
                            Spacer()
                            LucideIcon("chevron-down", size: 16).foregroundStyle(Color.Theme.foreground(0.7))
                        }
                        .appFont(.sm)
                        .padding(.horizontal, Spacing.md)
                        .frame(height: 40)
                        .background(Color.Theme.cardInner, in: RoundedRectangle(cornerRadius: Radius.md, style: .continuous))
                    }
                }

                VStack(spacing: Spacing.sm) {
                    Button {
                        onCreate(KidProfile(name: name.trimmingCharacters(in: .whitespaces), ageRange: age ?? .kid))
                        dismiss()
                    } label: {
                        Text("Create Profile")
                            .appFont(.smMedium)
                            .foregroundStyle(Color.Theme.primaryForeground)
                            .frame(maxWidth: .infinity)
                            .frame(height: 48)
                            .background(Color.Theme.primary, in: Capsule())
                            .opacity(canCreate ? 1 : 0.5)
                    }
                    .buttonStyle(.pressable)
                    .disabled(!canCreate)
                    Button("Cancel") { dismiss() }
                        .appFont(.smMedium)
                        .foregroundStyle(Color.Theme.foreground)
                        .frame(height: 40)
                }
            }
            .padding(Spacing.md)
        }
        .scrollBounceBehavior(.basedOnSize)
        .background(Color.Theme.elevated)
        .presentationDetents([.height(480), .large])
        .presentationDragIndicator(.hidden)
    }
}

#Preview {
    Color.Theme.background
        .sheet(isPresented: .constant(true)) { CreateKidProfileView() }
        .environment(MockRepository())
}
