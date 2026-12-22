import SwiftUI

/// "Rating & Reviews" — average score, tag bars and the review list.
///
/// Reviews submitted from the write-review sheet are kept in local state only.
struct RatingReviewsView: View {
    let book: Book

    @Environment(MockRepository.self) private var repo
    @State private var submitted: [Review] = []
    @State private var likedIds: Set<String> = []
    @State private var savedIds: Set<String> = []
    @State private var sort: Sort = .recent
    @State private var showWriteReview = false

    enum Sort: String, CaseIterable, Identifiable {
        case recent = "Most Recent"
        case liked = "Most Liked"
        var id: String { rawValue }
    }

    private var allReviews: [Review] { submitted + repo.reviews(for: book.id) }

    private var visibleReviews: [Review] {
        var list = allReviews
        if sort == .liked { list.sort { $0.likes > $1.likes } }
        return list
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Spacing.lg) {
                RatingSummaryCard(book: book, reviews: allReviews)
                    .appear()

                Text(LocalizedStringKey(sort.rawValue))
                    .appFont(.lgMedium)
                    .foregroundStyle(Color.Theme.foreground)
                    .contentTransition(.interpolate)
                    .padding(.top, Spacing.xs)

                LazyVStack(spacing: Spacing.md) {
                    ForEach(visibleReviews) { review in
                        ReviewCard(review: review, isLiked: binding(for: review.id, in: $likedIds),
                                   isSaved: binding(for: review.id, in: $savedIds))
                            .transition(.scale(scale: 0.92).combined(with: .opacity))
                    }
                }
                .animation(Motion.spring, value: visibleReviews.map(\.id))
            }
            .padding(.horizontal, Spacing.md)
            .padding(.top, Spacing.xs)
            .padding(.bottom, 110)
        }
        .scrollIndicators(.hidden)
        .background(Color.Theme.background.ignoresSafeArea())
        .navigationTitle(book.title)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Menu {
                    Picker("Sort", selection: $sort.animation(Motion.spring)) {
                        ForEach(Sort.allCases) { Text(LocalizedStringKey($0.rawValue)).tag($0) }
                    }
                } label: {
                    KitIcon("arrow.up.arrow.down", size: 20)
                }
            }
        }
        .overlay(alignment: .bottom) {
            Button { showWriteReview = true } label: {
                HStack(spacing: Spacing.xs) {
                    Image("icon-feather-plus").renderingMode(.template).resizable().frame(width: 16, height: 16)
                    Text("Write Review").appFont(.baseMedium)
                }
                .foregroundStyle(Color.Theme.primaryForeground)
                .padding(.horizontal, Spacing.lg)
                .frame(height: 48)
                .background(Color.Theme.primary, in: Capsule())
            }
            .buttonStyle(.pressable)
            .padding(.bottom, Spacing.sm)
            .appear(delay: 0.4)
        }
        .sheet(isPresented: $showWriteReview) {
            WriteReviewFlowView(
                book: book,
                onSubmit: { review in
                    withAnimation(Motion.spring) { submitted.insert(review, at: 0) }
                },
                onFinish: { showWriteReview = false }
            )
            .presentationDetents([.fraction(0.92), .large])
            .presentationDragIndicator(.visible)
            .presentationBackground(Color.Theme.background)
        }
    }

    private func binding(for id: String, in set: Binding<Set<String>>) -> Binding<Bool> {
        Binding(
            get: { set.wrappedValue.contains(id) },
            set: { isOn in
                if isOn { set.wrappedValue.insert(id) } else { set.wrappedValue.remove(id) }
            }
        )
    }
}

// MARK: - Summary card

/// Average score badge, star display and the three most mentioned reaction tags.
private struct RatingSummaryCard: View {
    let book: Book
    let reviews: [Review]
    @State private var progress: Double = 0

    /// Bar lengths from the design, applied in rank order.
    private static let barFractions: [Double] = [0.73, 0.55, 0.35]

    /// The most mentioned tags, humanized ("PageTurner" becomes "Page Turner").
    private var topTags: [String] {
        var counts: [String: Int] = [:]
        for tag in reviews.flatMap(\.tags) { counts[tag, default: 0] += 1 }
        return counts.sorted { $0.value == $1.value ? $0.key < $1.key : $0.value > $1.value }
            .prefix(3).map { Self.humanize($0.key) }
    }

    private static func humanize(_ tag: String) -> String {
        var result = ""
        for (index, character) in tag.enumerated() {
            if index > 0, character.isUppercase { result.append(" ") }
            result.append(character)
        }
        return result
    }

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.md) {
            HStack(spacing: Spacing.sm) {
                RatingBadge(rating: book.rating)
                VStack(alignment: .leading, spacing: 2) {
                    StarRatingDisplay(rating: book.rating, size: 16, spacing: 2)
                    Text("Based on \(ExploreCount.compact(book.ratingCount)) ratings")
                        .appFont(.xs)
                        .foregroundStyle(Color.Theme.foreground(0.8))
                }
            }

            VStack(spacing: Spacing.md) {
                ForEach(Array(topTags.enumerated()), id: \.offset) { offset, tag in
                    VStack(alignment: .leading, spacing: 10) {
                        Text(tag)
                            .appFont(.xs)
                            .foregroundStyle(Color.Theme.foreground(0.8))
                        ProgressView(value: Self.barFractions[offset] * progress)
                            .tint(Color.Theme.primary)
                            .animation(Motion.spring.delay(0.2 + Double(offset) * Motion.stagger), value: progress)
                    }
                }
            }
        }
        .padding(Spacing.md)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.Theme.elevated, in: RoundedRectangle(cornerRadius: Radius.lg, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: Radius.lg, style: .continuous)
                .strokeBorder(Color.Theme.border, lineWidth: 0.5)
        }
        .onAppear { progress = 1 }
    }
}

