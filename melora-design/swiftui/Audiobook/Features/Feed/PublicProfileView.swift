import SwiftUI

/// Another reader's profile: header, follow button and timeline / bookshelf / reviews.
struct PublicProfileView: View {
    @Environment(MockRepository.self) private var repo
    let user: FeedUser

    private enum Tab: Hashable { case timeline, bookshelf, reviews }

    @State private var tab: Tab = .timeline
    @State private var isFollowing = false
    @State private var showsListenTogether = false
    @State private var posts: [FeedPost]

    init(user: FeedUser) {
        self.user = user
        let own = FeedMock.posts().filter { $0.author.id == user.id }
        _posts = State(initialValue: Self.styled(own.isEmpty ? Self.fallbackPosts(for: user) : own, for: user))
    }

    private static func fallbackPosts(for user: FeedUser) -> [FeedPost] {
        FeedMock.posts().prefix(3).map {
            FeedPost(author: user, text: $0.text, dateText: $0.dateText, attachment: $0.attachment,
                     likes: $0.likes, comments: $0.comments, saves: $0.saves, isLiked: $0.isLiked)
        }
    }

    /// Timeline rows use the profile portrait and hide the verified badge, as in the design.
    private static func styled(_ posts: [FeedPost], for user: FeedUser) -> [FeedPost] {
        var author = user
        author.avatarImage = user.profileImage ?? user.avatarImage
        author.showsBadgeOnPosts = false
        return posts.map { post in
            var copy = post
            copy = FeedPost(id: post.id, author: author, text: post.text, dateText: post.dateText,
                            attachment: post.attachment, likes: post.likes, comments: post.comments,
                            saves: post.saves, isLiked: post.isLiked, isSaved: post.isSaved)
            return copy
        }
    }

