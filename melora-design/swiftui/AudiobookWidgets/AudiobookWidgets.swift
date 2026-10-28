import SwiftUI
import WidgetKit

@main
struct AudiobookWidgetBundle: WidgetBundle {
    var body: some Widget {
        ContinueListeningWidget()
        ListeningGoalWidget()
    }
}

// MARK: - Timeline

struct SnapshotEntry: TimelineEntry {
    let date: Date
    let snapshot: WidgetSnapshot
}

/// Both widgets read the same snapshot. The app reloads them when playback
/// changes, so a single entry is enough; the daily refresh rolls the week over.
struct SnapshotProvider: TimelineProvider {
    func placeholder(in context: Context) -> SnapshotEntry {
        SnapshotEntry(date: .now, snapshot: .placeholder)
    }

    func getSnapshot(in context: Context, completion: @escaping (SnapshotEntry) -> Void) {
        completion(SnapshotEntry(date: .now, snapshot: context.isPreview ? .placeholder : WidgetStore.load()))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<SnapshotEntry>) -> Void) {
        let entry = SnapshotEntry(date: .now, snapshot: WidgetStore.load())
        let tomorrow = Calendar.current.startOfDay(for: .now.addingTimeInterval(86_400))
        completion(Timeline(entries: [entry], policy: .after(tomorrow)))
    }
}

// MARK: - Shared styling

extension Color {
    /// Kit background and foreground tokens (see `DesignSystem/Theme.swift` in the app).
    static let widgetBackground = Color(UIColor { $0.userInterfaceStyle == .dark
        ? UIColor(red: 0x12 / 255, green: 0x13 / 255, blue: 0x16 / 255, alpha: 1)
        : UIColor(red: 0xF8 / 255, green: 0xFA / 255, blue: 0xFC / 255, alpha: 1) })
    static let widgetForeground = Color(UIColor { $0.userInterfaceStyle == .dark
        ? UIColor(red: 0xFA / 255, green: 0xFA / 255, blue: 0xFA / 255, alpha: 1)
        : UIColor(red: 0x0A / 255, green: 0x0A / 255, blue: 0x0A / 255, alpha: 1) })
}

enum WidgetFormat {
    /// "2h 27m left" / "45m left".
    static func timeLeft(_ seconds: Int) -> String {
        let hours = seconds / 3600, minutes = (seconds % 3600) / 60
        return hours > 0 ? "\(hours)h \(minutes)m left" : "\(minutes)m left"
    }
}

/// Thin rounded progress bar used by the kit's "Keep Listening" cards.
struct WidgetProgressBar: View {
    let value: Double
    var tint: Color = .white

    var body: some View {
        GeometryReader { proxy in
            ZStack(alignment: .leading) {
                Capsule().fill(tint.opacity(0.25))
                Capsule().fill(tint).frame(width: proxy.size.width * min(max(value, 0), 1))
            }
        }
        .frame(height: 4)
    }
}
