import SwiftUI
import PhotosUI

/// Post composer: growing text field, optional book or photo, Cancel / Post bar.
struct NewPostView: View {
    var onPost: (FeedPost) -> Void = { _ in }

    @Environment(\.dismiss) private var dismiss
    @State private var text = ""
    @State private var bookId: String?
    @State private var photoData: Data?
    @State private var photoItem: PhotosPickerItem?
    @State private var isPickingBook = false
    @FocusState private var isFocused: Bool

    private var canPost: Bool {
        !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || bookId != nil || photoData != nil
    }

    var body: some View {
        VStack(spacing: 0) {
            VStack(alignment: .leading, spacing: Spacing.sm) {
                HStack(alignment: .top, spacing: Spacing.sm + Spacing.xs) {
                    ProfileAvatar(symbol: FeedMock.me.avatarSymbol, image: FeedMock.me.avatarImage, size: 32)
                    TextField("What\u{2019}s on your mind?", text: $text, axis: .vertical)
                        .appFont(.lg)
                        .foregroundStyle(Color.Theme.foreground)
                        .tint(Color.Theme.foreground)
                        .focused($isFocused)
                        .lineLimit(1...12)
                        .padding(.top, 4)
                }
                attachment
                Spacer(minLength: 0)
                toolbarRow
            }
            .padding(Spacing.md)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
            .background(Color.Theme.elevated, in: RoundedRectangle(cornerRadius: Radius.xl, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: Radius.xl, style: .continuous)
                    .strokeBorder(Color.Theme.border, lineWidth: 0.5)
            }
            .padding(.horizontal, Spacing.md)
            .padding(.bottom, Spacing.md)
            .appear()
        }
        .background(Color.Theme.background)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarLeading) {
                Button("Cancel") { dismiss() }
                    .appFont(.sm).foregroundStyle(Color.Theme.foreground)
            }
            .sharedBackgroundVisibility(.hidden)
            ToolbarItem(placement: .topBarTrailing) {
                Button(action: post) {
                    Text("Post")
                        .appFont(.smMedium)
                        .foregroundStyle(Color.Theme.primaryForeground)
                        .frame(width: 68, height: 40)
                }
                .disabled(!canPost)
                .animation(.snappy, value: canPost)
            }
            .sharedBackgroundVisibility(.hidden)
        }
        .onAppear { isFocused = true }
        .onChange(of: photoItem) { _, item in
            guard let item else { return }
            Task {
                let data = try? await item.loadTransferable(type: Data.self)
                withAnimation(Motion.spring) { photoData = data; bookId = nil }
            }
        }
        .sheet(isPresented: $isPickingBook) {
            AddBookToPostView(selectedId: bookId) { id in
                withAnimation(Motion.spring) { bookId = id; photoData = nil; photoItem = nil }
            }
            .presentationDetents([.medium, .large])
            .presentationDragIndicator(.visible)
        }
    }

    @ViewBuilder private var attachment: some View {
        if let bookId {
            FeedBookCard(bookId: bookId) { withAnimation(Motion.spring) { self.bookId = nil } }
                .padding(.leading, 32 + Spacing.sm + Spacing.xs)
                .transition(.move(edge: .top).combined(with: .opacity).combined(with: .scale(scale: 0.9)))
        } else if let photoData, let image = UIImage(data: photoData) {
            Image(uiImage: image)
                .resizable().scaledToFill()
                .frame(height: 180).frame(maxWidth: .infinity)
                .clipShape(RoundedRectangle(cornerRadius: Radius.md, style: .continuous))
                .overlay(alignment: .topTrailing) {
                    GlassIconButton(systemImage: "xmark", size: 30) {
                        withAnimation(Motion.spring) { self.photoData = nil; photoItem = nil }
                    }
                    .padding(Spacing.xs)
                }
                .padding(.leading, 32 + Spacing.sm + Spacing.xs)
                .transition(.move(edge: .top).combined(with: .opacity))
        }
    }

    private var toolbarRow: some View {
        HStack(spacing: Spacing.xs) {
            ForEach(["icon-bold", "icon-italic", "icon-underline"], id: \.self) { name in
                Button {} label: { FormatIcon(name) }
            }
            Spacer()
            PhotosPicker(selection: $photoItem, matching: .images) { FormatIcon("icon-image") }
                .accessibilityLabel("Add photo")
            Button { isPickingBook = true } label: { FormatIcon("icon-book-open") }
                .accessibilityLabel("Add book")
            Button {} label: { FormatIcon("icon-map-pin") }
                .accessibilityLabel("Add location")
        }
        .buttonStyle(.pressable)
    }

    private func post() {
        var attachment: FeedAttachment?
        if let bookId { attachment = .book(bookId) } else if let photoData { attachment = .image(photoData) }
        onPost(FeedPost(author: FeedMock.me,
                        text: text.trimmingCharacters(in: .whitespacesAndNewlines),
                        dateText: "Now", attachment: attachment))
        dismiss()
    }
}

#Preview {
    NavigationStack { NewPostView() }
        .environment(MockRepository())
}

/// 14pt format / attachment glyph inside a 40pt tap target.
private struct FormatIcon: View {
    let name: String

    init(_ name: String) { self.name = name }

    var body: some View {
        Image(name)
            .renderingMode(.template)
            .resizable()
            .frame(width: 14, height: 14)
            .foregroundStyle(Color.Theme.foreground(0.6))
            .frame(width: 40, height: 40)
    }
}
