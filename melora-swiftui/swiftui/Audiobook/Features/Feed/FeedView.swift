import SwiftUI

/// Feed tab root: a timeline of posts with a floating compose button.
struct FeedView: View {
    @State private var posts: [FeedPost]
    @State private var isComposing = false

    /// - Parameter startEmpty: Shows the empty state first; pull to refresh loads posts.
    init(startEmpty: Bool = false) {
        _posts = State(initialValue: startEmpty ? [] : FeedMock.posts())
    }

    var body: some View {
        ScrollView {
            if posts.isEmpty {
                emptyState
            } else {
                LazyVStack(spacing: Spacing.md + Spacing.xxs) {
                    ForEach($posts) { $post in
                        let index = posts.firstIndex(of: post) ?? 0
                        VStack(spacing: Spacing.md + Spacing.xxs) {
                            FeedPostRow(post: $post)
                            if index < posts.count - 1 {
                                Rectangle().fill(Color.Theme.border).frame(height: 0.5)
                                    .padding(.leading, 48)
                            }
                        }
                        .appear(delay: Double(min(index, 5)) * Motion.stagger)
                        .transition(.move(edge: .top).combined(with: .opacity))
                    }
                }
                .padding(.horizontal, Spacing.md)
                .padding(.top, Spacing.sm)
                .padding(.bottom, 96)
            }
        }
        .refreshable { await refresh() }
        .background(Color.Theme.background)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarLeading) {
                Text("Feed").appFont(.xlSemibold).foregroundStyle(Color.Theme.foreground).fixedSize()
            }
            .sharedBackgroundVisibility(.hidden)
            ToolbarItemGroup(placement: .topBarTrailing) {
                ToolbarIconButton(systemImage: "envelope") {}
                    .accessibilityLabel("Messages")
                ToolbarIconButton(systemImage: "bell") {}
                    .overlay(alignment: .topTrailing) {
                        Circle().fill(Color.Theme.destructive).frame(width: 4, height: 4)
                            .offset(x: -4, y: 4)
                    }
                    .accessibilityLabel("Notifications")
            }
        }
        .overlay(alignment: .bottomTrailing) { FeedComposeButton { isComposing = true } }
        .feedDestinations()
        .sheet(isPresented: $isComposing) {
            NavigationStack {
                NewPostView { newPost in
                    withAnimation(Motion.spring) { posts.insert(newPost, at: 0) }
                }
            }
            .presentationDetents([.large])
            .presentationDragIndicator(.visible)
        }
    }

    private var emptyState: some View {
        VStack(spacing: Spacing.xs) {
            Text("Nothing here yet")
                .appFont(.lgMedium).foregroundStyle(Color.Theme.foreground)
                .appear()
            Text("Pull down to see what readers are saying.")
                .appFont(.base).foregroundStyle(Color.Theme.foregroundMuted)
                .multilineTextAlignment(.center)
                .appear(delay: Motion.stagger)
        }
        .padding(.horizontal, Spacing.lg)
        .padding(.top, 160)
        .frame(maxWidth: .infinity)
    }

    private func refresh() async {
        try? await Task.sleep(for: .seconds(1))
        if posts.isEmpty {
            withAnimation(Motion.spring) { posts = FeedMock.posts() }
        }
    }
}

#Preview("Feed") {
    NavigationStack { FeedView() }
        .environment(MockRepository())
}

#Preview("Feed - empty") {
    NavigationStack { FeedView(startEmpty: true) }
        .environment(MockRepository())
}
