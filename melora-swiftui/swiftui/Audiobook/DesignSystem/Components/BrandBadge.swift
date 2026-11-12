import SwiftUI

/// The Melora logo on a dark disc inside a purple-to-magenta ring
/// (used on Gift and Premium screens).
struct BrandBadge: View {
    var size: CGFloat = 100

    var body: some View {
        ZStack {
            Circle()
                .fill(AngularGradient(colors: [
                    Color(p3Dark: (0.35, 0.18, 0.45), p3Light: (0.35, 0.18, 0.45)),
                    Color(p3Dark: (0.62, 0.18, 0.55), p3Light: (0.62, 0.18, 0.55)),
                    Color(p3Dark: (0.45, 0.16, 0.25), p3Light: (0.45, 0.16, 0.25)),
                    Color(p3Dark: (0.35, 0.18, 0.45), p3Light: (0.35, 0.18, 0.45)),
                ], center: .center))
                .overlay(Circle().strokeBorder(.white.opacity(0.25), lineWidth: 0.75))
            Circle()
                .fill(Color(hex: 0x121316))
                .padding(size * 0.2)
            Image("logo-icon")
                .resizable()
                .scaledToFit()
                .frame(height: size * 0.56)
                .offset(x: size * 0.02, y: -size * 0.04)
        }
        .frame(width: size, height: size)
        .shadow(color: Color(p3Dark: (0.62, 0.18, 0.55), p3Light: (0.62, 0.18, 0.55)).opacity(0.35), radius: 18, y: 6)
        .accessibilityHidden(true)
    }
}

#Preview { BrandBadge().padding().background(Color.black) }
