import SwiftUI

/// Half-arc progress hero: translucent glass rings, fanned book covers, emoji and soft glows
/// behind a dark core that shows the completed percentage, wrapped by a white progress arc.
/// The lower half fades into the card.
struct GoalProgressHero: View {
    let progress: Double

    @State private var shown = 0.0

    private static let cardFill = Color(dark: 0x1A1B1F, light: 0xFFFFFF)
    private let center = CGPoint(x: 189, y: 169.5)

    private struct Cover {
        let name: String
        let size: CGSize
        let angle: Double
        let center: CGPoint
    }

    private let covers: [Cover] = [
        Cover(name: "cover-1984", size: CGSize(width: 84, height: 100), angle: 22, center: CGPoint(x: 321, y: 102)),
        Cover(name: "cover-dune", size: CGSize(width: 96, height: 114), angle: 12, center: CGPoint(x: 229.5, y: 82)),
        Cover(name: "cover-the-two-towers", size: CGSize(width: 88, height: 112), angle: -14, center: CGPoint(x: 148.5, y: 97.5)),
        Cover(name: "cover-ikigai", size: CGSize(width: 80, height: 100), angle: -20, center: CGPoint(x: 92.5, y: 138))
    ]

    var body: some View {
        ZStack(alignment: .topLeading) {
            glow(Color(hex: 0xF472B6), CGRect(x: 10, y: 103, width: 146, height: 122))
            glow(Color(hex: 0x38BDF8), CGRect(x: 117, y: 9, width: 132, height: 64))
            glow(Color(hex: 0xFB923C), CGRect(x: 227, y: 83, width: 116, height: 95))

            ring(diameter: 435, at: CGPoint(x: 189, y: 176.5))
            ring(diameter: 363, at: CGPoint(x: 189, y: 176.5))

            emoji("\u{1F4EE}", size: 34, at: CGPoint(x: 36, y: 131))
            emoji("\u{1F9E0}", size: 28, at: CGPoint(x: 84, y: 46))
            emoji("\u{1F516}", size: 28, at: CGPoint(x: 339, y: 111))
            emoji("\u{1F4D5}", size: 28, at: CGPoint(x: 280, y: 47))

            ForEach(covers.indices, id: \.self) { index in
                let cover = covers[index]
                Image(cover.name)
                    .resizable()
                    .scaledToFill()
                    .frame(width: cover.size.width, height: cover.size.height)
                    .clipShape(RoundedRectangle(cornerRadius: 6, style: .continuous))
                    .rotationEffect(.degrees(cover.angle))
                    .position(cover.center)
            }

            ring(diameter: 305, at: CGPoint(x: 189, y: 176.5))

            // Dark core with the percentage.
            Circle()
                .fill(Color.black.opacity(0.88))
                .frame(width: 173, height: 173)
                .position(center)
            VStack(spacing: Spacing.xxs) {
                Text("\(Int((progress * 100).rounded()))%")
                    .font(.system(size: 28, weight: .semibold))
                    .contentTransition(.numericText(value: progress))
                Text("Completed")
                    .appFont(.xs)
                    .opacity(0.7)
            }
            .foregroundStyle(.white)
            .position(x: 189, y: 144)

            // Half-arc track and progress.
            Circle()
                .trim(from: 0.5, to: 1)
                .stroke(.white.opacity(0.22), style: StrokeStyle(lineWidth: 6, lineCap: .round))
                .frame(width: 191, height: 191)
                .position(center)
            Circle()
                .trim(from: 0.5, to: 0.5 + 0.5 * min(max(shown, 0), 1))
                .stroke(.white, style: StrokeStyle(lineWidth: 6, lineCap: .round))
                .frame(width: 191, height: 191)
                .position(center)

        }
        // The artwork is laid out on the 370 pt design canvas and stays centered
        // while the card itself fills the available width.
        .frame(width: 370, height: 198, alignment: .topLeading)
        .frame(maxWidth: .infinity)
        .overlay(alignment: .bottom) {
            LinearGradient(colors: [Self.cardFill.opacity(0), Self.cardFill], startPoint: .top, endPoint: .bottom)
                .frame(height: 80)
        }
        .background(Self.cardFill)
        .clipShape(RoundedRectangle(cornerRadius: Radius.lg, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: Radius.lg, style: .continuous)
                .strokeBorder(Color.Theme.border, lineWidth: 0.5)
        }
        .onAppear {
            withAnimation(.spring(response: 1.0, dampingFraction: 0.85).delay(0.2)) { shown = progress }
        }
        .onChange(of: progress) { _, value in
            withAnimation(Motion.spring) { shown = value }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text("Goal progress"))
        .accessibilityValue(Text("\(Int((progress * 100).rounded()))%"))
    }

    private func glow(_ color: Color, _ rect: CGRect) -> some View {
        Ellipse()
            .fill(color.opacity(0.5))
            .frame(width: rect.width, height: rect.height)
            .blur(radius: 24)
            .position(x: rect.midX, y: rect.midY)
    }

    /// A thin ring of clear glass; covers behind it refract and blur.
    private func ring(diameter: CGFloat, at point: CGPoint) -> some View {
        let width: CGFloat = diameter > 400 ? 34 : diameter > 340 ? 28 : 22
        return Color.clear
            .frame(width: diameter, height: diameter)
            .glassEffect(.clear, in: HeroGlassBand(width: width))
            .position(point)
    }

    private func emoji(_ text: String, size: CGFloat, at point: CGPoint) -> some View {
        Text(text)
            .font(.system(size: size))
            .position(point)
    }
}

/// Circular band used for the glass rings.
private struct HeroGlassBand: Shape {
    let width: CGFloat

    nonisolated func path(in rect: CGRect) -> Path {
        Path(ellipseIn: rect).subtracting(Path(ellipseIn: rect.insetBy(dx: width, dy: width)))
    }
}
