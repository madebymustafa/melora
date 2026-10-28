import SwiftUI
import WidgetKit

/// The book in progress: cover, title, time left and a play button.
/// Home screen (small, medium) and Lock Screen (rectangular, circular).
struct ContinueListeningWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: WidgetStore.continueListeningKind, provider: SnapshotProvider()) { entry in
            ContinueListeningView(snapshot: entry.snapshot)
        }
        .configurationDisplayName("Continue Listening")
        .description("Pick up your audiobook where you left off.")
        .supportedFamilies([.systemSmall, .systemMedium, .accessoryRectangular, .accessoryCircular])
    }
}

struct ContinueListeningView: View {
    let snapshot: WidgetSnapshot
    @Environment(\.widgetFamily) private var family

    var body: some View {
        if let book = snapshot.nowPlaying {
            content(book)
                .widgetURL(WidgetLink.player)
        } else {
            empty
        }
    }

    @ViewBuilder
    private func content(_ book: WidgetSnapshot.NowPlaying) -> some View {
        switch family {
        case .systemMedium: medium(book)
        case .accessoryRectangular: rectangular(book)
        case .accessoryCircular: circular(book)
        default: small(book)
        }
    }

    // MARK: Home screen

    /// Full-bleed cover with the title and progress on a dark fade.
    private func small(_ book: WidgetSnapshot.NowPlaying) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Spacer()
                playButton(book, size: 32)
            }
            Spacer(minLength: 0)
            Text(book.title)
                .font(.system(size: 14, weight: .semibold))
                .lineLimit(1)
            Text(WidgetFormat.timeLeft(book.secondsLeft))
                .font(.system(size: 11, weight: .medium))
                .foregroundStyle(.white.opacity(0.75))
            WidgetProgressBar(value: book.progress)
                .padding(.top, 2)
        }
        .foregroundStyle(.white)
        .containerBackground(for: .widget) {
            ZStack {
                Image(book.coverImage).resizable().scaledToFill()
                LinearGradient(colors: [.black.opacity(0), .black.opacity(0.15), .black.opacity(0.8)],
                               startPoint: .top, endPoint: .bottom)
            }
        }
    }

    /// Cover on the left, details and a Listen button on the right, over a
    /// blurred cover backdrop like the player screen.
    private func medium(_ book: WidgetSnapshot.NowPlaying) -> some View {
        HStack(spacing: 14) {
            Image(book.coverImage)
                .resizable()
                .scaledToFill()
                .frame(width: 122, height: 122)
                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                .shadow(color: .black.opacity(0.35), radius: 8, y: 4)

            VStack(alignment: .leading, spacing: 0) {
                Text("Continue Listening")
                    .font(.system(size: 11, weight: .medium))
                    .foregroundStyle(.white.opacity(0.6))
                Text(book.title)
                    .font(.system(size: 16, weight: .semibold))
                    .lineLimit(1)
                    .padding(.top, 4)
                Text(book.author)
                    .font(.system(size: 12))
                    .foregroundStyle(.white.opacity(0.7))
                    .lineLimit(1)
                Spacer(minLength: 6)
                WidgetProgressBar(value: book.progress)
                HStack {
                    Text(WidgetFormat.timeLeft(book.secondsLeft))
                        .font(.system(size: 11, weight: .medium))
                        .foregroundStyle(.white.opacity(0.7))
                    Spacer()
                    Link(destination: WidgetLink.play) {
                        HStack(spacing: 4) {
                            Image(systemName: book.isPlaying ? "pause.fill" : "play.fill")
                                .font(.system(size: 10, weight: .bold))
                            Text(book.isPlaying ? "Playing" : "Listen")
                                .font(.system(size: 12, weight: .medium))
                        }
                        .foregroundStyle(.black)
                        .padding(.horizontal, 12)
                        .frame(height: 28)
                        .background(.white, in: Capsule())
                    }
                }
                .padding(.top, 8)
            }
        }
        .foregroundStyle(.white)
        .containerBackground(for: .widget) {
            ZStack {
                Image(book.coverImage).resizable().scaledToFill().blur(radius: 30).scaleEffect(1.4)
                Color.black.opacity(0.45)
            }
        }
    }

    private func playButton(_ book: WidgetSnapshot.NowPlaying, size: CGFloat) -> some View {
        Link(destination: WidgetLink.play) {
            Image(systemName: book.isPlaying ? "pause.fill" : "play.fill")
                .font(.system(size: size * 0.38, weight: .bold))
                .foregroundStyle(.black)
                .frame(width: size, height: size)
                .background(.white, in: Circle())
        }
    }

    // MARK: Lock Screen

    private func rectangular(_ book: WidgetSnapshot.NowPlaying) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Label(book.title, systemImage: "headphones")
                .font(.system(size: 14, weight: .semibold))
                .lineLimit(1)
            Text(WidgetFormat.timeLeft(book.secondsLeft))
                .font(.system(size: 12))
                .foregroundStyle(.secondary)
            ProgressView(value: book.progress)
                .tint(.primary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .containerBackground(for: .widget) { Color.clear }
    }

    private func circular(_ book: WidgetSnapshot.NowPlaying) -> some View {
        Gauge(value: book.progress) {
            Image(systemName: "headphones")
        } currentValueLabel: {
            Image(systemName: book.isPlaying ? "pause.fill" : "play.fill")
        }
        .gaugeStyle(.accessoryCircularCapacity)
        .containerBackground(for: .widget) { Color.clear }
    }

    // MARK: Empty

    private var empty: some View {
        VStack(spacing: 8) {
            Image("logo-icon").resizable().scaledToFit().frame(width: 32, height: 32)
            Text("Start a book to see it here")
                .font(.system(size: 12, weight: .medium))
                .multilineTextAlignment(.center)
                .foregroundStyle(Color.widgetForeground.opacity(0.7))
        }
        .containerBackground(for: .widget) { Color.widgetBackground }
    }
}

#Preview("Small", as: .systemSmall) {
    ContinueListeningWidget()
} timeline: {
    SnapshotEntry(date: .now, snapshot: .placeholder)
}

#Preview("Medium", as: .systemMedium) {
    ContinueListeningWidget()
} timeline: {
    SnapshotEntry(date: .now, snapshot: .placeholder)
}
