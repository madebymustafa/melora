import SwiftUI

/// Compact player shown above the tab bar (`tabViewBottomAccessory`).
/// Adapts to the inline (minimized tab bar) placement automatically.
struct MiniPlayer: View {
    @Environment(PlayerStore.self) private var player
    @Environment(\.tabViewBottomAccessoryPlacement) private var placement

    var body: some View {
        if let book = player.book {
            HStack(spacing: Spacing.sm) {
                BookCover(book: book, width: 36, cornerRadius: 6)

                VStack(alignment: .leading, spacing: 2) {
                    Text(book.title)
                        .appFont(.smMedium)
                        .foregroundStyle(Color.Theme.foreground)
                        .lineLimit(1)
                    if placement != .inline {
                        Text(timeRemaining)
                            .appFont(.xs)
                            .foregroundStyle(Color.Theme.foreground(0.6))
                            .contentTransition(.numericText())
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)

                Button { player.togglePlayPause() } label: {
                    Image(systemName: player.isPlaying ? "pause.fill" : "play.fill")
                        .font(.system(size: 18, weight: .semibold))
                        .contentTransition(.symbolEffect(.replace))
                        .frame(width: 36, height: 36)
                }
                .buttonStyle(.pressable)
                .sensoryFeedback(.impact(weight: .light), trigger: player.isPlaying)

                if placement != .inline {
                    Button { player.skip(by: 15) } label: {
                        Image(systemName: "goforward.15")
                            .font(.system(size: 17, weight: .semibold))
                            .frame(width: 36, height: 36)
                    }
                    .buttonStyle(.pressable)
                }
            }
            .foregroundStyle(Color.Theme.foreground)
            .padding(.horizontal, Spacing.sm)
            .overlay(alignment: .bottom) {
                ProgressView(value: min(max(player.progress, 0), 1))
                    .tint(Color.Theme.foreground(0.8))
                    .padding(.horizontal, Spacing.md)
            }
        }
    }

    private var timeRemaining: String {
        "\(DurationFormat.clock(player.duration - player.currentTime)) left"
    }
}
