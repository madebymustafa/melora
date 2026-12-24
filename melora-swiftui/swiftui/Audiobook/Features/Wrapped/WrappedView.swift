import SwiftUI

/// Instagram-style "year in listening" story.
///
/// Tap the right or left side to move between slides, press and hold to pause,
/// and swipe down (or tap the close button) to dismiss.
struct WrappedView: View {
    var onClose: () -> Void = {}

    @Environment(MockRepository.self) private var repo
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    @State private var index: Int
    @State private var segmentStart = Date()
    @State private var accumulated: TimeInterval = 0
    @State private var isHolding = false
    @State private var pressBegan: Date?
    @State private var holdTask: Task<Void, Never>?
    @State private var dragY: CGFloat = 0
    @State private var music = WrappedMusic()
    @State private var showShare = false
    /// Direction of the last slide change, for the cube transition.
    @State private var forward = true
    @Environment(PlayerStore.self) private var player

    private let slides = WrappedSlide.allCases
    private let slideDuration: TimeInterval = 6

    init(onClose: @escaping () -> Void = {}) {
        self.onClose = onClose
        _index = State(initialValue: 0)
    }

    /// Starts on a specific slide; handy for previews.
    init(startAt: Int, onClose: @escaping () -> Void = {}) {
        self.onClose = onClose
        _index = State(initialValue: max(0, min(startAt, WrappedSlide.allCases.count - 1)))
    }

    var body: some View {
        let stats = WrappedStats(repo: repo)
        GeometryReader { proxy in
            // Full screen; slides turn like the faces of a cube, as in Instagram stories.
            // The whole stack ignores the safe area and the insets are applied by hand:
            // a transitioning view that ignores the safe area on its own is laid out
            // inside it until the turn ends, which left a band under the status bar.
            let insets = proxy.safeAreaInsets
            let width = proxy.size.width + insets.leading + insets.trailing
            ZStack {
                WrappedSlideView(slide: slides[index], stats: stats, insets: insets)
                    .id(index)
                    .transition(reduceMotion ? .opacity : .cube(width: width, forward: forward))
                chrome(stats: stats)
                    .padding(insets)
            }
            .frame(width: width, height: proxy.size.height + insets.top + insets.bottom)
            .ignoresSafeArea()
            .scaleEffect(1 - min(dragY, 300) / 300 * 0.12)
            .offset(y: dragY)
            .gesture(storyGesture(width: width))
            .sensoryFeedback(.impact(weight: .light), trigger: index)
        }
        // Extend the current slide's color behind the status bar and home indicator.
        .background(Color(hex: 0x0A0A0A).ignoresSafeArea())
        // The story palettes are always dark, so keep status bar and glass in dark style.
        .preferredColorScheme(.dark)
        .task(id: ClockKey(index: index, holding: isHolding)) { await runTimer() }
        .onAppear {
            if player.isPlaying { player.pause() }
            music.start()
        }
        .onDisappear { music.stop() }
        .onChange(of: isHolding) { _, holding in music.setPaused(holding) }
        .sheet(isPresented: $showShare) {
            WrappedShareSheet(stats: stats, onReplay: replay, onClose: {
                showShare = false
                onClose()
            })
        }
    }

    // MARK: Chrome

    private func chrome(stats: WrappedStats) -> some View {
        let palette = slides[index].palette
        return VStack(spacing: Spacing.xs) {
            HStack(spacing: Spacing.xs) {
                ForEach(0..<segmentCount, id: \.self) { segment in
                    segmentBar(segment, ink: palette.ink)
                }
            }
            HStack {
                Avatar(image: repo.user?.avatarImage ?? "avatar-person-06", symbol: stats.userSymbol, size: 24)
                Spacer()
                HStack(spacing: Spacing.lg - Spacing.xxs) {
                    Button { music.toggleMute() } label: {
                        Image(systemName: music.isMuted ? "speaker.slash" : "speaker.wave.2")
                            .font(.system(size: 17, weight: .regular))
                            .contentTransition(.symbolEffect(.replace))
                            .frame(width: 24, height: 24)
                    }
                    .accessibilityLabel(music.isMuted ? "Unmute music" : "Mute music")
                    Button(action: onClose) { KitIcon("xmark", size: 20) }
                        .accessibilityLabel("Close")
                }
                .foregroundStyle(palette.ink)
            }
        }
        .padding(.horizontal, Spacing.md)
        .padding(.top, Spacing.lg + Spacing.xs)
        .frame(maxHeight: .infinity, alignment: .top)
        .opacity(isHolding ? 0.3 : 1)
        .animation(.easeOut(duration: 0.2), value: isHolding)
    }

