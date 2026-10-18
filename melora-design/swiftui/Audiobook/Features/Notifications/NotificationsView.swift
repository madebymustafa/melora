import SwiftUI

/// Notification center: a filter control on top of one card listing the
/// notifications, with inline friend-request actions and a release banner.
struct NotificationsView: View {
    var onSelectBook: (Book) -> Void = { _ in }

    @Environment(MockRepository.self) private var repo
    @State private var items = AppNotification.samples
    @State private var filter: NotificationFilter = .all

    private var visible: [AppNotification] {
        filter == .all ? items : items.filter { $0.group == filter }
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 0) {
                Picker("Filter", selection: $filter.animation(Motion.spring)) {
                    ForEach(NotificationFilter.allCases) { Text($0.title).tag($0) }
                }
                .pickerStyle(.segmented)
                .controlSize(.large)
                .padding(.bottom, Spacing.xs)

                ForEach(Array(visible.enumerated()), id: \.element.id) { index, item in
                    NotificationRow(
                        item: item,
                        book: item.bookId.flatMap(repo.book),
                        onOpenBook: onSelectBook,
                        onRespond: { remove(item) }
                    )
                    .contentShape(Rectangle())
                    .onTapGesture { markRead(item) }
                    .appear(delay: min(Double(index) * 0.05, 0.4))
                    if index < visible.count - 1 {
                        Rectangle().fill(Color.Theme.border).frame(height: 0.5).padding(.leading, 48)
                    }
                }
            }
            .padding(Spacing.md)
            .background(Color.Theme.elevated, in: RoundedRectangle(cornerRadius: Radius.lg, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: Radius.lg, style: .continuous).strokeBorder(Color.Theme.border, lineWidth: 0.5))
            .padding(.horizontal, Spacing.md)
            .padding(.top, Spacing.xs)
            .padding(.bottom, Spacing.md)
        }
        .scrollIndicators(.hidden)
        .background(Color.Theme.background)
        .overlay { if visible.isEmpty { emptyState } }
        .refreshable { try? await Task.sleep(for: .seconds(1)) }
        .navigationTitle("Notifications")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button { markAllRead() } label: {
                    Image("icon-settings-2").renderingMode(.template).resizable()
                        .frame(width: 20, height: 20)
                        .foregroundStyle(Color.Theme.foreground)
                }
                .accessibilityLabel("Mark all as read")
            }
        }
        .sensoryFeedback(.selection, trigger: filter)
    }

    private var emptyState: some View {
        ContentUnavailableView("No notifications", systemImage: "bell.slash", description: Text("You're all caught up."))
            .foregroundStyle(Color.Theme.foregroundMuted)
    }

    // MARK: Actions

    private func remove(_ item: AppNotification) {
        withAnimation(Motion.spring) { items.removeAll { $0.id == item.id } }
    }

    private func markRead(_ item: AppNotification) {
        guard let i = items.firstIndex(where: { $0.id == item.id }), items[i].isUnread else { return }
        withAnimation(Motion.spring) { items[i].isUnread = false }
    }

    private func markAllRead() {
        withAnimation(Motion.spring) {
            for i in items.indices { items[i].isUnread = false }
        }
    }
}

// MARK: - Row

private struct NotificationRow: View {
    let item: AppNotification
    let book: Book?
    let onOpenBook: (Book) -> Void
    let onRespond: () -> Void

    var body: some View {
        HStack(alignment: .top, spacing: Spacing.md) {
            leading
            VStack(alignment: .leading, spacing: Spacing.xxs) {
                headline
                if let subtitle = item.subtitle {
                    Text((try? AttributedString(markdown: subtitle)) ?? AttributedString(subtitle))
                        .font(.system(size: 12))
                        .foregroundStyle(Color.Theme.foreground(0.8))
                }
                if item.kind == .release, let book {
                    releaseCard(book)
                }
                if item.kind == .like {
                    likerStack.padding(.vertical, Spacing.xxs)
                }
                Text(item.time)
                    .font(.system(size: 12))
                    .foregroundStyle(Color.Theme.foreground(0.6))
                if item.kind == .friendRequest {
                    friendActions
                }
            }
            Spacer(minLength: 0)
            if item.isUnread {
                Circle()
                    .fill(Color.Theme.successBright)
                    .frame(width: 8, height: 8)
                    .padding(.top, Spacing.xs)
                    .transition(.scale.combined(with: .opacity))
            }
        }
        .padding(.vertical, Spacing.md)
    }

    /// "Anna → sent you a friend request": actor in medium weight, action muted.
    private var headline: some View {
        Group {
            if let actor = item.actor {
                Text(actor).fontWeight(.medium)
                + Text(" \u{2192} ").foregroundStyle(Color.Theme.foreground(0.6))
                + Text(item.title).foregroundStyle(Color.Theme.foreground(0.8))
            } else {
                Text(item.title).fontWeight(.medium)
            }
        }
        .font(.system(size: 14))
        .foregroundStyle(Color.Theme.foreground)
    }

    // MARK: Leading visual

    @ViewBuilder private var leading: some View {
        switch item.kind {
        case .release:
            Text("\u{1F389}").font(.system(size: 16))
                .frame(width: 32, height: 32)
                .background(Color(dark: 0xFBCFE8, light: 0xFCE7F3), in: Circle())
        case .goal:
            Image("logo-icon").resizable().scaledToFit().padding(7)
                .frame(width: 32, height: 32)
                .background(Color.Theme.muted, in: RoundedRectangle(cornerRadius: Radius.sm, style: .continuous))
        case .like:
            Image("icon-thumbs-up").renderingMode(.template).resizable().frame(width: 16, height: 16)
                .frame(width: 32, height: 32)
                .background(Color.Theme.muted, in: Circle())
        case .download:
            Image("icon-download").renderingMode(.template).resizable().frame(width: 16, height: 16)
                .foregroundStyle(.white)
                .frame(width: 32, height: 32)
                .background(Color.Theme.success, in: Circle())
        case .friendRequest, .follow, .noteLike, .resume:
            if let image = item.avatarImage {
                Image(image).resizable().scaledToFill()
                    .frame(width: 32, height: 32)
                    .clipShape(Circle())
            }
        }
    }

