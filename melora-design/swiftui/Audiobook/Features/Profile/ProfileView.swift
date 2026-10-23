import SwiftUI

// MARK: - ProfileView
//
// The signed-in user's profile: identity header, a "now listening" bar and a card
// with Timeline, Bookshelf, Notes and Reviews tabs.

struct ProfileView: View {
    @Environment(MockRepository.self) private var repo
    @Environment(PlayerStore.self) private var player
    @Environment(\.router) private var router
    @State private var tab: ProfileTab = .timeline
    @State private var notes = ProfileNote.samples
    @State private var isAddingNote = false
    @State private var editingNote: ProfileNote?

    var body: some View {
        ScrollView {
            VStack(spacing: Spacing.md) {
                header.appear()
                Button {
                    if let book = player.book ?? repo.book("book-oblomov") { router?.push(AppRoute.bookDetail(book)) }
                } label: { nowListening }
                .buttonStyle(.pressable)
                .appear(delay: Motion.stagger)
                card.appear(delay: Motion.stagger * 2)
            }
            .padding(.horizontal, Spacing.md)
            .padding(.bottom, Spacing.xl)
        }
        .background(Color.Theme.background)
        .navigationTitle("Profile")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                NavigationLink("Edit Profile") { AccountDetailView() }
                    .appFont(.smMedium)
                    .foregroundStyle(Color.Theme.foreground)
            }
        }
        .safeAreaInset(edge: .bottom) {
            if tab == .notes { addNoteButton.transition(.move(edge: .bottom).combined(with: .opacity)) }
        }
        .animation(Motion.spring, value: tab)
        .sheet(isPresented: $isAddingNote) {
            NavigationStack {
                AddNoteView { note in
                    withAnimation(Motion.spring) { notes.insert(note, at: 0) }
                }
            }
            .presentationDetents([.large])
        }
        .sheet(item: $editingNote) { note in
            NavigationStack {
                AddNoteView(editing: note) { updated in
                    if let index = notes.firstIndex(where: { $0.id == updated.id }) {
                        withAnimation(Motion.spring) { notes[index] = updated }
                    }
                }
            }
            .presentationDetents([.large])
        }
    }

    // MARK: Header

    private var header: some View {
        VStack(spacing: Spacing.xs) {
            ProfileAvatar(symbol: repo.user?.avatarSymbol ?? "person.fill", image: repo.user?.avatarImage, size: 64, showsOnlineDot: true)

            VStack(spacing: Spacing.xxs) {
                HStack(spacing: Spacing.xxs) {
                    Text(repo.user?.name ?? "Listener")
                        .appFont(.lgMedium)
                        .foregroundStyle(Color.Theme.foreground)
                    Image(systemName: "checkmark.seal.fill")
                        .font(.system(size: 16))
                        .foregroundStyle(Color.Theme.foreground)
                }
                Text("Dostoevsky for depth, Gogol for grin.")
                    .appFont(.xs)
                    .foregroundStyle(Color.Theme.foreground(0.9))
                HStack(spacing: Spacing.sm) {
                    HStack(spacing: Spacing.xxs) {
                        LucideIcon("map-pin", size: 12)
                        Text("Italy")
                    }
                    HStack(spacing: Spacing.xxs) {
                        LucideIcon("calendar", size: 12)
                        Text("Joined July 2025")
                    }
                }
                .appFont(.xs)
                .foregroundStyle(Color.Theme.foregroundMuted)
            }

            HStack(spacing: Spacing.xs) {
                followChip(value: 149, label: "Followers")
                followChip(value: 311, label: "Following")
            }
            .padding(.top, Spacing.xxs)
        }
        .frame(maxWidth: .infinity)
        .padding(.top, Spacing.xs)
    }

    private func followChip(value: Int, label: LocalizedStringKey) -> some View {
        HStack(spacing: Spacing.xxs) {
            ProfileCountText(value: value)
            Text(label)
        }
        .appFont(.xsMedium)
        .foregroundStyle(Color.Theme.foreground)
        .padding(.horizontal, Spacing.xs)
        .frame(height: 24)
        .background(Color.Theme.card, in: Capsule())
        .overlay { Capsule().strokeBorder(Color.Theme.border, lineWidth: 0.5) }
    }

    // MARK: Now listening

    private var nowListening: some View {
        let book = player.book ?? repo.book("book-oblomov") ?? repo.books.first
        let author = book.flatMap { repo.author($0.authorId)?.name } ?? ""
        return HStack(spacing: Spacing.xs) {
            LucideIcon("headphones", size: 12)
            Text("Now Listening: \u{201C}\(book?.title ?? "")\u{201D} by \(author)")
                .lineLimit(1)
            Spacer(minLength: 0)
            LucideIcon("chevron-right", size: 14)
        }
        .appFont(.xs)
        .foregroundStyle(Color.Theme.foreground(0.7))
        .padding(.horizontal, Spacing.md)
        .frame(height: 32)
        .background(Color.Theme.card, in: Capsule())
        .overlay { Capsule().strokeBorder(Color.Theme.border, lineWidth: 0.5) }
    }

    // MARK: Tabs card

    private var card: some View {
        VStack(spacing: Spacing.lg) {
            ProfileSegmentedControl(options: ProfileTab.allCases, title: { $0.title }, selection: $tab)
            Group {
                switch tab {
                case .timeline: ProfileTimelineView()
                case .bookshelf: ProfileBookshelfView()
                case .notes: ProfileNotesView(notes: $notes, onEdit: { editingNote = $0 })
                case .reviews: ProfileReviewsView()
                }
            }
            .transition(.opacity)
        }
        .padding(Spacing.md)
        .background(Color.Theme.card, in: RoundedRectangle(cornerRadius: Radius.lg, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: Radius.lg, style: .continuous)
                .strokeBorder(Color.Theme.border, lineWidth: 0.5)
        }
    }

    private var addNoteButton: some View {
        Button { isAddingNote = true } label: {
            HStack(spacing: Spacing.xs) {
                LucideIcon("pen-line", size: 16)
                Text("Add Note").appFont(.smMedium)
            }
            .foregroundStyle(Color.Theme.foreground)
            .padding(.horizontal, Spacing.lg)
            .frame(height: 44)
        }
        .buttonStyle(.pressable)
        .appGlass(in: Capsule(), interactive: true)
        .padding(.bottom, Spacing.xs)
    }
}

