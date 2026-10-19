import SwiftUI

/// Launch screen, laid out on the same 370 × 353 pt canvas as the design.
///
/// Back to front: soft color glows and emojis, three faint outer capsules,
/// book covers, then a frosted inner capsule (covers behind it appear blurred,
/// the parts outside stay sharp), the white core with the logo, and a bottom
/// fade into the background. Calls `onFinish` after `duration` seconds.
struct SplashView: View {
    var duration: Double = 2.6
    var onFinish: () -> Void = {}

    @State private var started = false
    @State private var logoVisible = false

    // MARK: Design data (positions are top-left origins in the 370×353 canvas)

    private struct Cover: Identifiable {
        let id: Int, image: String, center: CGPoint, size: CGFloat, rotation: Double
    }

    // Measured from the design render (canvas coordinates, centers).
    private let covers: [Cover] = [
        .init(id: 0, image: "cover-ikigai", center: CGPoint(x: 92, y: 80), size: 78, rotation: -16),
        .init(id: 1, image: "cover-the-lord-of-the-rings", center: CGPoint(x: 237, y: 56), size: 84, rotation: 12),
        .init(id: 2, image: "cover-1984", center: CGPoint(x: 318, y: 205), size: 80, rotation: 14),
        .init(id: 3, image: "cover-the-burning-island", center: CGPoint(x: 70, y: 232), size: 78, rotation: -38),
        .init(id: 4, image: "cover-dune", center: CGPoint(x: 226, y: 286), size: 88, rotation: 8),
    ]

    private struct Emoji: Identifiable {
        let id: Int, glyph: String, center: CGPoint, size: CGFloat
    }

    private let backEmojis: [Emoji] = [
        .init(id: 0, glyph: "📮", center: CGPoint(x: 36, y: 131.5), size: 34),
        .init(id: 1, glyph: "🧠", center: CGPoint(x: 84, y: 46.5), size: 30),
    ]
    private let midEmojis: [Emoji] = [
        .init(id: 2, glyph: "🔖", center: CGPoint(x: 339, y: 111), size: 30),
        .init(id: 3, glyph: "📕", center: CGPoint(x: 280, y: 47.5), size: 30),
    ]
    private let frontEmojis: [Emoji] = [
        .init(id: 4, glyph: "🎧", center: CGPoint(x: 137, y: 288.6), size: 30),
    ]

    var body: some View {
        ZStack {
            Color.Theme.background.ignoresSafeArea()

            ZStack {
                glows
                emojis(backEmojis)
                outerCapsule(width: 434, height: 540, x: -32, y: -93.5, delay: 0.42, strength: 0.35, softness: 10)
                emojis(midEmojis)
                outerCapsule(width: 362, height: 460, x: 4, y: -53.5, delay: 0.3, strength: 0.6, softness: 2)
                outerCapsule(width: 304, height: 384, x: 33, y: -15.5, delay: 0.18, strength: 0.85, softness: 0)
                emojis(frontEmojis)
                coversLayer(blurred: false)
                innerGlass
                bottomFade
            }
            .frame(width: 370, height: 353)
        }
        .onAppear {
            started = true
            withAnimation(Motion.pop.delay(0.22)) { logoVisible = true }
            Task {
                try? await Task.sleep(for: .seconds(duration))
                onFinish()
            }
        }
    }

    // MARK: Layers

    private var glows: some View {
        ZStack {
            glow(.purple, x: 10, y: 103, w: 146, h: 122)
            glow(.pink, x: 227, y: 83, w: 116, h: 95)
            glow(Color(red: 0.55, green: 0.6, blue: 1), x: 117, y: 9, w: 132, h: 64)
            glow(.cyan, x: 237, y: 11, w: 71, h: 59)
        }
        .blur(radius: 30)
        .opacity(started ? 0.75 : 0)
        .animation(.easeOut(duration: 1), value: started)
    }

    private func glow(_ color: Color, x: CGFloat, y: CGFloat, w: CGFloat, h: CGFloat) -> some View {
        Ellipse().fill(color).frame(width: w, height: h).position(x: x + w / 2, y: y + h / 2)
    }

