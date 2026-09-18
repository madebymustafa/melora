import SwiftUI

// MARK: - Glass
//
// The kit uses Apple's native Liquid Glass (iOS 27+) for translucent
// surfaces. These helpers keep the look consistent across screens.
//
// - `appGlass(in:)`      a standard glass surface in any shape.
// - `GlassRing`          a glass stadium ring with a hollow center, used for
//                        hero illustrations (e.g. the purchase success screen).

extension View {
    /// Applies the kit's standard glass surface.
    /// - Parameters:
    ///   - shape: The glass outline.
    ///   - tint: Optional color tint mixed into the glass.
    ///   - interactive: Glass reacts to touches (stretch + highlight).
    func appGlass<S: Shape>(in shape: S, tint: Color? = nil, interactive: Bool = false) -> some View {
        var glass = Glass.regular
        if let tint { glass = glass.tint(tint) }
        if interactive { glass = glass.interactive() }
        return glassEffect(glass, in: shape)
    }

    /// Clear, highly transparent glass. Best over colorful, moving content.
    func clearGlass<S: Shape>(in shape: S) -> some View {
        glassEffect(.clear, in: shape)
    }
}

/// A vertical stadium-shaped glass ring with a hollow center.
///
/// Content behind the ring is refracted and blurred through the glass,
/// while the center stays open.
struct GlassRing: View {
    var thickness: CGFloat = 32
    var edgeOpacity: Double = 0.35

    var body: some View {
        Capsule()
            .fill(.clear)
            .clearGlass(in: Capsule())
            .mask {
                Capsule()
                    .strokeBorder(lineWidth: thickness)
            }
            .overlay {
                // Subtle specular rim on the outer and inner edges.
                Capsule()
                    .strokeBorder(
                        LinearGradient(
                            colors: [.white.opacity(edgeOpacity), .white.opacity(0.05), .white.opacity(edgeOpacity * 0.6)],
                            startPoint: .top, endPoint: .bottom
                        ),
                        lineWidth: 1
                    )
            }
            .overlay {
                Capsule()
                    .inset(by: thickness)
                    .strokeBorder(.white.opacity(edgeOpacity * 0.5), lineWidth: 0.5)
            }
    }
}
