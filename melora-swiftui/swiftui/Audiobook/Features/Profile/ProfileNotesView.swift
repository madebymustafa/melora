import SwiftUI

// MARK: - ProfileNotesView
//
// Colorful sticky notes (content of the profile's Notes tab). Long-press for star and delete.

struct ProfileNotesView: View {
    @Binding var notes: [ProfileNote]
    /// Called when a note is tapped (opens the editor).
    var onEdit: (ProfileNote) -> Void = { _ in }

    var body: some View {
        VStack(spacing: Spacing.md) {
            ForEach(notes) { note in
                ProfileNoteCard(note: note) { toggleStar(note) }
                    .contentShape(RoundedRectangle(cornerRadius: Radius.lg, style: .continuous))
                    .onTapGesture { onEdit(note) }
                    .contextMenu {
                        Button { toggleStar(note) } label: {
                            Label(note.isStarred ? "Unstar" : "Star", systemImage: note.isStarred ? "star.slash" : "star")
                        }
                        Button(role: .destructive) {
                            withAnimation(Motion.spring) { notes.removeAll { $0.id == note.id } }
                        } label: {
                            Label("Delete", systemImage: "trash")
                        }
                    }
            }
        }
        .overlay {
            if notes.isEmpty {
                ContentUnavailableView("No notes yet", systemImage: "note.text", description: Text("Jot down a thought while you listen."))
            }
        }
    }

    private func toggleStar(_ note: ProfileNote) {
        guard let index = notes.firstIndex(where: { $0.id == note.id }) else { return }
        withAnimation(Motion.spring) { notes[index].isStarred.toggle() }
    }
}

// MARK: - Card

private struct ProfileNoteCard: View {
    let note: ProfileNote
    let onToggleStar: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.sm) {
            Text(note.text)
                .appFont(.sm)
                .foregroundStyle(note.swatch.ink)
                .lineLimit(5)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.trailing, note.isStarred ? Spacing.lg : 0)
            Text(note.date, format: .dateTime.day().month(.abbreviated))
                .appFont(.xs)
                .foregroundStyle(note.swatch.ink.opacity(0.7))
        }
        .padding(Spacing.md)
        .background(note.swatch.fill, in: RoundedRectangle(cornerRadius: Radius.lg, style: .continuous))
        .overlay(alignment: .topTrailing) {
            if note.isStarred {
                Button(action: onToggleStar) {
                    Image(systemName: "star.fill")
                        .font(.system(size: 12))
                        .foregroundStyle(Color(hex: 0xB45309))
                        .frame(width: 28, height: 28)
                        .background(Color(hex: 0xFCD34D), in: Circle())
                }
                .buttonStyle(.pressable)
                .padding(Spacing.xs)
                .transition(.scale.combined(with: .opacity))
                .accessibilityLabel("Starred")
            }
        }
    }
}

// MARK: - AddNoteView

/// Editor for a new note with a color picker. Embed it in a `NavigationStack`.
struct AddNoteView: View {
    /// The note being edited, or `nil` to create a new one.
    var editing: ProfileNote? = nil
    let onSave: (ProfileNote) -> Void

    @Environment(\.dismiss) private var dismiss
    @State private var text = ""
    @State private var swatch: NoteSwatch = .yellow
    @FocusState private var isFocused: Bool

    private var trimmed: String { text.trimmingCharacters(in: .whitespacesAndNewlines) }

    var body: some View {
        VStack(spacing: Spacing.md) {
            VStack(spacing: Spacing.sm) {
                TextEditor(text: $text)
                    .focused($isFocused)
                    .scrollContentBackground(.hidden)
                    .appFont(.lg)
                    .foregroundStyle(swatch.ink)
                    .tint(swatch.ink)
                    .overlay(alignment: .topLeading) {
                        if text.isEmpty {
                            Text("What's on your mind?")
                                .appFont(.lg)
                                .foregroundStyle(swatch.ink.opacity(0.55))
                                .padding(.top, 8)
                                .padding(.leading, 5)
                                .allowsHitTesting(false)
                        }
                    }

                HStack {
                    ForEach(NoteSwatch.allCases) { option in
                        Button {
                            withAnimation(Motion.spring) { swatch = option }
                        } label: {
                            Circle()
                                .fill(option.dot)
                                .frame(width: 32, height: 32)
                                .overlay {
                                    Circle().strokeBorder(option.ink.opacity(option == swatch ? 0.6 : 0), lineWidth: 1.5)
                                }
                        }
                        .buttonStyle(.pressable)
                        .frame(maxWidth: .infinity)
                        .accessibilityLabel(Text(option.rawValue.capitalized))
                        .accessibilityAddTraits(option == swatch ? .isSelected : [])
                    }
                }
            }
            .padding(Spacing.md)
            .background(swatch.fill, in: RoundedRectangle(cornerRadius: Radius.xl, style: .continuous))
        }
        .padding(.horizontal, Spacing.md)
        .padding(.bottom, Spacing.xs)
        .background(Color.Theme.background)
        .navigationBarTitleDisplayMode(.inline)
        .sensoryFeedback(.selection, trigger: swatch)
        .toolbar {
            ToolbarItem(placement: .cancellationAction) {
                Button("Cancel") { dismiss() }
            }
            ToolbarItem(placement: .confirmationAction) {
                Button {
                    onSave(ProfileNote(id: editing?.id ?? UUID(), text: trimmed, date: editing?.date ?? .now,
                                       swatch: swatch, isStarred: editing?.isStarred ?? false))
                    dismiss()
                } label: {
                    Text("Done").fontWeight(.semibold)
                }
                .disabled(trimmed.isEmpty)
            }
        }
        .task {
            if let editing, text.isEmpty {
                text = editing.text
                swatch = editing.swatch
            }
            isFocused = true
        }
    }
}

#Preview("Notes") {
    ScrollView { ProfileNotesView(notes: .constant(ProfileNote.samples)).padding() }
        .environment(MockRepository())
}

#Preview("Add note") {
    NavigationStack { AddNoteView { _ in } }
        .environment(MockRepository())
}
