import SwiftUI

/// Color tag attached to a bookmark.
enum BookmarkTag: String, CaseIterable, Identifiable {
    case favorite, funny, insight, quote

    var id: String { rawValue }

    var title: LocalizedStringKey {
        switch self {
        case .favorite: "Favorite"
        case .funny: "Funny"
        case .insight: "Insight"
        case .quote: "Quote"
        }
    }

    var color: Color {
        switch self {
        case .favorite: Color.Theme.destructive
        case .funny: Color.Theme.warning
        case .insight: Color.Theme.successBright
        case .quote: Color.Theme.foregroundMuted
        }
    }
}

/// A saved moment inside a book.
struct PlayerBookmark: Identifiable, Hashable {
    let id = UUID()
    var chapterIndex: Int
    /// Seconds from the start of the chapter.
    var time: Double
    var note: String
    var tag: BookmarkTag
}

/// Lists the bookmarks of the current book. Tapping one jumps to that moment.
struct BookmarksSheet: View {
    var startEmpty = false

    @Environment(PlayerStore.self) private var player
    @Environment(MockRepository.self) private var repo
    @Environment(\.dismiss) private var dismiss

    @State private var bookmarks: [PlayerBookmark] = []
    @State private var didLoad = false
    @State private var showAdd = false
    @State private var seekTrigger = 0

    private var book: Book? { player.book ?? repo.books.first }

    var body: some View {
        VStack(spacing: Spacing.md) {
            if bookmarks.isEmpty {
                emptyState
            } else {
                list
            }

            Button { showAdd = true } label: {
                Text("Add Bookmark")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundStyle(Color.Theme.primaryForeground)
                    .frame(maxWidth: .infinity)
                    .frame(height: 48)
                    .background(Color.Theme.primary, in: Capsule())
            }
            .buttonStyle(.pressable)
        }
        .padding(.horizontal, Spacing.md)
        .padding(.bottom, Spacing.md)
        .extrasSheet(title: "Bookmarks")
        .presentationDetents(bookmarks.isEmpty ? [.height(420)] : [.medium, .large])
        .presentationDragIndicator(.visible)
        .animation(Motion.spring, value: bookmarks)
        .sensoryFeedback(.selection, trigger: seekTrigger)
        .sensoryFeedback(.success, trigger: bookmarks.count)
        .sheet(isPresented: $showAdd) {
            AddBookmarkSheet(timestamp: currentTimestamp) { note, tag in
                add(note: note, tag: tag)
            }
        }
        .task {
            guard !didLoad else { return }
            didLoad = true
            if !startEmpty, let book { bookmarks = Self.mock(for: book) }
        }
    }

    // MARK: Content

    private var list: some View {
        List {
            ForEach(bookmarks) { bookmark in
                Button { jump(to: bookmark) } label: { row(bookmark) }
                    .buttonStyle(.plain)
                    .listRowBackground(Color.clear)
                    .listRowInsets(EdgeInsets())
                    .listRowSeparatorTint(Color.Theme.border)
            }
            .onDelete { bookmarks.remove(atOffsets: $0) }
        }
        .listStyle(.plain)
        .scrollContentBackground(.hidden)
    }

    private func row(_ bookmark: PlayerBookmark) -> some View {
        HStack(alignment: .top, spacing: Spacing.sm) {
            KitIcon("bookmark", size: 20)
                .foregroundStyle(Color.Theme.foreground(0.8))
                .padding(.top, 2)
            VStack(alignment: .leading, spacing: Spacing.xs) {
                Text(bookmark.note.isEmpty ? chapterTitle(bookmark) : bookmark.note)
                    .font(.system(size: 14))
                    .foregroundStyle(Color.Theme.foreground)
                    .multilineTextAlignment(.leading)
                Text(DurationFormat.clock(bookmark.time))
                    .font(.system(size: 12))
                    .monospacedDigit()
                    .foregroundStyle(Color.Theme.foreground(0.6))
            }
            Spacer(minLength: 0)
        }
        .padding(.vertical, Spacing.md)
        .contentShape(Rectangle())
    }

    private var emptyState: some View {
        VStack(spacing: Spacing.xxs) {
            Spacer(minLength: 0)
            Image("bookmarks-empty")
                .resizable()
                .scaledToFit()
                .frame(width: 342)
                .padding(.bottom, Spacing.lg)
            Text("You don't have any bookmarks")
                .font(.system(size: 14, weight: .medium))
            Text("Save your favorite moments to revisit anytime.")
                .font(.system(size: 12))
                .foregroundStyle(Color.Theme.foreground(0.6))
                .multilineTextAlignment(.center)
            Spacer(minLength: 0)
        }
        .frame(maxWidth: .infinity)
    }

    // MARK: Actions

    private var currentTimestamp: (chapter: Int, time: Double) {
        (player.chapterIndex, player.currentTime)
    }

    private func add(note: String, tag: BookmarkTag) {
        let item = PlayerBookmark(
            chapterIndex: currentTimestamp.chapter,
            time: currentTimestamp.time,
            note: note,
            tag: tag
        )
        bookmarks.insert(item, at: 0)
    }

    private func jump(to bookmark: PlayerBookmark) {
        seekTrigger += 1
        if bookmark.chapterIndex != player.chapterIndex {
            player.selectChapter(bookmark.chapterIndex)
            Task {
                try? await Task.sleep(for: .milliseconds(400))
                player.seek(to: bookmark.time)
            }
        } else {
            player.seek(to: bookmark.time)
        }
        dismiss()
    }

    private func chapterTitle(_ bookmark: PlayerBookmark) -> String {
        guard let chapters = book?.chapters, chapters.indices.contains(bookmark.chapterIndex) else { return "" }
        return chapters[bookmark.chapterIndex].title
    }

    private static func mock(for book: Book) -> [PlayerBookmark] {
        let last = max(0, book.chapters.count - 1)
        let samples: [(Int, Double, String, BookmarkTag)] = [
            (0, 765, "His morning laziness is just too real.", .favorite),
            (1, 2230, "Zakhar cracks me up here. \u{1F605}", .funny),
            (2, 4462, "He's finally talking about love.", .insight),
            (3, 7508, "That childhood dream scene is beautiful.", .quote),
            (4, 12171, "Wow... this letter hits hard.", .favorite),
        ]
        return samples.map { PlayerBookmark(chapterIndex: min($0.0, last), time: $0.1, note: $0.2, tag: $0.3) }
    }
}

#Preview("Bookmarks") {
    Color.clear.sheet(isPresented: .constant(true)) { BookmarksSheet() }
        .environment(MockRepository()).environment(PlayerStore())
}

#Preview("Empty") {
    Color.clear.sheet(isPresented: .constant(true)) { BookmarksSheet(startEmpty: true) }
        .environment(MockRepository()).environment(PlayerStore())
}
