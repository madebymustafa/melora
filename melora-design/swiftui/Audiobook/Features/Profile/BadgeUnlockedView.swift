import SwiftUI

// MARK: - BadgeUnlockedView
//
// Celebration sheet for a newly earned badge: a glass medal pops in with a
// glow, a confetti burst and a success haptic.

struct BadgeUnlockedView: View {
    let badge: ProfileBadge
    let onClose: () -> Void

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var revealed = false
    @State private var burstStart: Date?
    @State private var isSharing = false

    init(badge: ProfileBadge = .sciFiVoyager, onClose: @escaping () -> Void) {
        self.badge = badge
        self.onClose = onClose
    }

    var body: some View {
        VStack(spacing: Spacing.lg) {
            header
            Spacer(minLength: 0)
            medal
            Text("You've just earned the \(badge.name) badge. \(badge.message)")
                .appFont(.base)
                .foregroundStyle(Color.Theme.foreground(0.8))
                .multilineTextAlignment(.center)
                .opacity(revealed ? 1 : 0)
                .offset(y: revealed ? 0 : 12)
            // Sits the medal above the vertical center.
            Spacer(minLength: 0)
            Spacer(minLength: 0)
            actions
        }
        .padding(Spacing.md)
        .background(Color.Theme.elevated.ignoresSafeArea())
        .sensoryFeedback(.success, trigger: revealed) { _, new in new }
        .sheet(isPresented: $isSharing) {
            ProfileShareSheet(text: "I just unlocked the \(badge.name) badge!")
                .presentationDetents([.medium, .large])
        }
        .task {
            try? await Task.sleep(for: .milliseconds(300))
            withAnimation(reduceMotion ? .easeOut(duration: 0.3) : Motion.pop) { revealed = true }
            burstStart = .now
        }
    }

    // MARK: Pieces

    private var header: some View {
        GoalSheetHeader(title: "Badge Unlocked!", onClose: onClose)
    }

    private var medal: some View {
        ZStack {
            if let burstStart, !reduceMotion {
                ConfettiBurst(start: burstStart)
                    .allowsHitTesting(false)
            }
            BadgeArt(badge: badge, size: 220)
                .scaleEffect(revealed ? 1 : 0.2)
                .rotationEffect(.degrees(revealed || reduceMotion ? 0 : -25))
                .opacity(revealed ? 1 : 0)
            BadgeLabel(title: badge.name, font: .lg)
                .offset(y: 92)
                .scaleEffect(revealed ? 1 : 0.6)
                .opacity(revealed ? 1 : 0)
        }
        .frame(height: 280)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text(badge.name))
    }

    private var actions: some View {
        VStack(spacing: Spacing.sm) {
            Button { isSharing = true } label: {
                HStack(spacing: Spacing.xs) {
                    LucideIcon("upload", size: 16)
                    Text("Share").appFont(.smMedium)
                }
                .foregroundStyle(Color.Theme.primaryForeground)
                .frame(maxWidth: .infinity)
                .frame(height: 48)
                .background(Color.Theme.primary, in: Capsule())
            }
            .buttonStyle(.pressable)
            Button(action: onClose) {
                Text("Continue")
                    .appFont(.smMedium)
                    .foregroundStyle(Color.Theme.foreground(0.8))
                    .frame(maxWidth: .infinity)
                    .frame(height: 48)
                    .overlay { Capsule().strokeBorder(Color.Theme.border, lineWidth: 1) }
            }
            .buttonStyle(.pressable)
        }
        .opacity(revealed ? 1 : 0)
        .offset(y: revealed ? 0 : 20)
    }
}

// MARK: - Confetti

private nonisolated struct ConfettiPiece: Sendable {
    let angle: Double
    let speed: Double
    let size: Double
    let spin: Double
    let colorIndex: Int
    let isRound: Bool
}

/// One-shot confetti burst drawn with `Canvas`, fading out after ~3 seconds.
private struct ConfettiBurst: View {
    let start: Date
    private let pieces: [ConfettiPiece]
    private let palette: [Color] = [
        Color.Theme.star, Color.Theme.successBright, Color.Theme.destructive,
        Color.Theme.foreground, Color.Theme.info
    ]

    init(start: Date) {
        self.start = start
        var seed: UInt64 = 7
        func next() -> Double {
            seed = seed &* 6_364_136_223_846_793_005 &+ 1_442_695_040_888_963_407
            return Double(seed >> 33) / Double(1 << 31)
        }
        pieces = (0..<70).map { _ in
            ConfettiPiece(
                angle: next() * 2 * .pi,
                speed: 140 + next() * 220,
                size: 6 + next() * 7,
                spin: (next() - 0.5) * 14,
                colorIndex: Int(next() * 5) % 5,
                isRound: next() > 0.7
            )
        }
    }

    var body: some View {
        let pieces = pieces
        let palette = palette
        let start = start
        TimelineView(.animation) { context in
            Canvas { gc, size in
                let t = context.date.timeIntervalSince(start)
                guard t >= 0, t < 3.2 else { return }
                let fade = 1 - max(0, (t - 1.8) / 1.4)
                for piece in pieces {
                    let drag = 1 - exp(-2.2 * t)
                    let x = size.width / 2 + cos(piece.angle) * piece.speed * drag
                    let y = size.height / 2 + sin(piece.angle) * piece.speed * drag + 260 * t * t * 0.5
                    var layer = gc
                    layer.opacity = fade
                    layer.translateBy(x: x, y: y)
                    layer.rotate(by: .radians(piece.spin * t))
                    let rect = CGRect(x: -piece.size / 2, y: -piece.size / 4, width: piece.size, height: piece.size / 2)
                    let shape = piece.isRound ? Path(ellipseIn: rect) : Path(roundedRect: rect, cornerRadius: 1.5)
                    layer.fill(shape, with: .color(palette[piece.colorIndex]))
                }
            }
        }
    }
}

#Preview {
    NavigationStack { BadgeUnlockedView(onClose: {}) }
        .environment(MockRepository())
}