/// The profile card's tabs.
enum ProfileTab: CaseIterable, Hashable {
    case timeline, bookshelf, notes, reviews

    var title: LocalizedStringKey {
        switch self {
        case .timeline: "Timeline"
        case .bookshelf: "Bookshelf"
        case .notes: "Notes"
        case .reviews: "Reviews"
        }
    }
}

// MARK: - Timeline

/// The user's activity feed: a finished-book post, a photo post and an achievement.
struct ProfileTimelineView: View {
    @Environment(MockRepository.self) private var repo

    var body: some View {
        VStack(spacing: 0) {
            activity(time: "15:24", liked: true, bookmarks: 2) {
                Text("Finished reading ") + Text("War and Peace").bold() + Text(" by ") + Text("Leo Tolstoy").bold() + Text(".")
            }
            divider
            activity(time: "Yesterday", liked: false, bookmarks: 2) {
                Text("Halfway through 1984 and I\u{2019}m both hooked and uncomfortable\u{2026} in a good way. \u{1F605}")
            } media: {
                Image("profile-post-photo")
                    .resizable()
                    .scaledToFill()
                    .frame(maxWidth: .infinity)
                    .frame(height: 339)
                    .clipShape(RoundedRectangle(cornerRadius: Radius.md, style: .continuous))
                    .padding(.top, Spacing.xs)
            }
            divider
            activity(time: "Jul 27", liked: true, bookmarks: 2) {
                EmptyView().frame(height: 0)
            } media: {
                HStack(spacing: Spacing.xs) {
                    BadgeArt(badge: .nightOwl, size: 72)
                    Text("\u{201C}Achieved the Night Owl milestone for staying up late with a book.\u{201D}")
                        .appFont(.sm)
                        .foregroundStyle(Color.Theme.foreground(0.7))
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
                .padding(Spacing.xs)
                .background(Color.Theme.cardInner, in: RoundedRectangle(cornerRadius: Radius.md, style: .continuous))
            }
        }
    }

    private var divider: some View {
        Rectangle().fill(Color.Theme.border).frame(height: 0.5).padding(.leading, 44).padding(.vertical, Spacing.md)
    }

    private func activity<Body: View, Media: View>(
        time: LocalizedStringKey,
        liked: Bool,
        bookmarks: Int,
        @ViewBuilder text: () -> Body,
        @ViewBuilder media: () -> Media = { EmptyView() }
    ) -> some View {
        HStack(alignment: .top, spacing: Spacing.sm) {
            Avatar(image: repo.user?.avatarImage, symbol: repo.user?.avatarSymbol ?? "person.fill", size: 28)
            VStack(alignment: .leading, spacing: Spacing.xs) {
                HStack(spacing: Spacing.xs) {
                    Text(repo.user?.name ?? "Listener")
                        .appFont(.xsMedium)
                        .foregroundStyle(Color.Theme.foreground(0.9))
                    Spacer()
                    Text(time)
                        .appFont(.xs)
                        .foregroundStyle(Color.Theme.foregroundMuted)
                    LucideIcon("ellipsis", size: 14).foregroundStyle(Color.Theme.foreground(0.7))
                }
                text()
                    .appFont(.base)
                    .foregroundStyle(Color.Theme.foreground(0.9))
                media()
                ProfileActionsRow(comments: 3, likes: 18, isLiked: liked, bookmarks: bookmarks)
                    .padding(.top, Spacing.xxs)
            }
        }
    }
}

/// Comment, like, bookmark and share counters under a post or review.
struct ProfileActionsRow: View {
    let comments: Int
    let likes: Int
    var isLiked = false
    let bookmarks: Int

    var body: some View {
        HStack(spacing: 0) {
            item(icon: AnyView(LucideIcon("message-circle", size: 16)), count: comments)
            item(icon: AnyView(likeIcon), count: likes)
            item(icon: AnyView(LucideIcon("bookmark", size: 16)), count: bookmarks)
            Image("icon-share-small")
                .renderingMode(.template)
                .resizable()
                .frame(width: 16, height: 16)
        }
        .appFont(.xs)
        .foregroundStyle(Color.Theme.foreground(0.7))
    }

    @ViewBuilder
    private var likeIcon: some View {
        if isLiked {
            Image(systemName: "heart.fill").font(.system(size: 14)).foregroundStyle(Color(p3Dark: (0.88, 0.12, 0.32), p3Light: (0.88, 0.12, 0.32)))
        } else {
            LucideIcon("heart", size: 16)
        }
    }

    private func item(icon: AnyView, count: Int) -> some View {
        HStack(spacing: Spacing.xxs) {
            icon
            Text("\(count)")
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

#Preview {
    NavigationStack { ProfileView() }
        .environment(MockRepository())
}
