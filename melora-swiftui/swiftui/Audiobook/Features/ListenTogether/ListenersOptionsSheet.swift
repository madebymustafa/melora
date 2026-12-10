import SwiftUI

/// Bottom sheet listing session listeners with moderation and session options.
struct ListenersOptionsSheet: View {
    @Environment(\.dismiss) private var dismiss

    let listeners: [ListenFriend]
    @Binding var options: SessionOptions
    let onRemove: (ListenFriend) -> Void
    let onLeave: () -> Void

    @Environment(MockRepository.self) private var repo
    @State private var muted: Set<String> = []

    var body: some View {
        NavigationStack {
            List {
                Section("Listening now") {
                    row(name: "You", symbol: "person.crop.circle.fill", image: repo.user?.avatarImage, tint: Color.Theme.primary, menu: false, friend: nil)
                    ForEach(listeners) { friend in
                        row(name: friend.name, symbol: friend.symbol, image: friend.image, tint: friend.tint, menu: true, friend: friend)
                    }
                }
                .listRowBackground(Color.Theme.card)

                Section("Session") {
                    Toggle("Allow reactions", isOn: $options.allowReactions)
                    Toggle("Allow messages", isOn: $options.allowMessages)
                }
                .listRowBackground(Color.Theme.card)

                Section {
                    Button(role: .destructive) { onLeave() } label: {
                        Label("Leave session", systemImage: "rectangle.portrait.and.arrow.right")
                    }
                }
                .listRowBackground(Color.Theme.card)
            }
            .scrollContentBackground(.hidden)
            .background(Color.Theme.elevated)
            .navigationTitle("Listeners")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button(role: .close) { dismiss() }
                }
            }
        }
    }

    private func row(name: String, symbol: String, image: String?, tint: Color, menu: Bool, friend: ListenFriend?) -> some View {
        HStack(spacing: Spacing.sm) {
            Avatar(image: image, symbol: symbol, size: 40)
            VStack(alignment: .leading, spacing: 2) {
                Text(name).appFont(.baseMedium).foregroundStyle(Color.Theme.foreground)
                HStack(spacing: 2) {
                    LiveDot().scaleEffect(0.6).frame(width: 12, height: 12)
                    Text(friend.map { muted.contains($0.id) } == true ? "Muted" : "Listening")
                        .appFont(.xs)
                        .foregroundStyle(Color.Theme.foregroundMuted)
                }
            }
            Spacer()
            if menu, let friend {
                Menu {
                    Button(muted.contains(friend.id) ? "Unmute" : "Mute",
                           systemImage: muted.contains(friend.id) ? "speaker.wave.2" : "speaker.slash") {
                        if muted.contains(friend.id) { muted.remove(friend.id) } else { muted.insert(friend.id) }
                    }
                    Button("Remove", systemImage: "person.badge.minus", role: .destructive) { onRemove(friend) }
                } label: {
                    Image(systemName: "ellipsis")
                        .foregroundStyle(Color.Theme.foregroundMuted)
                        .frame(width: 32, height: 32)
                }
            }
        }
    }
}

#Preview {
    @Previewable @State var options = SessionOptions()
    ListenersOptionsSheet(
        listeners: Array(ListenFriend.samples.prefix(3)),
        options: $options,
        onRemove: { _ in },
        onLeave: {}
    )
}