    private func emojis(_ items: [Emoji]) -> some View {
        ZStack {
            ForEach(items) { item in
                Text(item.glyph)
                    .font(.system(size: item.size))
                    .floating(amplitude: 4, rotation: 5, period: 4 + Double(item.id % 3), phase: Double(item.id))
                    .position(item.center)
                    .scaleEffect(started ? 1 : 0.3)
                    .opacity(started ? 1 : 0)
                    .animation(.spring(response: 0.7, dampingFraction: 0.6).delay(0.3 + Double(item.id) * 0.05), value: started)
            }
        }
    }

    /// Outer Liquid Glass capsule. Outer rings get fainter (`strength`) and
    /// softer-edged (`softness` = edge blur radius).
    private func outerCapsule(width: CGFloat, height: CGFloat, x: CGFloat, y: CGFloat, delay: Double,
                              strength: Double, softness: CGFloat) -> some View {
        Color.clear
            .frame(width: width, height: height)
            .glassEffect(.clear, in: Capsule())
            .shadow(color: .black.opacity(0.05 * strength), radius: 24, y: 14)
            .compositingGroup()
            .blur(radius: softness)
            .opacity(strength)
            .position(x: x + width / 2, y: y + height / 2)
            // Grows out from behind the inner capsule.
            .scaleEffect(started ? 1 : 0.25)
            .opacity(started ? 1 : 0)
            .animation(.spring(response: 0.65, dampingFraction: 0.78).delay(delay), value: started)
    }

    private func coversLayer(blurred: Bool) -> some View {
        ZStack {
            ForEach(covers) { cover in
                Image(cover.image)
                    .resizable()
                    .scaledToFill()
                    .frame(width: cover.size, height: cover.size)
                    .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                    .shadow(color: .black.opacity(blurred ? 0 : 0.2), radius: 10, y: 6)
                    .rotationEffect(.degrees(cover.rotation))
                    .floating(amplitude: 3, rotation: 1.5, period: 5 + Double(cover.id % 3), phase: Double(cover.id))
                    .position(cover.center)
                    .scaleEffect(started ? 1 : 0.6)
                    .opacity(started ? 1 : 0)
                    .animation(.spring(response: 0.9, dampingFraction: 0.75).delay(0.15 + Double(cover.id) * 0.05), value: started)
            }
        }
        .blur(radius: blurred ? 14 : 0)
    }

    /// Inner Liquid Glass capsule (236×298 at 67, 27.5) over the covers, with the
    /// white core and logo on top.
    private var innerGlass: some View {
        let frame = CGRect(x: 67, y: 27.5, width: 236, height: 298)
        return ZStack {
            Color.clear
                .frame(width: frame.width, height: frame.height)
                .glassEffect(.clear, in: Capsule())
                .position(x: frame.midX, y: frame.midY)

            // White core (168×208 at 32, 45 inside the inner capsule).
            Capsule()
                .fill(Color.Theme.background)
                .shadow(color: .black.opacity(0.08), radius: 20, y: 8)
                .frame(width: 168, height: 208)
                .position(x: frame.minX + 32 + 84, y: frame.minY + 45 + 104)

            // Icon + wordmark (the wordmark follows the theme color).
            VStack(spacing: 6) {
                Image("logo-icon").resizable().scaledToFit().frame(height: 60)
                Text("Melora")
                    .font(.system(size: 24, weight: .heavy))
                    .italic()
                    .foregroundStyle(Color.Theme.foreground)
            }
            .frame(width: 110, height: 97)
                .position(x: frame.minX + 78.5 + 39.5, y: frame.minY + 100.5 + 48.5)
                .scaleEffect(logoVisible ? 1 : 0.6)
                .opacity(logoVisible ? 1 : 0)
                .blur(radius: logoVisible ? 0 : 8)
        }
        .scaleEffect(started ? 1 : 0.3)
        .opacity(started ? 1 : 0)
        .animation(.spring(response: 0.55, dampingFraction: 0.72).delay(0.05), value: started)
    }

    /// Fades the lower part into the background (402×341 at -16, 163.5).
    private var bottomFade: some View {
        LinearGradient(colors: [Color.Theme.background.opacity(0), Color.Theme.background], startPoint: .top, endPoint: .bottom)
            .frame(width: 402, height: 341)
            .position(x: -16 + 201, y: 163.5 + 170.5)
            .allowsHitTesting(false)
    }
}

#Preview {
    SplashView(duration: 3600)
}
