import SwiftUI

/// A laurel branch that draws itself in once when it appears (SF Symbols
/// "Draw On" animation), followed by a single golden shine. Use a pair
/// (`.leading` / `.trailing`) around a title.
///
/// ```swift
/// HStack { AnimatedLaurel(side: .leading); Text("Editor's Pick"); AnimatedLaurel(side: .trailing) }
/// ```
struct AnimatedLaurel: View {
    enum Side { case leading, trailing }

    var side: Side = .leading
    var color: Color = Color.Theme.warning
    var height: CGFloat = 40
    var delay: Double = 0

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var isDrawn = false
    @State private var shine: CGFloat = -1

    private var symbol: String { side == .leading ? "laurel.leading" : "laurel.trailing" }

    var body: some View {
        ZStack {
            if isDrawn {
                laurel
                    .foregroundStyle(color)
                    .transition(.symbolEffect(.drawOn.byLayer))
            }
        }
        .frame(width: height * 0.6, height: height)
        .overlay {
            // One-off shine sweeping up the branch.
            LinearGradient(colors: [.clear, .white.opacity(0.9), .clear], startPoint: .top, endPoint: .bottom)
                .frame(height: height * 0.4)
                .offset(y: -shine * height)
                .blendMode(.plusLighter)
                .mask(laurel)
                .allowsHitTesting(false)
        }
        .onAppear(perform: play)
        .accessibilityHidden(true)
    }

    private var laurel: some View {
        Image(systemName: symbol)
            .font(.system(size: height * 0.85, weight: .regular))
    }

    private func play() {
        guard !reduceMotion else { isDrawn = true; return }
        withAnimation(.easeOut(duration: 0.9).delay(delay)) { isDrawn = true }
        withAnimation(.easeInOut(duration: 0.9).delay(delay + 1.0)) { shine = 1 }
    }
}

#Preview {
    HStack(spacing: 12) {
        AnimatedLaurel(side: .leading)
        Text("Editor's Pick").font(.title3.bold())
        AnimatedLaurel(side: .trailing)
    }
    .padding()
}
