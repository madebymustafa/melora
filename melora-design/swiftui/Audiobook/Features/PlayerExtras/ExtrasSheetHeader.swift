import SwiftUI

/// Wraps sheet content in a native navigation stack with an inline title and a
/// close button in the toolbar, shared by the player extras sheets.
private struct ExtrasSheetNavigation: ViewModifier {
    let title: LocalizedStringKey
    @Environment(\.dismiss) private var dismiss

    func body(content: Content) -> some View {
        NavigationStack {
            content
                .navigationTitle(title)
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .topBarTrailing) {
                        Button(role: .close) { dismiss() }
                            .accessibilityLabel("Close")
                    }
                }
        }
    }
}

extension View {
    /// Native sheet chrome: inline navigation title plus a toolbar close button.
    func extrasSheet(title: LocalizedStringKey) -> some View {
        modifier(ExtrasSheetNavigation(title: title))
    }
}
