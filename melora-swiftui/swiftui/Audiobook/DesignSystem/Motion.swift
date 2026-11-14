import SwiftUI

// MARK: - Motion presets
//
// All animation in the app goes through these presets so timing feels
// consistent and can be tuned in one place. Every preset respects the
// system "Reduce Motion" setting: entrances become simple fades and
// looping ambient motion is disabled.

enum Motion {
    /// Default spring for entrances and state changes.
    static let spring = Animation.spring(response: 0.55, dampingFraction: 0.78)
    /// Bouncier spring for celebratory "pop" moments (badges, success states).
    static let pop = Animation.spring(response: 0.45, dampingFraction: 0.55)
    /// Calm ease for step and page changes.
    static let smooth = Animation.smooth(duration: 0.38)
    /// Delay between staggered elements.
    static let stagger: Double = 0.08
}

// MARK: Appear (scale + fade + rise)

private struct AppearModifier: ViewModifier {
    let delay: Double
    let scale: CGFloat
    let offset: CGFloat
    let animation: Animation

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var isVisible = false

    func body(content: Content) -> some View {
        content
            .opacity(isVisible ? 1 : 0)
            .scaleEffect(isVisible || reduceMotion ? 1 : scale)
            .offset(y: isVisible || reduceMotion ? 0 : offset)
            .onAppear {
                withAnimation(reduceMotion ? .easeOut(duration: 0.3) : animation.delay(delay)) {
                    isVisible = true
                }
            }
    }
}

extension View {
    /// Entrance animation: the view scales up, fades in and rises into place.
    func appear(
        delay: Double = 0,
        scale: CGFloat = 0.92,
        offset: CGFloat = 12,
        animation: Animation = Motion.spring
    ) -> some View {
        modifier(AppearModifier(delay: delay, scale: scale, offset: offset, animation: animation))
    }
}

// MARK: Floating (gentle ambient bobbing)

private struct FloatingModifier: ViewModifier {
    let amplitude: CGFloat
    let rotation: Double
    let period: Double
    let phase: Double

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var up = false

    func body(content: Content) -> some View {
        // Driven by a repeating ease-in-out animation (interpolated by the render
        // server) instead of per-frame updates, so it stays smooth on top of glass.
        content
            .offset(x: up ? amplitude * 0.4 : -amplitude * 0.4, y: up ? -amplitude : amplitude)
            .rotationEffect(.degrees(up ? rotation : -rotation))
            .onAppear {
                guard !reduceMotion else { return }
                let start = (phase.truncatingRemainder(dividingBy: 1) + 0.15) * period * 0.5
                withAnimation(.easeInOut(duration: period / 2).repeatForever(autoreverses: true).delay(start)) {
                    up = true
                }
            }
    }
}

extension View {
    /// Continuous, subtle floating motion for decorative background elements.
    func floating(amplitude: CGFloat = 6, rotation: Double = 4, period: Double = 4, phase: Double = 0) -> some View {
        modifier(FloatingModifier(amplitude: amplitude, rotation: rotation, period: period, phase: phase))
    }
}

// MARK: Breathing (slow scale pulse)

private struct BreathingModifier: ViewModifier {
    let amount: CGFloat
    let period: Double

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var expanded = false

    func body(content: Content) -> some View {
        content
            .scaleEffect(expanded ? 1 + amount : 1)
            .onAppear {
                guard !reduceMotion else { return }
                withAnimation(.easeInOut(duration: period / 2).repeatForever(autoreverses: true)) { expanded = true }
            }
    }
}

extension View {
    /// Slow, barely noticeable scale pulse that keeps a hero element alive.
    func breathing(amount: CGFloat = 0.02, period: Double = 4) -> some View {
        modifier(BreathingModifier(amount: amount, period: period))
    }
}

// MARK: Pressable button style

/// Shrinks and dims slightly while pressed. Use for any tappable card or button.
struct PressableStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.95 : 1)
            .opacity(configuration.isPressed ? 0.8 : 1)
            .animation(.spring(response: 0.25, dampingFraction: 0.7), value: configuration.isPressed)
    }
}

extension ButtonStyle where Self == PressableStyle {
    static var pressable: PressableStyle { PressableStyle() }
}