    private var likerStack: some View {
        HStack(spacing: -7) {
            ForEach(["notif-avatar-liker-1", "notif-avatar-liker-2", "notif-avatar-liker-3", "notif-avatar-liker-4"], id: \.self) { name in
                Image(name).resizable().scaledToFill()
                    .frame(width: 28, height: 28)
                    .clipShape(Circle())
                    .overlay(Circle().strokeBorder(Color.Theme.elevated, lineWidth: 2))
            }
            Text("KL")
                .font(.system(size: 11, weight: .medium))
                .frame(width: 28, height: 28)
                .background(Color.Theme.muted, in: Circle())
                .overlay(Circle().strokeBorder(Color.Theme.elevated, lineWidth: 2))
        }
    }

    // MARK: Actions

    private func releaseCard(_ book: Book) -> some View {
        Button { onOpenBook(book) } label: {
            ZStack {
                Image(book.coverImage).resizable().scaledToFill()
                    .blur(radius: 6)
                    .overlay(Color.black.opacity(0.35))
                HStack(spacing: Spacing.md) {
                    Image(book.coverImage).resizable().scaledToFill()
                        .frame(width: 110, height: 142)
                        .clipShape(RoundedRectangle(cornerRadius: Radius.sm, style: .continuous))
                        .shadow(color: .black.opacity(0.4), radius: 8, y: 4)
                    HStack(spacing: Spacing.xs) {
                        Image("icon-play-solid").renderingMode(.template).resizable().frame(width: 16, height: 16)
                            .foregroundStyle(.black)
                            .frame(width: 36, height: 36)
                            .background(Color(hex: 0xFAFAFA), in: Circle())
                        Text("Listen\nNow").font(.system(size: 14, weight: .medium)).foregroundStyle(.white)
                    }
                    Spacer(minLength: 0)
                }
                .padding(.leading, Spacing.lg)
            }
            .frame(maxWidth: .infinity)
            .frame(height: 183)
            .clipShape(RoundedRectangle(cornerRadius: Radius.md, style: .continuous))
        }
        .buttonStyle(.pressable)
        .padding(.vertical, Spacing.xxs)
    }

    private var friendActions: some View {
        HStack(spacing: Spacing.xs) {
            Button(action: onRespond) {
                Text("Accept")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundStyle(Color.Theme.primaryForeground)
                    .padding(.horizontal, Spacing.lg)
                    .frame(height: 36)
                    .background(Color.Theme.primary, in: Capsule())
            }
            Button(action: onRespond) {
                Text("Decline")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundStyle(Color.Theme.foreground(0.8))
                    .padding(.horizontal, Spacing.md)
                    .frame(height: 36)
                    .overlay(Capsule().strokeBorder(Color.Theme.border, lineWidth: 1))
            }
        }
        .buttonStyle(.pressable)
        .padding(.top, Spacing.xs)
    }
}

// MARK: - Mock model

enum NotificationFilter: String, CaseIterable, Identifiable {
    case all, activity, books, community
    var id: String { rawValue }
    var title: LocalizedStringKey {
        switch self {
        case .all: "All"
        case .activity: "Activity"
        case .books: "Books"
        case .community: "Community"
        }
    }
}

struct AppNotification: Identifiable {
    enum Kind { case release, goal, friendRequest, like, follow, download, resume, noteLike }

    let id = UUID()
    let kind: Kind
    let group: NotificationFilter
    /// Person (or group) the notification is about, shown before the arrow.
    var actor: String?
    let title: String
    /// Supports inline Markdown such as **bold**.
    var subtitle: String?
    var bookId: String?
    /// Photo of the person or book behind the notification, if any.
    var avatarImage: String?
    let time: String
    var isUnread: Bool

    static let samples: [AppNotification] = [
        .init(kind: .release, group: .books, title: "New Release", subtitle: "Oblomov - Ivan Goncharov", bookId: "book-oblomov", time: "1d ago", isUnread: false),
        .init(kind: .goal, group: .activity, title: "Reading Goal", subtitle: "You finished **3 books** this month \u{1F389}", time: "1d ago", isUnread: true),
        .init(kind: .friendRequest, group: .community, actor: "Anna", title: "sent you a friend request", avatarImage: "notif-avatar-anna", time: "1d ago", isUnread: true),
        .init(kind: .like, group: .community, actor: "5 people", title: "liked your review on \u{201C}Crime and Punishment\u{201D}", time: "1d ago", isUnread: false),
        .init(kind: .follow, group: .community, actor: "Chani", title: "started following you", avatarImage: "notif-avatar-chani", time: "1d ago", isUnread: true),
        .init(kind: .download, group: .books, title: "The Brothers Karamazov \u{2022} download completed", time: "1d ago", isUnread: false),
        .init(kind: .resume, group: .activity, title: "You left off at Chapter 12 of Dune", subtitle: "tap to continue", bookId: "book-dune", avatarImage: "cover-dune", time: "1d ago", isUnread: false),
        .init(kind: .noteLike, group: .community, actor: "Emily liked", title: "your note on \u{201C}The Lord of the Rings\u{201D}", avatarImage: "notif-avatar-anna", time: "1d ago", isUnread: false)
    ]
}

#Preview {
    NavigationStack { NotificationsView() }
        .environment(MockRepository())
}
