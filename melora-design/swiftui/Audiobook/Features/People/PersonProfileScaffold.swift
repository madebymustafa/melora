import SwiftUI

/// Shared layout for author and narrator profiles: photo with role tag, name, stat tags,
/// expandable bio, optional author extras and a searchable list of titles.
struct PersonProfileScaffold: View {
    let name: String
    let roleLabel: LocalizedStringKey
    let avatarSymbol: String
    var avatarImage: String? = nil
    let bio: String
    let followers: Int
    let books: [Book]
    let caption: (Book) -> String
    let onSelectBook: (Book) -> Void
    /// Author-only extras: the "Ask the Author" pill and an upcoming-release banner.
    var showsAskAI = false
    var releaseNote: String?

    @State private var query = ""
    @State private var sortAscending = false
    @State private var favorites: Set<String> = []
    @State private var isFollowing = false
    @State private var isBioExpanded = false

    private var visibleBooks: [Book] {
        let filtered = query.isEmpty ? books : books.filter { $0.title.localizedCaseInsensitiveContains(query) }
        return sortAscending ? filtered.sorted { $0.title < $1.title } : filtered
    }

    var body: some View {
        ScrollView {
            VStack(spacing: Spacing.lg) {
                VStack(spacing: Spacing.md) {
                    header
                    VStack(spacing: Spacing.md) {
                        bio(text: bio)
                        if showsAskAI { askAI }
                    }
                    if let releaseNote { releaseBanner(releaseNote) }
                }
                .padding(.horizontal, Spacing.md)
                titles
            }
            .padding(.bottom, Spacing.xxl)
        }
        .background(Color.Theme.background)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                ShareLink(item: name) { KitIcon("square.and.arrow.up", size: 14) }
            }
            ToolbarItem(placement: .topBarTrailing) {
                FollowButton(isFollowing: $isFollowing)
            }
            .sharedBackgroundVisibility(.hidden)
        }
    }

    // MARK: Sections

    private var header: some View {
        VStack(spacing: Spacing.sm) {
            Avatar(image: avatarImage, symbol: avatarSymbol, size: 96)
                .overlay(alignment: .bottom) {
                    Text(roleLabel)
                        .appFont(.xsMedium)
                        .foregroundStyle(Color.Theme.foreground)
                        .padding(.horizontal, Spacing.xs)
                        .frame(height: 24)
                        .appGlass(in: Capsule())
                        .offset(y: 12)
                }
                .padding(.bottom, Spacing.xs)
                .appear(scale: 0.8, offset: 0, animation: Motion.pop)
            VStack(spacing: Spacing.xs) {
                HStack(spacing: Spacing.xxs) {
                    Text(name)
                        .appFont(.xlSemibold)
                        .foregroundStyle(Color.Theme.foreground)
                    PersonVerifiedBadge()
                }
                HStack(spacing: Spacing.xs) {
                    ProfileTag {
                        HStack(spacing: Spacing.xxs) {
                            Text(ExploreCount.compact(followers)).foregroundStyle(Color.Theme.foreground(0.6))
                            Text("Followers").foregroundStyle(Color.Theme.foreground)
                        }
                    }
                    ProfileTag {
                        Text(books.count == 1 ? "1 Title" : "\(books.count) Titles").foregroundStyle(Color.Theme.foreground(0.6))
                    }
                }
            }
            .appear(delay: 0.1)
        }
    }

    private func bio(text: String) -> some View {
        VStack(alignment: .leading, spacing: Spacing.xs) {
            Text(text)
                .appFont(.sm)
                .foregroundStyle(Color.Theme.foreground(0.9))
                .lineLimit(isBioExpanded ? nil : 3)
            Button(isBioExpanded ? "Show less" : "See more") {
                withAnimation(Motion.spring) { isBioExpanded.toggle() }
            }
            .appFont(.xsMedium)
            .foregroundStyle(Color.Theme.foreground)
            .buttonStyle(.pressable)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .appear(delay: 0.2)
    }

    private var askAI: some View {
        HStack(spacing: Spacing.xs) {
            Text("Ask the Author")
                .appFont(.smMedium)
                .foregroundStyle(Color.Theme.foreground(0.9))
            HStack(spacing: Spacing.xxs) {
                Image("icon-sparkles").renderingMode(.template).resizable().frame(width: 14, height: 14)
                Text("AI").appFont(.xsMedium)
            }
            .foregroundStyle(Color.white)
            .padding(.horizontal, Spacing.xs)
            .frame(height: 24)
            .background(Color(hexString: "#4C2A9A"), in: Capsule())
            .overlay { Capsule().strokeBorder(Color(hexString: "#7C5CE0").opacity(0.5), lineWidth: 1) }
        }
        .padding(.leading, Spacing.lg - Spacing.xxs)
        .padding(.trailing, Spacing.xs)
        .frame(height: 40)
        .overlay { Capsule().strokeBorder(Color.Theme.border, lineWidth: 2) }
        .appear(delay: 0.25)
    }

    private func releaseBanner(_ text: String) -> some View {
        HStack(spacing: Spacing.xs) {
            Image("icon-feather-plus").renderingMode(.template).resizable().frame(width: 12, height: 12)
            Text(text).appFont(.xs).lineLimit(1)
        }
        .foregroundStyle(Color.Theme.foreground(0.9))
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.leading, Spacing.md)
        .frame(height: 32)
        .background(Color.Theme.elevated, in: RoundedRectangle(cornerRadius: Radius.lg, style: .continuous))
        .overlay { RoundedRectangle(cornerRadius: Radius.lg, style: .continuous).strokeBorder(Color.Theme.border, lineWidth: 0.5) }
        .appear(delay: 0.3)
    }

    private var searchRow: some View {
        HStack(spacing: 10) {
            HStack(spacing: Spacing.xs) {
                Image("icon-search").renderingMode(.template).resizable().frame(width: 16, height: 16)
                    .foregroundStyle(Color.Theme.foregroundMuted)
                TextField("Search", text: $query)
                    .appFont(.base)
                    .foregroundStyle(Color.Theme.foreground)
                    .submitLabel(.search)
            }
            .padding(.horizontal, Spacing.sm)
            .frame(height: 40)
            .background(Color.Theme.elevated, in: RoundedRectangle(cornerRadius: Radius.xl / 2, style: .continuous))
            Button {
                withAnimation(Motion.spring) { sortAscending.toggle() }
            } label: {
                Image("icon-sort").renderingMode(.template).resizable().frame(width: 16, height: 16)
                    .foregroundStyle(sortAscending ? Color.Theme.foreground : Color.Theme.foreground(0.7))
            }
            .accessibilityLabel("Sort")
        }
        .padding(.horizontal, Spacing.md)
    }

    private var titles: some View {
        VStack(alignment: .leading, spacing: Spacing.md) {
            searchRow
            ProfileBookList(books: visibleBooks, favorites: $favorites, caption: caption, onSelect: onSelectBook)
                .padding(.horizontal, Spacing.md)
        }
    }
}
