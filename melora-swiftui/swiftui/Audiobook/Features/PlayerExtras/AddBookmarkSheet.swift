import SwiftUI

/// Captures a note for the current playback position.
struct AddBookmarkSheet: View {
    /// Playback position to save: chapter index and seconds within the chapter.
    var timestamp: (chapter: Int, time: Double) = (0, 0)
    let onSave: (_ note: String, _ tag: BookmarkTag) -> Void

    @Environment(\.dismiss) private var dismiss
    @State private var note = ""
    @State private var saved = false
    @FocusState private var focused: Bool

    var body: some View {
        VStack(spacing: Spacing.md) {
            TextField("Note this moment...", text: $note, axis: .vertical)
                .font(.system(size: 14))
                .focused($focused)
                .submitLabel(.done)
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)

            Button { save() } label: {
                Text("Add Bookmark")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundStyle(Color.Theme.foreground)
                    .frame(maxWidth: .infinity)
                    .frame(height: 48)
                    .overlay(Capsule().strokeBorder(Color.Theme.border, lineWidth: 1))
            }
            .buttonStyle(.pressable)
        }
        .padding(Spacing.md)
        .extrasSheet(title: "")
        .presentationDetents([.height(250)])
        .presentationDragIndicator(.visible)
        .sensoryFeedback(.success, trigger: saved)
        .onAppear { focused = true }
    }

    private func save() {
        guard !saved else { return }
        saved = true
        onSave(note.trimmingCharacters(in: .whitespacesAndNewlines), .favorite)
        Task {
            try? await Task.sleep(for: .milliseconds(300))
            dismiss()
        }
    }
}

#Preview {
    Color.clear.sheet(isPresented: .constant(true)) { AddBookmarkSheet(timestamp: (0, 765)) { _, _ in } }
        .environment(MockRepository()).environment(PlayerStore())
}