    /// One story segment per slide, so the bars always match the slide on screen.
    private var segmentCount: Int { slides.count }

    private func segmentBar(_ segment: Int, ink: Color) -> some View {
        Capsule()
            .fill(ink.opacity(0.3))
            .frame(height: 2)
            .overlay(alignment: .leading) {
                GeometryReader { proxy in
                    TimelineView(.animation(paused: isHolding)) { context in
                        let fill = segment < index ? 1 : segment > index ? 0 : fraction(at: context.date)
                        Capsule().fill(ink).frame(width: proxy.size.width * fill)
                    }
                }
            }
            .accessibilityHidden(true)
    }

    // MARK: Timing

    private struct ClockKey: Equatable {
        let index: Int
        let holding: Bool
    }

    private func fraction(at date: Date) -> Double {
        let running = isHolding ? 0 : date.timeIntervalSince(segmentStart)
        return min(1, max(0, (accumulated + running) / slideDuration))
    }

    private func runTimer() async {
        guard !isHolding, !showShare else { return }
        do { try await Task.sleep(for: .seconds(max(0, slideDuration - accumulated))) } catch { return }
        go(to: index + 1)
    }

    /// Restarts the story from the first slide.
    private func replay() {
        showShare = false
        go(to: 0)
    }

    private func go(to target: Int) {
        // Past the last slide: the story is over, offer to share it.
        if target >= slides.count {
            showShare = true
            return
        }
        let clamped = max(0, min(target, slides.count - 1))
        guard clamped != index else {
            accumulated = 0
            segmentStart = Date()
            return
        }
        accumulated = 0
        segmentStart = Date()
        forward = clamped > index
        withAnimation(reduceMotion ? .easeInOut(duration: 0.25) : .smooth(duration: 0.5)) { index = clamped }
    }

    private func setHolding(_ holding: Bool) {
        guard holding != isHolding else { return }
        if holding {
            accumulated += Date().timeIntervalSince(segmentStart)
        } else {
            segmentStart = Date()
        }
        isHolding = holding
    }

    // MARK: Gestures

    private func storyGesture(width: CGFloat) -> some Gesture {
        DragGesture(minimumDistance: 0)
            .onChanged { value in
                if pressBegan == nil {
                    pressBegan = Date()
                    holdTask = Task {
                        try? await Task.sleep(for: .milliseconds(220))
                        guard !Task.isCancelled else { return }
                        setHolding(true)
                    }
                }
                if value.translation.height > 0 { dragY = value.translation.height }
            }
            .onEnded { value in
                holdTask?.cancel()
                holdTask = nil
                pressBegan = nil
                let wasHolding = isHolding
                setHolding(false)
                let moved = max(abs(value.translation.width), abs(value.translation.height))
                if value.translation.height > 120 {
                    onClose()
                } else if moved < 12, !wasHolding {
                    go(to: value.location.x < width * 0.33 ? index - 1 : index + 1)
                }
                withAnimation(Motion.spring) { dragY = 0 }
            }
    }
}

// MARK: - Slide transition

/// One face of a cube turn. `side` is where the face sits when it is not
/// facing the viewer (+1 right, -1 left); it hinges on the edge it shares
/// with the center face, so the pivot never changes mid-animation.
private struct CubeFace: Transition {
    let width: CGFloat
    let side: CGFloat

    func body(content: Content, phase: TransitionPhase) -> some View {
        let amount = phase.isIdentity ? 0 : side
        content
            .rotation3DEffect(.degrees(amount * 90), axis: (x: 0, y: 1, z: 0),
                              anchor: side > 0 ? .leading : .trailing, perspective: 0.35)
            .offset(x: amount * width)
            .brightness(phase.isIdentity ? 0 : -0.3)
    }
}

private extension AnyTransition {
    /// Instagram-style cube: forward turns to the right-hand face.
    static func cube(width: CGFloat, forward: Bool) -> AnyTransition {
        .asymmetric(insertion: AnyTransition(CubeFace(width: width, side: forward ? 1 : -1)),
                    removal: AnyTransition(CubeFace(width: width, side: forward ? -1 : 1)))
    }
}

#Preview {
    WrappedView()
        .environment(MockRepository())
}

#Preview("Authors") {
    WrappedView(startAt: 2)
        .environment(MockRepository())
}
