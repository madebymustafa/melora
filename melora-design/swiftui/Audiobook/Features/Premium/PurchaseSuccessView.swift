import SwiftUI

/// "All Set!" — shown after a successful premium purchase.
///
/// The artwork (glass capsules, glow, confirmation seal) is a bitmap exported
/// from the design; the party emoji are live text laid over it. The design uses
/// the same fixed dark surface in both appearances. The art fades and scales in,
/// then the title, message and button follow.
struct PurchaseSuccessView: View {
    var onContinue: () -> Void = {}

    @State private var artVisible = false
    private let bg = Color(hex: 0x0C0C0C)

    private struct Piece: Identifiable {
        let id: Int
        let emoji: String
        let center: CGPoint
        let size: CGFloat
        let rotation: Double
    }

    /// Emoji centers measured in the 370 × 353 card coordinate space of the design.
    private let pieces: [Piece] = [
        .init(id: 0, emoji: "🚀", center: CGPoint(x: 36, y: 131.5), size: 36, rotation: -30),
        .init(id: 1, emoji: "🎉", center: CGPoint(x: 84, y: 46.5), size: 36, rotation: -15),
        .init(id: 2, emoji: "🔖", center: CGPoint(x: 86, y: 112), size: 36, rotation: 15),
        .init(id: 3, emoji: "🎉", center: CGPoint(x: 280, y: 47.5), size: 36, rotation: -15),
        .init(id: 4, emoji: "🎉", center: CGPoint(x: 287, y: 288.5), size: 36, rotation: -15),
        .init(id: 5, emoji: "🎉", center: CGPoint(x: 97.5, y: 222), size: 72, rotation: -60),
        .init(id: 6, emoji: "🎉", center: CGPoint(x: 281, y: 182), size: 96, rotation: -4.6),
    ]

    var body: some View {
        ZStack {
            bg.ignoresSafeArea()

            VStack(spacing: 28) {
                card
                texts
            }
            .frame(maxHeight: .infinity)
            .padding(.top, 56)
            .padding(.bottom, Spacing.md)

            Button(action: onContinue) {
                Text("Start Listening")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundStyle(Color.black)
                    .frame(maxWidth: .infinity)
                    .frame(height: 48)
                    .background(Color(hex: 0xF3F3F3), in: Capsule())
            }
            .buttonStyle(.pressable)
            .padding(.horizontal, Spacing.md)
            .frame(maxHeight: .infinity, alignment: .bottom)
            .padding(.bottom, Spacing.md)
            .appear(delay: 0.9)
        }
        .ignoresSafeArea(edges: .bottom)
        .sensoryFeedback(.success, trigger: artVisible)
        .onAppear {
            withAnimation(.spring(response: 0.8, dampingFraction: 0.8).delay(0.1)) { artVisible = true }
        }
    }

    /// 370 × 353 placeholder box; the 402 × 698 artwork overflows it exactly as in the design.
    private var card: some View {
        Color.clear
            .frame(width: 370, height: 353)
            .overlay(alignment: .topLeading) {
                Image("purchase-success-art")
                    .resizable()
                    .frame(width: 402, height: 698.33)
                    .offset(x: -16, y: -53.5)
            }
            .overlay(alignment: .topLeading) {
                confetti
            }
            .scaleEffect(artVisible ? 1 : 0.92)
            .opacity(artVisible ? 1 : 0)
    }

    private var confetti: some View {
        ZStack(alignment: .topLeading) {
            ForEach(pieces) { piece in
                Text(piece.emoji)
                    .font(.system(size: piece.size))
                    .rotationEffect(.degrees(piece.rotation))
                    .position(piece.center)
            }
        }
        .frame(width: 370, height: 353, alignment: .topLeading)
        .mask {
            // Keep the emoji out of the dark core (168 × 228 capsule at 101, 62.5).
            Rectangle()
                .overlay {
                    Capsule()
                        .frame(width: 168, height: 228)
                        .position(x: 101 + 84, y: 62.5 + 114)
                        .blendMode(.destinationOut)
                }
                .compositingGroup()
                .frame(width: 370, height: 353)
        }
        .allowsHitTesting(false)
    }

    private var texts: some View {
        VStack(spacing: Spacing.xs) {
            Text("All Set!")
                .font(.system(size: 18, weight: .semibold))
                .foregroundStyle(Color(hex: 0xFAFAFA).opacity(0.9))
                .frame(height: 28)
                .appear(delay: 0.55)
            Text("Your subscription is confirmed.\nHappy listening! 🎧")
                .font(.system(size: 14))
                .lineSpacing(5)
                .multilineTextAlignment(.center)
                .foregroundStyle(Color(hex: 0xFAFAFA).opacity(0.7))
                .appear(delay: 0.65)
        }
        .frame(maxWidth: .infinity)
        .padding(.horizontal, Spacing.md)
    }
}

#Preview("Purchase success") {
    PurchaseSuccessView()
}
