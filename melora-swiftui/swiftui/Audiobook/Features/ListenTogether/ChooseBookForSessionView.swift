import SwiftUI

/// Sheet header: centered title with a round close button.
struct ListenSheetHeader: View {
    let title: String
    let onClose: () -> Void

    var body: some View {
        ZStack {
            Text(title)
                .appFont(.smMedium)
                .foregroundStyle(Color.Theme.foreground)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 56)
            HStack {
                Spacer()
                Button(action: onClose) {
                    KitIcon("xmark", size: 14)
                        .foregroundStyle(Color.Theme.foreground)
                        .frame(width: 40, height: 40)
                        .background(Color.Theme.card, in: Circle())
                }
                .buttonStyle(.pressable)
                .accessibilityLabel("Close")
            }
        }
        .frame(height: 56)
    }
}

/// Step one of a session: pick the book to listen to together.
struct ChooseBookForSessionView: View {
    @Environment(MockRepository.self) private var repo
    @Environment(\.dismiss) private var dismiss

    var friendName = "Anna"
    var onSearchFocus: (Bool) -> Void = { _ in }
    let onStart: (Book, [ListenFriend]) -> Void

    @State private var query = ""
    @State private var selectedID: String?
    @State private var showInvite = false
    @FocusState private var searching: Bool

    private var results: [Book] {
        guard !query.isEmpty else { return repo.books }
        return repo.books.filter {
            $0.title.localizedCaseInsensitiveContains(query)
                || (repo.author($0.authorId)?.name.localizedCaseInsensitiveContains(query) ?? false)
        }
    }

    private var selected: Book? { repo.books.first { $0.id == selectedID } }
    private var showsList: Bool { searching || selected != nil || !query.isEmpty }

    var body: some View {
        VStack(spacing: Spacing.sm) {
            ListenSheetHeader(title: "Choose a book to listen with \(friendName)") { dismiss() }
            HStack(spacing: Spacing.sm) {
                HStack(spacing: Spacing.xs) {
                    KitIcon("magnifyingglass", size: 16).foregroundStyle(Color.Theme.foregroundMuted)
                    TextField("", text: $query, prompt: Text("Search").foregroundStyle(Color.Theme.foregroundMuted))
                        .appFont(.base)
                        .focused($searching)
                        .submitLabel(.search)
                }
                .padding(.horizontal, Spacing.sm)
                .frame(height: 40)
                .background(Color.Theme.cardInner, in: RoundedRectangle(cornerRadius: Radius.md, style: .continuous))
                if searching {
                    Button("Cancel") { searching = false; query = "" }
                        .appFont(.sm).foregroundStyle(Color.Theme.foreground)
                        .transition(.move(edge: .trailing).combined(with: .opacity))
                }
            }
            .padding(.horizontal, Spacing.md)

            if showsList {
                if results.isEmpty {
                    ContentUnavailableView.search(text: query)
                } else {
                    ScrollView {
                        VStack(spacing: Spacing.sm) {
                            ForEach(Array(results.enumerated()), id: \.element.id) { index, book in
                                if index > 0 {
                                    Rectangle().fill(Color.Theme.border).frame(height: 0.5).padding(.leading, 82)
                                }
                                row(book)
                            }
                        }
                        .padding(.horizontal, Spacing.md)
                        .padding(.top, Spacing.sm)
                    }
                }
            } else {
                VStack(spacing: Spacing.sm) {
                    Image("icon-book-open").renderingMode(.template).resizable()
                        .frame(width: 32, height: 32)
                        .foregroundStyle(Color.Theme.foreground(0.6))
                    Text("Choose a book to begin listening together.")
                        .appFont(.base)
                        .foregroundStyle(Color.Theme.foreground)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            }

            Button { showInvite = true } label: {
                Text("Next")
                    .appFont(.baseMedium)
                    .foregroundStyle(selected == nil ? Color.Theme.foreground(0.6) : Color.Theme.primaryForeground)
                    .frame(maxWidth: .infinity)
                    .frame(height: 48)
                    .background(selected == nil ? Color.Theme.card : Color.Theme.primary, in: Capsule())
            }
            .buttonStyle(.pressable)
            .disabled(selected == nil)
            .padding(.horizontal, Spacing.md)
            .padding(.bottom, Spacing.xs)
        }
        .background(Color.Theme.elevated)
        .toolbar(.hidden, for: .navigationBar)
        .animation(Motion.spring, value: searching)
        .onChange(of: searching) { _, focused in onSearchFocus(focused) }
        .navigationDestination(isPresented: $showInvite) {
            if let selected {
                InviteListenersView(book: selected, friendName: friendName, onStart: onStart)
            }
        }
    }

    private func row(_ book: Book) -> some View {
        let isSelected = book.id == selectedID
        return Button {
            withAnimation(Motion.spring) { selectedID = isSelected ? nil : book.id }
        } label: {
            HStack(spacing: Spacing.md) {
                ZStack {
                    Circle().fill(isSelected ? Color.Theme.primary : Color.Theme.background)
                    Circle().strokeBorder(isSelected ? Color.Theme.primary : Color.Theme.border, lineWidth: 1)
                    if isSelected {
                        KitIcon("checkmark", size: 14).foregroundStyle(Color.Theme.primaryForeground)
                    }
                }
                .frame(width: 24, height: 24)
                BookCover(book: book, width: 64)
                VStack(alignment: .leading, spacing: Spacing.xxs) {
                    HStack {
                        Text(book.title).font(.system(size: 12, weight: .medium))
                            .foregroundStyle(Color.Theme.foreground).lineLimit(1)
                        Spacer(minLength: 0)
                        if isSelected || book.id != results.first?.id {
                            KitIcon("ellipsis", size: 12).rotationEffect(.degrees(90))
                                .foregroundStyle(Color.Theme.foreground(0.7))
                        }
                    }
                    Text(repo.author(book.authorId)?.name ?? "")
                        .appFont(.xs).foregroundStyle(Color.Theme.foreground(0.7)).lineLimit(1)
                    FeedBookStatus(book: book)
                }
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.pressable)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}

#Preview {
    NavigationStack { ChooseBookForSessionView { _, _ in } }
        .environment(MockRepository())
}
