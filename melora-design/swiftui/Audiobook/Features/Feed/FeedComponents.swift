import SwiftUI

// MARK: - Navigation

extension View {
    /// Registers the feed's push destinations (post detail, public profile).
    func feedDestinations() -> some View {
        navigationDestination(for: FeedPost.self) { PostDetailView(post: $0) }
            .navigationDestination(for: FeedUser.self) { PublicProfileView(user: $0) }
    }
}

// MARK: - Compose button

/// Round primary button that opens the post composer.
struct FeedComposeButton: View {
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image("icon-feather-plus")
                .renderingMode(.template)
                .resizable()
                .frame(width: 16, height: 16)
                .foregroundStyle(Color.Theme.primaryForeground)
                .frame(width: 48, height: 48)
                .background(Color.Theme.primary, in: Circle())
        }
        .buttonStyle(.pressable)
        .padding(.trailing, Spacing.md)
        .padding(.bottom, Spacing.md)
        .accessibilityLabel("New post")
        .appear(delay: 0.4, scale: 0.5)
    }
}

// MARK: - Count button

/// Icon + count action (comment, like, save) with an optional heart burst.
struct FeedCountButton: View {
    let symbol: String
    var activeSymbol: String?
    let count: Int
    var isActive = false
    var activeColor: Color = Color.Theme.foreground
    var bursts = false
    let action: () -> Void

    @State private var burst: CGFloat = 1

    var body: some View {
        Button {
            action()
            if bursts && !isActive { playBurst() }
        } label: {
            HStack(spacing: Spacing.xxs) {
                KitIcon(isActive ? (activeSymbol ?? symbol) : symbol, size: 16)
                    .foregroundStyle(isActive ? activeColor : Color.Theme.foreground(0.6))
                    .overlay { if bursts { particles } }
                Text("\(count)")
                    .font(.system(size: 11, weight: .medium))
                    .foregroundStyle(Color.Theme.foreground(0.6))
                    .monospacedDigit()
                    .contentTransition(.numericText(value: Double(count)))
            }
            .frame(minHeight: 24)
            .contentShape(Rectangle())
        }
        .buttonStyle(.pressable)
        .sensoryFeedback(.impact(weight: .light), trigger: isActive)
        .animation(.snappy, value: count)
    }

    private var particles: some View {
        ZStack {
            ForEach(0..<7, id: \.self) { index in
                let angle = Double(index) / 7 * 2 * .pi
                Circle()
                    .fill(Color.Theme.destructive)
                    .frame(width: 4, height: 4)
                    .offset(x: cos(angle) * 18 * burst, y: sin(angle) * 18 * burst)
                    .opacity(burst < 1 ? 1 - burst : 0)
                    .scaleEffect(1 - burst * 0.5)
            }
        }
        .allowsHitTesting(false)
    }

    private func playBurst() {
        var transaction = Transaction()
        transaction.disablesAnimations = true
        withTransaction(transaction) { burst = 0 }
        Task {
            await Task.yield()
            withAnimation(.easeOut(duration: 0.55)) { burst = 1 }
        }
    }
}

// MARK: - Post row

/// One post in the timeline: avatar, header, text, attachment and actions.
struct FeedPostRow: View {
    @Binding var post: FeedPost
    var isDetail = false
    var avatarSize: CGFloat = 32

    var body: some View {
        HStack(alignment: .top, spacing: Spacing.md) {
            NavigationLink(value: post.author) {
                ProfileAvatar(symbol: post.author.avatarSymbol, image: post.author.avatarImage, size: isDetail ? 28 : avatarSize)
            }
            .buttonStyle(.pressable)
            .accessibilityLabel(post.author.name)

            VStack(alignment: .leading, spacing: Spacing.sm) {
                VStack(alignment: .leading, spacing: Spacing.xs) {
                    header
                    if isDetail { content } else {
                        NavigationLink(value: post) { content }.buttonStyle(.pressable)
                    }
                }
                actions
            }
        }
        .contextMenu {
            ShareLink(item: post.text.isEmpty ? post.author.name : post.text.feedPlain) {
                Label("Share", systemImage: "square.and.arrow.up")
            }
            Button { UIPasteboard.general.string = post.text.feedPlain } label: {
                Label("Copy text", systemImage: "doc.on.doc")
            }
            Button { toggleSave() } label: {
                Label(post.isSaved ? "Remove bookmark" : "Bookmark", systemImage: "bookmark")
            }
            Button(role: .destructive) {} label: { Label("Report", systemImage: "flag") }
        }
    }

