import SwiftUI

/// Notification toggles in one card with a reset action.
struct NotificationSettingsView: View {
    /// Comma-separated keys of the notifications the user turned off.
    @AppStorage("notifications.disabled") private var disabledRaw = ""
    @State private var resetTick = 0

    private struct Kind: Identifiable {
        let id: String
        let title: LocalizedStringKey
    }

    private let kinds: [Kind] = [
        Kind(id: "releases", title: "New Releases"),
        Kind(id: "likes", title: "Likes & Comments"),
        Kind(id: "friends", title: "Friend Activity"),
        Kind(id: "recommendations", title: "Book Recommendations"),
        Kind(id: "daily", title: "Daily Reminders"),
        Kind(id: "progress", title: "Progress & Milestones"),
        Kind(id: "goal", title: "Reading Goal")
    ]

    private var disabled: Set<String> {
        Set(disabledRaw.split(separator: ",").map(String.init))
    }

    private func binding(for id: String) -> Binding<Bool> {
        Binding(
            get: { !disabled.contains(id) },
            set: { isOn in
                var set = disabled
                if isOn { set.remove(id) } else { set.insert(id) }
                disabledRaw = set.sorted().joined(separator: ",")
            }
        )
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Spacing.md) {
                AccountCard {
                    VStack(spacing: 0) {
                        ForEach(kinds) { kind in
                            AccountToggleRow(title: kind.title, isOn: binding(for: kind.id))
                        }
                    }
                    .padding(.horizontal, Spacing.md)
                    .padding(.vertical, Spacing.xxs)
                }
                .appear(delay: 0)

                VStack(alignment: .leading, spacing: Spacing.xs) {
                    Button {
                        withAnimation(Motion.spring) { disabledRaw = "" }
                        resetTick += 1
                    } label: {
                        Text("Reset notification settings")
                            .appFont(.base)
                            .foregroundStyle(Color.Theme.destructive)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(.horizontal, Spacing.md)
                            .frame(height: 48)
                            .background(Color.Theme.card, in: RoundedRectangle(cornerRadius: Radius.lg, style: .continuous))
                            .overlay {
                                RoundedRectangle(cornerRadius: Radius.lg, style: .continuous)
                                    .strokeBorder(Color.Theme.border, lineWidth: 0.5)
                            }
                    }
                    .buttonStyle(.pressable)
                    AccountFootnote("Reset all notifications to default.")
                }
                .appear(delay: Motion.stagger)
            }
            .padding(.horizontal, Spacing.md)
            .padding(.vertical, Spacing.sm)
        }
        .background(Color.Theme.background)
        .navigationTitle("Notifications")
        .navigationBarTitleDisplayMode(.inline)
        .sensoryFeedback(.success, trigger: resetTick)
    }
}

#Preview {
    NavigationStack { NotificationSettingsView() }
        .environment(MockRepository())
}
