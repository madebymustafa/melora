import SwiftUI

// MARK: - ProfileReviewsView
//
// The reviews the user has written, with local like toggles (content of the profile's Reviews tab).

struct ProfileReviewsView: View {
    @Environment(MockRepository.self) private var repo
    @State private var liked: Set<String> = []

    private var entries: [(review: Review, book: Book)] {
        // One review per book, so the user's list spans different titles.
        var seen = Set<String>()
        return repo.reviews.filter { seen.insert($0.bookId).inserted }.prefix(6).compactMap { review in
            repo.book(review.bookId).map { (review, $0) }
        }
    }

    var body: some View {
        LazyVStack(spacing: 0) {
            ForEach(Array(entries.enumerated()), id: \.element.review.id) { index, entry in
                ProfileReviewRow(
                    review: entry.review,
                    book: entry.book,
                    isLiked: liked.contains(entry.review.id)
                ) {
                    withAnimation(Motion.spring) {
                        if liked.contains(entry.review.id) { liked.remove(entry.review.id) } else { liked.insert(entry.review.id) }
                    }
                }
                if index < entries.count - 1 {
                    Rectangle().fill(Color.Theme.border).frame(height: 0.5).padding(.leading, 44)
                }
            }
        }
        .sensoryFeedback(.impact(weight: .light), trigger: liked)
        .overlay {
            if entries.isEmpty {
                ContentUnavailableView("No reviews yet", systemImage: "star.bubble")
            }
        }
    }
}

// MARK: - Screen

/// "My Reviews" opened from Account: the list in its own scrolling page.
struct ProfileReviewsScreen: View {
    var body: some View {
        ScrollView {
            ProfileReviewsView()
                .padding(.horizontal, Spacing.md)
                .padding(.bottom, 110)
        }
        .scrollIndicators(.hidden)
        .background(Color.Theme.background)
        .navigationTitle("My Reviews")
        .navigationBarTitleDisplayMode(.inline)
    }
}

// MARK: - Row

private struct ProfileReviewRow: View {
    let review: Review
    let book: Book
    let isLiked: Bool
    let onLike: () -> Void

    var body: some View {
        HStack(alignment: .top, spacing: Spacing.sm) {
            Image(book.coverImage)
                .resizable()
                .scaledToFill()
                .frame(width: 28, height: 28)
                .clipShape(Circle())

            VStack(alignment: .leading, spacing: Spacing.xs) {
                HStack {
                    HStack(spacing: 2) {
                        ForEach(1...5, id: \.self) { star in
                            Image(systemName: "star.fill")
                                .font(.system(size: 10))
                                .foregroundStyle(star <= review.rating ? Color.Theme.foreground : Color.Theme.foreground(0.2))
                        }
                    }
                    Spacer()
                    Text(review.date)
                        .appFont(.xs)
                        .foregroundStyle(Color.Theme.foregroundMuted)
                }

                Text(book.title)
                    .appFont(.smMedium)
                    .foregroundStyle(Color.Theme.foreground)

                HStack(alignment: .top, spacing: Spacing.xs) {
                    Rectangle()
                        .fill(Color.Theme.foreground(0.3))
                        .frame(width: 2)
                    Text("\u{201C}\(review.text)\u{201D}")
                        .appFont(.xs)
                        .foregroundStyle(Color.Theme.foreground(0.7))
                }
                .fixedSize(horizontal: false, vertical: true)

                if !review.tags.isEmpty {
                    Text(review.tags.joined(separator: ", "))
                        .appFont(.xs)
                        .foregroundStyle(Color.Theme.foregroundMuted)
                }

                Button(action: onLike) {
                    ProfileActionsRow(comments: review.comments, likes: review.likes + (isLiked ? 1 : 0), isLiked: isLiked, bookmarks: 0)
                }
                .buttonStyle(.plain)
                .padding(.top, Spacing.xxs)
            }
        }
        .padding(.vertical, Spacing.md)
    }
}

#Preview {
    ScrollView { ProfileReviewsView().padding() }
        .environment(MockRepository())
}
