import SwiftUI

/// A post with its comment thread.
struct PostDetailView: View {
    @State private var post: FeedPost
    @State private var comments = FeedMock.comments()
    @State private var isComposing = false

    init(post: FeedPost) {
        _post = State(initialValue: post)
    }

    var body: some View {
        ScrollView {
            LazyVStack(spacing: Spacing.md + Spacing.xxs) {
                FeedPostRow(post: $post, isDetail: true).appear()
                FeedDivider()
                ForEach($comments) { $comment in
                    CommentThread(comment: $comment)
                        .appear(delay: Motion.stagger)
                }
            }
            .padding(.horizontal, Spacing.md)
            .padding(.top, Spacing.sm)
            .padding(.bottom, 96)
        }
        .refreshable { try? await Task.sleep(for: .seconds(1)) }
        .background(Color.Theme.background)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarLeading) {
                Text("Post").appFont(.lgMedium).foregroundStyle(Color.Theme.foreground).fixedSize()
            }
            .sharedBackgroundVisibility(.hidden)
        }
        .overlay(alignment: .bottomTrailing) { FeedComposeButton { isComposing = true } }
        .feedDestinations()
        .sheet(isPresented: $isComposing) {
            NavigationStack { NewPostView() }
                .presentationDetents([.large])
                .presentationDragIndicator(.visible)
        }
    }
}

/// Hairline separator inset to align with the text column.
struct FeedDivider: View {
    var body: some View {
        Rectangle().fill(Color.Theme.border).frame(height: 0.5).padding(.leading, 44)
    }
}

// MARK: - Comment thread

/// A top-level comment followed by its replies, joined by curved connector lines.
private struct CommentThread: View {
    @Binding var comment: FeedComment
    @State private var replyMidYs: [UUID: CGFloat] = [:]

    private let space = "thread"

    var body: some View {
        VStack(spacing: Spacing.md + Spacing.xxs) {
            CommentRow(comment: $comment)
            ForEach($comment.replies) { $reply in
                FeedDivider()
                CommentRow(comment: $reply)
                    .padding(.leading, 40)
                    .onGeometryChange(for: CGFloat.self) { $0.frame(in: .named(space)).minY + 16 } action: {
                        replyMidYs[reply.id] = $0
                    }
            }
            FeedDivider()
        }
        .coordinateSpace(name: space)
        .background(alignment: .topLeading) {
            ThreadLines(ends: comment.replies.compactMap { replyMidYs[$0.id] }.sorted())
                .stroke(Color.Theme.border, lineWidth: 1)
        }
    }
}

/// Vertical line from the parent avatar with an elbow into each reply avatar.
private struct ThreadLines: Shape {
    let ends: [CGFloat]

    nonisolated func path(in rect: CGRect) -> Path {
        var path = Path()
        guard let last = ends.last else { return path }
        let x: CGFloat = 16, radius: CGFloat = 14, reach: CGFloat = 36
        path.move(to: CGPoint(x: x, y: 36))
        path.addLine(to: CGPoint(x: x, y: last - radius))
        for y in ends {
            path.move(to: CGPoint(x: x, y: y - radius))
            path.addQuadCurve(to: CGPoint(x: x + radius, y: y), control: CGPoint(x: x, y: y))
            path.addLine(to: CGPoint(x: reach, y: y))
        }
        return path
    }
}

private struct CommentRow: View {
    @Binding var comment: FeedComment

    var body: some View {
        HStack(alignment: .top, spacing: Spacing.sm) {
            NavigationLink(value: comment.author) {
                ProfileAvatar(symbol: comment.author.avatarSymbol, image: comment.author.avatarImage, size: 32)
            }
            .buttonStyle(.pressable)

            VStack(alignment: .leading, spacing: Spacing.xs) {
                HStack(spacing: Spacing.xxs) {
                    Text(comment.author.name).appFont(.baseMedium).foregroundStyle(Color.Theme.foreground)
                    if comment.author.isVerified { FeedVerifiedBadge() }
                    Spacer(minLength: 0)
                    KitIcon("ellipsis", size: 14).foregroundStyle(Color.Theme.foreground(0.7))
                }
                .frame(minHeight: 20)
                Text(comment.text)
                    .appFont(.sm).foregroundStyle(Color.Theme.foreground(0.7))
                    .frame(maxWidth: .infinity, alignment: .leading)
                HStack(spacing: 0) {
                    FeedCountLabel(symbol: "bubble.left", count: comment.commentCount)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    FeedCountButton(symbol: "heart", activeSymbol: "heart.fill", count: comment.likes,
                                    isActive: comment.isLiked, activeColor: Color.Theme.destructive, bursts: true) {
                        withAnimation(Motion.pop) {
                            comment.isLiked.toggle()
                            comment.likes += comment.isLiked ? 1 : -1
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    FeedCountButton(symbol: "bookmark", activeSymbol: "bookmark.fill", count: comment.saves,
                                    isActive: comment.isSaved) {
                        withAnimation(Motion.spring) {
                            comment.isSaved.toggle()
                            comment.saves += comment.isSaved ? 1 : -1
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
            }
        }
    }
}

#Preview {
    NavigationStack { PostDetailView(post: FeedMock.posts()[2]) }
        .environment(MockRepository())
}
