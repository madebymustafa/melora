import SwiftUI

/// Searchable book picker used to attach a book to a post.
struct AddBookToPostView: View {
    @Environment(MockRepository.self) private var repo
    @Environment(\.dismiss) private var dismiss

    var selectedId: String?
    var onSelect: (String) -> Void = { _ in }

    private enum Scope: String, CaseIterable, Identifiable {
        case finished = "Finished", books = "Books", author = "Author", narrators = "Narrators", series = "Series"
        var id: Self { self }
    }

    @State private var query = ""
    @State private var scope: Scope = .finished
    @State private var choice: String?
    @FocusState private var isSearching: Bool

    private var books: [Book] {
        repo.books.filter { book in
            guard !query.isEmpty else { return true }
            let title = book.title.localizedCaseInsensitiveContains(query)
            let author = repo.author(book.authorId)?.name.localizedCaseInsensitiveContains(query) ?? false
            switch scope {
            case .books: return title
            case .author: return author
            default: return title || author
            }
        }
    }

    var body: some View {
        VStack(spacing: Spacing.md) {
            HStack(spacing: Spacing.sm) {
                HStack(spacing: Spacing.xs) {
                    KitIcon("magnifyingglass", size: 16).foregroundStyle(Color.Theme.foregroundMuted)
                    TextField("Search", text: $query)
                        .appFont(.base)
                        .focused($isSearching)
                        .submitLabel(.search)
                }
                .padding(.horizontal, Spacing.sm)
                .frame(height: 40)
                .background(Color.Theme.elevated, in: RoundedRectangle(cornerRadius: Radius.md, style: .continuous))
                .overlay { RoundedRectangle(cornerRadius: Radius.md, style: .continuous).strokeBorder(Color.Theme.border, lineWidth: 0.5) }
                Button("Cancel") { dismiss() }
                    .appFont(.sm).foregroundStyle(Color.Theme.foreground)
            }
            .padding(.horizontal, Spacing.md)
            .padding(.top, Spacing.md)

            VStack(alignment: .leading, spacing: Spacing.lg) {
                segmented
                ScrollView {
                    VStack(spacing: Spacing.sm) {
                        ForEach(Array(books.enumerated()), id: \.element.id) { index, book in
                            if index > 0 {
                                Rectangle().fill(Color.Theme.border).frame(height: 0.5).padding(.leading, 82)
                            }
                            row(book)
                                .appear(delay: Double(min(index, 6)) * Motion.stagger)
                        }
                    }
                    .padding(.bottom, Spacing.md)
                }
                .scrollIndicators(.hidden)
                .overlay {
                    if books.isEmpty { ContentUnavailableView.search(text: query) }
                }
                if choice != nil {
                    PrimaryButton("Add book") {
                        if let choice { onSelect(choice) }
                        dismiss()
                    }
                    .transition(.move(edge: .bottom).combined(with: .opacity))
                }
            }
            .padding(Spacing.md)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
            .background(Color.Theme.elevated)
            .overlay(alignment: .top) { Rectangle().fill(Color.Theme.border).frame(height: 0.5) }
        }
        .background(Color.Theme.background)
        .onAppear { choice = selectedId }
        .animation(Motion.spring, value: choice)
    }

    private var segmented: some View {
        FeedSegmented(options: Scope.allCases, title: { $0.rawValue }, selection: $scope)
    }

    private func row(_ book: Book) -> some View {
        let isChosen = choice == book.id
        return Button {
            choice = isChosen ? nil : book.id
        } label: {
            HStack(spacing: Spacing.md) {
                ZStack {
                    Circle().fill(isChosen ? Color.Theme.primary : Color.Theme.background)
                    Circle().strokeBorder(isChosen ? Color.Theme.primary : Color.Theme.border, lineWidth: 1)
                    if isChosen {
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
                        KitIcon("ellipsis", size: 12).rotationEffect(.degrees(90))
                            .foregroundStyle(Color.Theme.foreground(0.7))
                    }
                    Text(repo.author(book.authorId)?.name ?? "")
                        .appFont(.xs).foregroundStyle(Color.Theme.foreground(0.7)).lineLimit(1)
                    FeedBookStatus(book: book)
                }
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.pressable)
        .sensoryFeedback(.selection, trigger: choice)
        .accessibilityAddTraits(isChosen ? .isSelected : [])
    }
}

#Preview {
    NavigationStack { AddBookToPostView() }
        .environment(MockRepository())
}