    private var header: some View {
        HStack(spacing: Spacing.xs) {
            HStack(spacing: Spacing.xxs) {
                Text(post.author.name)
                    .appFont(.smMedium)
                    .foregroundStyle(Color.Theme.foreground(0.7))
                if post.author.showsBadgeOnPosts && !isDetail { FeedVerifiedBadge() }
            }
            Spacer(minLength: Spacing.xs)
            Text(post.dateText).appFont(.xs).foregroundStyle(Color.Theme.foreground(0.7))
            Menu {
                Button("Mute \(post.author.name)", systemImage: "speaker.slash") {}
                Button("Report", systemImage: "flag", role: .destructive) {}
            } label: {
                KitIcon("ellipsis", size: 14)
                    .foregroundStyle(Color.Theme.foreground(0.7))
            }
        }
        .frame(minHeight: 16)
    }

    private var content: some View {
        VStack(alignment: .leading, spacing: Spacing.xs) {
            if !post.text.isEmpty {
                Text(post.text.feedStyled)
                    .font(.system(size: 14))
                    .lineSpacing(6)
                    .foregroundStyle(Color.Theme.foreground(0.7))
                    .multilineTextAlignment(.leading)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            if let attachment = post.attachment {
                FeedAttachmentView(attachment: attachment)
                    .padding(.top, post.text.isEmpty ? 0 : Spacing.xs)
            }
        }
    }

    private var actions: some View {
        HStack(spacing: 0) {
            NavigationLink(value: post) {
                FeedCountLabel(symbol: "bubble.left", count: post.comments)
            }
            .buttonStyle(.pressable)
            .disabled(isDetail)
            .frame(maxWidth: .infinity, alignment: .leading)
            FeedCountButton(symbol: "heart", activeSymbol: "heart.fill", count: post.likes,
                            isActive: post.isLiked, activeColor: Color.Theme.destructive, bursts: true) {
                withAnimation(Motion.pop) {
                    post.isLiked.toggle()
                    post.likes += post.isLiked ? 1 : -1
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            FeedCountButton(symbol: "bookmark", activeSymbol: "bookmark.fill", count: post.saves,
                            isActive: post.isSaved) { toggleSave() }
            .frame(maxWidth: .infinity, alignment: .leading)
            ShareLink(item: post.text.isEmpty ? post.author.name : post.text.feedPlain) {
                KitIcon("square.and.arrow.up", size: 16)
                    .foregroundStyle(Color.Theme.foreground(0.6))
                    .frame(minHeight: 24)
            }
        }
    }

    private func toggleSave() {
        withAnimation(Motion.spring) {
            post.isSaved.toggle()
            post.saves += post.isSaved ? 1 : -1
        }
    }
}

/// Non-interactive icon + count pair (used for the comment action).
struct FeedCountLabel: View {
    let symbol: String
    let count: Int

    var body: some View {
        HStack(spacing: Spacing.xxs) {
            KitIcon(symbol, size: 16)
            Text("\(count)").font(.system(size: 11, weight: .medium)).monospacedDigit()
        }
        .foregroundStyle(Color.Theme.foreground(0.6))
        .frame(minHeight: 24)
        .contentShape(Rectangle())
    }
}

/// Verified badge-check next to a name.
struct FeedVerifiedBadge: View {
    var body: some View {
        ZStack {
            Image("icon-badge-check").renderingMode(.template).resizable()
                .foregroundStyle(Color.Theme.foreground)
            Image("icon-badge-check-mark").renderingMode(.template).resizable()
                .foregroundStyle(Color.Theme.background)
        }
        .frame(width: 18, height: 18)
        .accessibilityLabel("Verified")
    }
}

// MARK: - Attachments

struct FeedAttachmentView: View {
    let attachment: FeedAttachment

    var body: some View {
        switch attachment {
        case .book(let id): FeedBookCard(bookId: id)
        case .badge(let title, let image): FeedBadgeCard(title: title, image: image)
        case .photo(let name):
            Color.clear
                .aspectRatio(293.0 / 339.0, contentMode: .fit)
                .overlay { Image(name).resizable().scaledToFill() }
                .frame(maxWidth: 293)
                .clipShape(RoundedRectangle(cornerRadius: Radius.md, style: .continuous))
        case .image(let data):
            if let image = UIImage(data: data) {
                Image(uiImage: image)
                    .resizable().scaledToFill()
                    .frame(maxWidth: .infinity).frame(height: 280)
                    .clipShape(RoundedRectangle(cornerRadius: Radius.md, style: .continuous))
            }
        }
    }
}

private struct FeedBadgeCard: View {
    let title: String
    let image: String

    var body: some View {
        HStack(spacing: Spacing.xs) {
            Image(image)
                .resizable().scaledToFit()
                .frame(width: 72, height: 72)
            Text("\u{201C}Achieved the \(title) milestone for staying up late with a book.\u{201D}")
                .appFont(.sm)
                .foregroundStyle(Color.Theme.foreground(0.7))
                .multilineTextAlignment(.leading)
            Spacer(minLength: 0)
        }
        .padding(Spacing.xs)
        .frame(maxWidth: .infinity)
        .background(Color.Theme.card, in: RoundedRectangle(cornerRadius: Radius.md, style: .continuous))
    }
}

/// Compact card for a book attached to a post or composer.
struct FeedBookCard: View {
    @Environment(MockRepository.self) private var repo
    let bookId: String
    var onRemove: (() -> Void)?

    var body: some View {
        if let book = repo.book(bookId) {
            HStack(spacing: Spacing.sm) {
                BookCover(book: book, width: 56)
                VStack(alignment: .leading, spacing: 2) {
                    Text(book.title).font(.system(size: 12, weight: .medium)).foregroundStyle(Color.Theme.foreground).lineLimit(1)
                    Text(repo.author(book.authorId)?.name ?? "")
                        .appFont(.xs).foregroundStyle(Color.Theme.foreground(0.7)).lineLimit(1)
                    FeedBookStatus(book: book)
                }
                Spacer(minLength: 0)
                if let onRemove {
                    Button(action: onRemove) {
                        Image(systemName: "xmark")
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundStyle(Color.Theme.foregroundMuted)
                            .frame(width: 28, height: 28)
                    }
                    .buttonStyle(.pressable)
                    .accessibilityLabel("Remove book")
                }
            }
            .padding(Spacing.xs)
            .background(Color.Theme.cardInner, in: RoundedRectangle(cornerRadius: Radius.md, style: .continuous))
        }
    }
}

/// "Finished" or "Xh Ym left" label for a book, based on the user's progress.
struct FeedBookStatus: View {
    @Environment(MockRepository.self) private var repo
    let book: Book

    var body: some View {
        let listened = repo.user?.progress[book.id] ?? 0
        if listened >= book.durationSeconds {
            HStack(spacing: Spacing.xxs) {
                KitIcon("checkmark", size: 12)
                Text("Finished").font(.system(size: 11, weight: .medium))
            }
            .foregroundStyle(Color(hex: 0x059669))
        } else if listened > 0 {
            VStack(alignment: .leading, spacing: Spacing.xxs) {
                ExploreProgressBar(fraction: Double(listened) / Double(book.durationSeconds))
                Text("\(DurationFormat.short(book.durationSeconds - listened)) left")
                    .font(.system(size: 11, weight: .medium)).foregroundStyle(Color.Theme.foreground(0.6))
            }
        } else {
            Text(DurationFormat.short(book.durationSeconds))
                .font(.system(size: 11, weight: .medium)).foregroundStyle(Color.Theme.foreground(0.6))
        }
    }
}

// MARK: - Segmented tabs

/// Native segmented control used for the profile tabs and the book picker scope.
struct FeedSegmented<Value: Hashable>: View {
    let options: [Value]
    let title: (Value) -> String
    @Binding var selection: Value

    var body: some View {
        Picker("", selection: $selection) {
            ForEach(options, id: \.self) { Text(title($0)).tag($0) }
        }
        .pickerStyle(.segmented)
        .controlSize(.large)
        .labelsHidden()
        .sensoryFeedback(.selection, trigger: selection)
    }
}
