import SwiftUI

/// Three-page introduction shown on first launch.
///
/// The illustration cross-fades and scales between pages, the text slides in
/// the swipe direction and the page indicator stretches to the active page.
/// Swipe left/right or use the buttons.
struct WalkthroughView: View {
    var onFinish: () -> Void = {}

    struct Page: Identifiable {
        let id: Int
        let image: String
        let title: LocalizedStringKey
        let message: LocalizedStringKey
    }

    static let pages: [Page] = [
        Page(id: 0, image: "walkthrough-1",
             title: "Discover stories you'll love",
             message: "Explore books, audiobooks, and genres tailored to your taste, from timeless classics to hidden gems."),
        Page(id: 1, image: "walkthrough-2",
             title: "Read or listen, anytime",
             message: "Your stories, always with you, wherever life takes you, in every moment."),
        Page(id: 2, image: "walkthrough-3",
             title: "Share your journey",
             message: "Earn badges, post reviews, and see what friends are reading, build your own reading story."),
    ]

    @State private var index = 0
    @State private var direction: Edge = .trailing
    @State private var dragOffset: CGFloat = 0

    private var isLast: Bool { index == Self.pages.count - 1 }

    var body: some View {
        ZStack(alignment: .top) {
            Color.Theme.background.ignoresSafeArea()

            illustration

            card
                .frame(height: 458)
                .padding(.horizontal, Spacing.md)
                .frame(maxHeight: .infinity, alignment: .bottom)
                .padding(.bottom, Spacing.md)
                .appear(delay: 0.1, scale: 0.96, offset: 40)
        }
        .ignoresSafeArea(edges: .bottom)
        .gesture(swipe)
        .sensoryFeedback(.selection, trigger: index)
    }

    // MARK: Illustration

    /// 402×603 picture; the second page sits higher, as in the design.
    private var illustration: some View {
        ZStack {
            ForEach(Self.pages) { page in
                if page.id == index {
                    Image(page.image)
                        .resizable()
                        .scaledToFill()
                        .frame(maxWidth: .infinity)
                        .frame(height: 603)
                        .clipped()
                        .offset(x: dragOffset * 0.4, y: page.id == 1 ? -35 : 16)
                        .transition(.asymmetric(
                            insertion: .scale(scale: 1.08).combined(with: .opacity),
                            removal: .scale(scale: 0.94).combined(with: .opacity)
                        ))
                }
            }
        }
        .frame(height: 603, alignment: .top)
        .frame(maxHeight: .infinity, alignment: .top)
        .ignoresSafeArea(edges: .top)
    }

    // MARK: Card

    private var card: some View {
        VStack(spacing: 0) {
            ZStack(alignment: .top) {
                ForEach(Self.pages) { page in
                    if page.id == index {
                        VStack(spacing: Spacing.sm) {
                            Text(page.title)
                                .font(.system(size: 24, weight: .medium))
                                .lineSpacing(3)
                                .foregroundStyle(Color.Theme.foreground)
                            Text(page.message)
                                .font(.system(size: 13))
                                .lineSpacing(3)
                                .foregroundStyle(Color.Theme.foreground(0.7))
                        }
                        .multilineTextAlignment(.center)
                        .frame(maxWidth: .infinity)
                        .transition(.asymmetric(
                            insertion: .move(edge: direction).combined(with: .opacity),
                            removal: .move(edge: direction == .trailing ? .leading : .trailing).combined(with: .opacity)
                        ))
                    }
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
            .padding(.top, 96)
            .clipped()

            VStack(spacing: 28) {
                PageIndicator(count: Self.pages.count, index: index)

                Button { advance(by: 1) } label: {
                    Text(isLast ? "Get started" : "Next")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundStyle(Color.Theme.primaryForeground)
                        .frame(maxWidth: .infinity)
                        .frame(height: 48)
                        .background(Color.Theme.primary, in: Capsule())
                }
                .buttonStyle(.pressable)
            }
        }
        .padding(Spacing.md)
        .frame(maxWidth: .infinity)
        .background(Color.Theme.elevated, in: RoundedRectangle(cornerRadius: 28, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 28, style: .continuous)
                .strokeBorder(Color.Theme.border, lineWidth: 0.5)
        )
        .overlay(alignment: .topTrailing) {
            if !isLast {
                Button("Skip", action: onFinish)
                    .font(.system(size: 11, weight: .medium))
                    .foregroundStyle(Color.Theme.foreground(0.4))
                    .padding(.horizontal, 20)
                    .padding(.vertical, 14)
                    .contentShape(Rectangle())
                    .buttonStyle(.plain)
                    .padding(.top, 8)
                    .padding(.trailing, 7)
                    .transition(.opacity)
            }
        }
    }

    // MARK: Navigation

    private var swipe: some Gesture {
        DragGesture(minimumDistance: 20)
            .onChanged { dragOffset = $0.translation.width }
            .onEnded { value in
                let step = value.translation.width < -60 ? 1 : value.translation.width > 60 ? -1 : 0
                withAnimation(Motion.spring) { dragOffset = 0 }
                if step != 0 { advance(by: step, finishAtEnd: false) }
            }
    }

    private func advance(by step: Int, finishAtEnd: Bool = true) {
        let next = index + step
        guard Self.pages.indices.contains(next) else {
            if next >= Self.pages.count, finishAtEnd { onFinish() }
            return
        }
        direction = step > 0 ? .trailing : .leading
        withAnimation(Motion.spring) { index = next }
    }
}

/// Capsule dots; the active one stretches.
struct PageIndicator: View {
    let count: Int
    let index: Int

    var body: some View {
        HStack(spacing: 8) {
            ForEach(0..<count, id: \.self) { i in
                Capsule()
                    .fill(Color.Theme.foreground(i == index ? 0.8 : 0.3))
                    .frame(width: i == index ? 36 : 12, height: 4)
            }
        }
        .animation(Motion.spring, value: index)
    }
}

#Preview {
    WalkthroughView()
}