/// 68 pt disc with soft colored glows and the average score in an inner circle.
private struct RatingBadge: View {
    let rating: Double

    var body: some View {
        ZStack {
            Color.white.opacity(0.1)
            glow(Color(hexString: "#FF1B58"), opacity: 0.4, x: 2, y: 1.5)
            glow(Color(hexString: "#AF3EFF"), opacity: 0.3, x: -18, y: 31.5)
            glow(Color(hexString: "#D52062"), opacity: 0.3, x: -58, y: -32.5)
            Text(rating.formatted(.number.precision(.fractionLength(1))))
                .appFont(.xl)
                .foregroundStyle(Color.Theme.foreground)
                .frame(width: 50, height: 50)
                .background(
                    LinearGradient(colors: [Color.Theme.elevated, Color.Theme.layout],
                                   startPoint: .top, endPoint: .bottom),
                    in: Circle()
                )
        }
        .frame(width: 68, height: 68)
        .clipShape(Circle())
        .accessibilityElement()
        .accessibilityLabel("Average rating \(rating.formatted(.number.precision(.fractionLength(1))))")
    }

    /// Blurred ellipse placed relative to the badge's top-left corner.
    private func glow(_ color: Color, opacity: Double, x: CGFloat, y: CGFloat) -> some View {
        Ellipse()
            .fill(color.opacity(opacity))
            .frame(width: 115.6, height: 95)
            .blur(radius: 17)
            .frame(width: 68, height: 68, alignment: .topLeading)
            .offset(x: x + (115.6 - 68) / 2 - (115.6 - 68) / 2, y: y)
            .frame(width: 68, height: 68, alignment: .topLeading)
    }
}

// MARK: - Review card

private struct ReviewCard: View {
    let review: Review
    @Binding var isLiked: Bool
    @Binding var isSaved: Bool

    /// Stable mock bookmark count so the same review always shows the same number.
    private var baseSaves: Int { review.id.unicodeScalars.reduce(0) { $0 &+ Int($1.value) } % 3 }

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.md + Spacing.xxs) {
            HStack(spacing: Spacing.sm) {
                ReviewAvatar(name: review.userName, size: 32)
                VStack(alignment: .leading, spacing: 2) {
                    StarRatingDisplay(rating: Double(review.rating), size: 12)
                    HStack(spacing: Spacing.xxs) {
                        Text(review.userName)
                            .appFont(.baseMedium)
                            .foregroundStyle(Color.Theme.foreground)
                        PersonVerifiedBadge()
                    }
                }
            }

            VStack(alignment: .leading, spacing: Spacing.md) {
                VStack(alignment: .leading, spacing: Spacing.sm) {
                    Text(review.text)
                        .appFont(.sm)
                        .foregroundStyle(Color.Theme.foreground(0.9))
                        .fixedSize(horizontal: false, vertical: true)
                    if !review.tags.isEmpty {
                        Text(review.tags.map { "#\($0)" }.joined(separator: " "))
                            .appFont(.sm)
                            .foregroundStyle(Color.Theme.foreground(0.9))
                    }
                }
                actions
            }
            .padding(.leading, 44)
        }
        .padding(Spacing.md)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.Theme.elevated, in: RoundedRectangle(cornerRadius: Radius.lg, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: Radius.lg, style: .continuous)
                .strokeBorder(Color.Theme.border, lineWidth: 0.5)
        }
    }

    private var actions: some View {
        HStack(spacing: 0) {
            actionItem(icon: "icon-chat", count: review.comments, tint: Color.Theme.foreground(0.7)) {}
            actionItem(icon: isLiked ? "icon-heart-filled" : "icon-heart", count: review.likes + (isLiked ? 1 : 0),
                       tint: isLiked ? Color.Theme.destructive : Color.Theme.foreground(0.7)) {
                withAnimation(Motion.spring) { isLiked.toggle() }
            }
            .sensoryFeedback(.impact(weight: .light), trigger: isLiked)
            actionItem(icon: isSaved ? "icon-bookmark-filled" : "icon-bookmark", count: baseSaves + (isSaved ? 1 : 0),
                       tint: Color.Theme.foreground(0.7)) {
                withAnimation(Motion.spring) { isSaved.toggle() }
            }
            ShareLink(item: review.text) {
                Image("icon-share").renderingMode(.template).resizable().frame(width: 16, height: 16)
                    .foregroundStyle(Color.Theme.foreground(0.7))
            }
        }
        .padding(.leading, Spacing.xs)
    }

    private func actionItem(icon: String, count: Int, tint: Color, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: Spacing.xxs) {
                Image(icon).renderingMode(.template).resizable().frame(width: 16, height: 16)
                Text("\(count)")
                    .appFont(.xs)
                    .contentTransition(.numericText())
                    .monospacedDigit()
            }
            .foregroundStyle(tint)
        }
        .buttonStyle(.pressable)
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

#Preview {
    let repo = MockRepository()
    NavigationStack {
        RatingReviewsView(book: repo.books[0])
    }
    .environment(repo)
    .preferredColorScheme(.dark)
}
