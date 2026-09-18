import SwiftUI

/// Gives a view a gentle 3D "holo card" feel:
/// - On appear it rises in, sways once while a glossy glare sweeps across it,
///   then settles flat and stays still.
/// - While touched, the touched point lifts toward the viewer and the glare
///   follows the finger; releasing springs it back.
///
/// ```swift
/// BookCover(book: book, width: 260).tiltEffect()
/// ```
struct TiltEffectModifier: ViewModifier {
    var maxAngle: Double = 12
    var cornerRadius: CGFloat = Radius.md

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var touch: CGPoint?        // normalized -1…1
    @State private var intro = CGPoint(x: 0.7, y: -0.5)
    @State private var appeared = false

    func body(content: Content) -> some View {
        if reduceMotion {
            content
        } else {
            let p = touch ?? intro
            Group {
                GeometryReader { geo in
                    content
                        .frame(width: geo.size.width, height: geo.size.height)
                        .overlay { glare(at: p).allowsHitTesting(false) }
                        .clipShape(RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
                        .rotation3DEffect(.degrees(Double(-p.y) * maxAngle), axis: (x: 1, y: 0, z: 0), perspective: 0.6)
                        .rotation3DEffect(.degrees(Double(p.x) * maxAngle), axis: (x: 0, y: 1, z: 0), perspective: 0.6)
                        .scaleEffect(touch == nil ? 1 : 1.04)
                        .contentShape(Rectangle())
                        .gesture(
                            DragGesture(minimumDistance: 0)
                                .onChanged { g in
                                    let x = (g.location.x / geo.size.width) * 2 - 1
                                    let y = (g.location.y / geo.size.height) * 2 - 1
                                    withAnimation(.interactiveSpring(response: 0.25, dampingFraction: 0.7)) {
                                        touch = CGPoint(x: min(max(x, -1), 1), y: min(max(y, -1), 1))
                                    }
                                }
                                .onEnded { _ in
                                    withAnimation(.spring(response: 0.6, dampingFraction: 0.6)) { touch = nil }
                                }
                        )
                }
            }
            .scaleEffect(appeared ? 1 : 0.86)
            .rotation3DEffect(.degrees(appeared ? 0 : 18), axis: (x: 1, y: 0, z: 0), perspective: 0.6)
            .opacity(appeared ? 1 : 0)
            .onAppear {
                withAnimation(.spring(response: 0.8, dampingFraction: 0.7).delay(0.05)) { appeared = true }
                // One entrance sway, then come to rest.
                withAnimation(.easeInOut(duration: 1.2).delay(0.2)) { intro = CGPoint(x: -0.45, y: 0.3) }
                withAnimation(.spring(response: 0.9, dampingFraction: 0.65).delay(1.4)) { intro = .zero }
            }
        }
    }

    /// Specular highlight that sits opposite the tilt, like light on glass.
    private func glare(at p: CGPoint) -> some View {
        LinearGradient(
            stops: [
                .init(color: .white.opacity(0), location: 0),
                .init(color: .white.opacity(0.28), location: 0.45),
                .init(color: .white.opacity(0.05), location: 0.6),
                .init(color: .white.opacity(0), location: 1),
            ],
            startPoint: UnitPoint(x: 0.5 - p.x * 0.6 - 0.4, y: 0.5 - p.y * 0.6 - 0.4),
            endPoint: UnitPoint(x: 0.5 - p.x * 0.6 + 0.6, y: 0.5 - p.y * 0.6 + 0.6)
        )
        .blendMode(.plusLighter)
    }
}

extension View {
    /// Interactive 3D tilt with a moving glass glare. See `TiltEffectModifier`.
    func tiltEffect(maxAngle: Double = 12, cornerRadius: CGFloat = Radius.md) -> some View {
        modifier(TiltEffectModifier(maxAngle: maxAngle, cornerRadius: cornerRadius))
    }
}