    var body: some View {
        ScrollView {
            VStack(spacing: Spacing.lg) {
                header
                if let id = user.nowListeningBookId, let book = repo.book(id) { nowListening(book) }
                ListenTogetherButton { showsListenTogether = true }
                    .appear(delay: Motion.stagger * 5)
                panel
                    .appear(delay: Motion.stagger * 6)
            }
            .padding(.horizontal, Spacing.md)
            .padding(.top, Spacing.sm)
            .padding(.bottom, Spacing.xl)
        }
        .refreshable { try? await Task.sleep(for: .seconds(1)) }
        .background(Color.Theme.background)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarLeading) {
                Text("Feed").appFont(.xlSemibold).foregroundStyle(Color.Theme.foreground).fixedSize()
            }
            .sharedBackgroundVisibility(.hidden)
            ToolbarItem(placement: .topBarTrailing) {
                Button {} label: {
                    KitIcon("ellipsis", size: 14).rotationEffect(.degrees(90))
                        .foregroundStyle(Color.Theme.foreground)
                        .frame(width: 40, height: 40)
                }
                .accessibilityLabel("More")
            }
            .sharedBackgroundVisibility(.hidden)
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    withAnimation(Motion.spring) { isFollowing.toggle() }
                } label: {
                    HStack(spacing: Spacing.xs) {
                        KitIcon(isFollowing ? "checkmark" : "plus", size: 14)
                        Text(isFollowing ? "Following" : "Follow")
                    }
                    .appFont(.smMedium)
                    .foregroundStyle(Color.Theme.primaryForeground)
                    .padding(.horizontal, Spacing.md)
                    .frame(height: 34)
                }
                .buttonStyle(.pressable)
                .sensoryFeedback(.success, trigger: isFollowing)
            }
            .sharedBackgroundVisibility(.hidden)
        }
        .feedDestinations()
        .fullScreenCover(isPresented: $showsListenTogether) {
            NavigationStack {
                ListenTogetherView(friendName: user.name.components(separatedBy: " ").first ?? "Anna",
                                   closesWhenCancelled: true)
            }
        }
    }

    // MARK: Header

    private var header: some View {
        VStack(spacing: Spacing.xs) {
            ProfileAvatar(symbol: user.avatarSymbol, image: user.profileImage ?? user.avatarImage, size: 64, showsOnlineDot: true)
                .appear(scale: 0.6, animation: Motion.pop)
            VStack(spacing: Spacing.xxs) {
                HStack(spacing: Spacing.xxs) {
                    Text(user.name).appFont(.xlSemibold).foregroundStyle(Color.Theme.foreground)
                    if user.isVerified { FeedVerifiedBadge() }
                }
                Text(user.bio)
                    .appFont(.sm).foregroundStyle(Color.Theme.foreground(0.7))
                    .multilineTextAlignment(.center)
                HStack(spacing: Spacing.sm) {
                    detail("icon-map-pin", user.location)
                    detail("icon-calendar", "Joined \(user.joined)")
                }
            }
            .appear(delay: Motion.stagger)
            HStack(spacing: Spacing.xs) {
                tag(user.followers + (isFollowing ? 1 : 0), "Followers")
                tag(user.following, "Following")
            }
            .appear(delay: Motion.stagger * 2)
        }
    }

    private func detail(_ icon: String, _ text: String) -> some View {
        HStack(spacing: Spacing.xxs) {
            Image(icon).renderingMode(.template).resizable().frame(width: 12, height: 12)
            Text(text).appFont(.xs)
        }
        .foregroundStyle(Color.Theme.foreground(0.7))
    }

    private func tag(_ value: Int, _ title: LocalizedStringKey) -> some View {
        HStack(spacing: Spacing.xxs) {
            Text("\(value)")
                .foregroundStyle(Color.Theme.foreground(0.7))
                .monospacedDigit()
                .contentTransition(.numericText(value: Double(value)))
            Text(title).foregroundStyle(Color.Theme.foreground)
        }
        .appFont(.xs)
        .padding(.horizontal, Spacing.xs)
        .frame(height: 24)
        .overlay { Capsule().strokeBorder(Color.Theme.border, lineWidth: 0.5) }
        .animation(.snappy, value: value)
    }

    private func nowListening(_ book: Book) -> some View {
        HStack(spacing: Spacing.xs) {
            KitIcon("headphones", size: 12)
            Text("Now Listening: \u{201C}\(book.title)\u{201D} by \(repo.author(book.authorId)?.name ?? "")")
                .lineLimit(1)
            Spacer(minLength: 0)
            KitIcon("chevron.right", size: 14)
        }
        .appFont(.xs)
        .foregroundStyle(Color.Theme.foreground(0.7))
        .padding(.horizontal, Spacing.md)
        .frame(height: 32)
        .background(Color.Theme.card, in: Capsule())
        .overlay { Capsule().strokeBorder(Color.Theme.border, lineWidth: 0.5) }
        .appear(delay: Motion.stagger * 3)
    }

    // MARK: Content panel

    private var panel: some View {
        VStack(alignment: .leading, spacing: Spacing.lg) {
            FeedSegmented(options: [Tab.timeline, .bookshelf, .reviews], title: { tab in
                switch tab {
                case .timeline: "Timeline"
                case .bookshelf: "Bookshelf (\(user.bookshelfCount))"
                case .reviews: "Reviews"
                }
            }, selection: $tab)

            switch tab {
            case .timeline: timeline
            case .bookshelf: bookshelf
            case .reviews: reviews
            }
        }
        .padding(Spacing.md)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.Theme.elevated, in: RoundedRectangle(cornerRadius: Radius.xl, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: Radius.xl, style: .continuous)
                .strokeBorder(Color.Theme.border, lineWidth: 0.5)
        }
    }

    private var timeline: some View {
        VStack(spacing: Spacing.md + Spacing.xxs) {
            ForEach($posts) { $post in
                let isLast = post.id == posts.last?.id
                FeedPostRow(post: $post, avatarSize: 28)
                if !isLast {
                    Rectangle().fill(Color.Theme.border).frame(height: 0.5).padding(.leading, 44)
                }
            }
        }
        .transition(.opacity)
    }

    private var bookshelf: some View {
        LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: Spacing.sm), count: 3), spacing: Spacing.sm) {
            ForEach(repo.books) { book in
                GeometryReader { proxy in
                    BookCover(book: book, width: proxy.size.width)
                }
                .aspectRatio(1, contentMode: .fit)
                .profileScrollFade()
            }
        }
        .transition(.opacity)
    }

    private var reviews: some View {
        VStack(alignment: .leading, spacing: 0) {
            ForEach(repo.reviews.prefix(4)) { review in
                VStack(alignment: .leading, spacing: Spacing.xs) {
                    if let book = repo.book(review.bookId) {
                        Text(book.title).appFont(.baseMedium).foregroundStyle(Color.Theme.foreground)
                    }
                    RatingLabel(rating: Double(review.rating), count: review.likes)
                    Text(review.text)
                        .appFont(.base).foregroundStyle(Color.Theme.foreground(0.75)).lineLimit(3)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(Spacing.md)
                .profileScrollFade()
                Divider().overlay(Color.Theme.border)
            }
        }
        .transition(.opacity)
    }
}

/// "Listen Together" call to action.
private struct ListenTogetherButton: View {
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: Spacing.xs) {
                Image("icon-users").renderingMode(.template).resizable().frame(width: 14, height: 14)
                Text("Listen Together")
            }
            .appFont(.smMedium)
            .foregroundStyle(Color.Theme.primaryForeground)
            .padding(.horizontal, Spacing.md)
            .frame(height: 34)
            .background(Color.Theme.primary, in: Capsule())
        }
        .buttonStyle(.pressable)
    }
}

#Preview {
    NavigationStack { PublicProfileView(user: FeedMock.enzo) }
        .environment(MockRepository())
}
