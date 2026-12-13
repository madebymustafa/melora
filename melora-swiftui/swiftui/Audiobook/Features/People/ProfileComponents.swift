import SwiftUI

// MARK: - Shared building blocks for profile-style screens
//
// Used by the author, narrator and series screens.

/// Wraps a view so it stretches downward when the enclosing scroll view is pulled past its top.
struct StretchyBackdrop<Content: View>: View {
    @ViewBuilder var content: Content

    var body: some View {
        GeometryReader { geo in
            let stretch = max(0, geo.frame(in: .scrollView).minY)
            content
                .frame(width: geo.size.width, height: geo.size.height + stretch)
                .offset(y: -stretch)
        }
    }
}

/// Outlined capsule tag, e.g. "24.1k Followers".
struct ProfileTag<Content: View>: View {
    @ViewBuilder var content: Content

    var body: some View {
        content
            .appFont(.xsMedium)
            .padding(.horizontal, Spacing.xs)
            .frame(height: 24)
            .background(Color.Theme.elevated, in: Capsule())
            .overlay { Capsule().strokeBorder(Color.Theme.border, lineWidth: 1) }
    }
}

/// Follow / Following pill used in the navigation bar of person profiles.
struct FollowButton: View {
    @Binding var isFollowing: Bool

    var body: some View {
        Button {
            withAnimation(Motion.pop) { isFollowing.toggle() }
        } label: {
            HStack(spacing: Spacing.xs) {
                if !isFollowing {
                    Image("icon-plus").renderingMode(.template).resizable().frame(width: 14, height: 14)
                }
                Text(isFollowing ? "Following" : "Follow")
                    .contentTransition(.interpolate)
            }
            .appFont(.baseMedium)
            .foregroundStyle(isFollowing ? Color.Theme.foreground : Color.Theme.primaryForeground)
            .padding(.horizontal, Spacing.md)
            .frame(height: 34)
            .background { if !isFollowing { Capsule().fill(Color.Theme.primary) } }
            .glassEffect(isFollowing ? .regular.interactive() : .identity, in: Capsule())
        }
        .buttonStyle(.pressable)
        .sensoryFeedback(.impact(flexibility: .soft), trigger: isFollowing)
    }
}

/// Tappable book row: cover, title, a caption line, duration and a favorite heart.
struct ProfileBookRow: View {
    let book: Book
    let caption: String
    var index: Int?
    /// When set, a heart is shown at the trailing edge.
    var isFavorite: Bool?
    var showsDivider = true

    var body: some View {
        HStack(spacing: Spacing.md) {
            if let index {
                Text("\(index)")
                    .appFont(.baseMedium)
                    .foregroundStyle(Color.Theme.foregroundMuted)
                    .frame(width: 20)
            }
            BookCover(book: book, width: 64)
            VStack(alignment: .leading, spacing: Spacing.xxs) {
                HStack(spacing: Spacing.md) {
                    Text(book.title)
                        .appFont(.smMedium)
                        .foregroundStyle(Color.Theme.foreground)
                        .lineLimit(1)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    if let isFavorite {
                        Image(isFavorite ? "icon-heart-filled" : "icon-heart")
                            .renderingMode(.template).resizable()
                            .frame(width: 16, height: 16)
                            .foregroundStyle(isFavorite ? Color.Theme.destructive : Color.Theme.foreground(0.7))
                            .contentTransition(.symbolEffect(.replace))
                    }
                }
                Text(caption)
                    .appFont(.xs)
                    .foregroundStyle(Color.Theme.foreground(0.7))
                    .lineLimit(1)
                Text(DurationFormat.short(book.durationSeconds))
                    .appFont(.xs)
                    .foregroundStyle(Color.Theme.foreground(0.6))
            }
        }
        .padding(.vertical, Spacing.sm)
        .contentShape(Rectangle())
        .overlay(alignment: .bottom) {
            if showsDivider {
                Rectangle().fill(Color.Theme.border).frame(height: 0.5)
                    .padding(.leading, index == nil ? 80 : 100)
            }
        }
    }
}

/// Vertical list of tappable book rows with staggered entrance.
struct ProfileBookList: View {
    @Environment(\.router) private var router
    let books: [Book]
    var showsIndex = false
    /// Optional favorite state; tapping the trailing heart toggles a book.
    var favorites: Binding<Set<String>>?
    let caption: (Book) -> String
    let onSelect: (Book) -> Void

    var body: some View {
        LazyVStack(spacing: 0) {
            ForEach(Array(books.enumerated()), id: \.element.id) { index, book in
                Button { onSelect(book); router?.push(book) } label: {
                    ProfileBookRow(
                        book: book, caption: caption(book), index: showsIndex ? index + 1 : nil,
                        isFavorite: favorites.map { $0.wrappedValue.contains(book.id) },
                        showsDivider: index < books.count - 1
                    )
                }
                .buttonStyle(.pressable)
                .overlay(alignment: .topTrailing) {
                    if let favorites {
                        Button {
                            withAnimation(Motion.pop) {
                                if favorites.wrappedValue.remove(book.id) == nil { favorites.wrappedValue.insert(book.id) }
                            }
                        } label: { Color.clear.frame(width: 44, height: 44).contentShape(Rectangle()) }
                            .accessibilityLabel("Favorite")
                    }
                }
                .sensoryFeedback(.selection, trigger: favorites?.wrappedValue)
                .appear(delay: min(Double(index) * Motion.stagger, 0.5))
            }
        }
    }
}
