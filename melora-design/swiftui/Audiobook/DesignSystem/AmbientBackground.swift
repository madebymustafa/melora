import SwiftUI

/// A softly moving mesh gradient. Place it behind glass elements so the
/// refraction is clearly visible. Generated in code — no image licensing.
///
/// ```swift
/// ZStack {
///     AmbientMeshBackground(colors: [.purple, .pink, .orange])
///     content.appGlass(in: Circle())
/// }
/// ```
struct AmbientMeshBackground: View {
    /// 2–4 accent colors; they are spread over a 3×3 mesh.
    var colors: [Color]
    var speed: Double = 0.35

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        TimelineView(.animation(paused: reduceMotion)) { context in
            let t = reduceMotion ? 0 : Float(context.date.timeIntervalSinceReferenceDate * speed)
            MeshGradient(
                width: 3, height: 3,
                points: [
                    [0, 0], [0.5, 0], [1, 0],
                    [0, 0.5], [0.5 + 0.18 * cos(t), 0.5 + 0.14 * sin(t * 1.3)], [1, 0.5],
                    [0, 1], [0.5, 1], [1, 1],
                ],
                colors: meshColors
            )
        }
    }

    private var meshColors: [Color] {
        let base = Color.Theme.background
        let palette = colors.isEmpty ? [Color.purple, .pink, .orange] : colors
        func c(_ i: Int) -> Color { palette[i % palette.count] }
        return [
            base, c(0).opacity(0.55), base,
            c(1).opacity(0.6), c(2).opacity(0.85), c(0).opacity(0.6),
            base, c(1).opacity(0.5), base,
        ]
    }
}

#Preview {
    AmbientMeshBackground(colors: [.purple, .pink, .orange])
        .ignoresSafeArea()
}
