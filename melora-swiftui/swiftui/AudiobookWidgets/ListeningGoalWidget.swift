import SwiftUI
import WidgetKit

/// Daily listening goal and the week's progress rings (the same day rings as Home).
/// Home screen (small, medium) and Lock Screen (circular, inline).
struct ListeningGoalWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: WidgetStore.listeningGoalKind, provider: SnapshotProvider()) { entry in
            ListeningGoalView(goal: entry.snapshot.goal)
                .widgetURL(WidgetLink.goals)
        }
        .configurationDisplayName("Listening Goal")
        .description("Track today's goal and your weekly streak.")
        .supportedFamilies([.systemSmall, .systemMedium, .accessoryCircular, .accessoryInline])
    }
}

struct ListeningGoalView: View {
    let goal: WidgetSnapshot.Goal
    @Environment(\.widgetFamily) private var family

    private var todayProgress: Double {
        goal.dailyGoalMinutes > 0 ? min(Double(goal.minutesToday) / Double(goal.dailyGoalMinutes), 1) : 0
    }

    var body: some View {
        switch family {
        case .systemMedium: medium
        case .accessoryCircular: circular
        case .accessoryInline: inline
        default: small
        }
    }

    // MARK: Home screen

    private var small: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack {
                Text("Daily Goal")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(Color.widgetForeground.opacity(0.6))
                Spacer()
                streak
            }
            Spacer(minLength: 0)
            ZStack {
                ring(todayProgress, lineWidth: 8)
                VStack(spacing: 0) {
                    Text("\(goal.minutesToday)")
                        .font(.system(size: 26, weight: .semibold))
                        .contentTransition(.numericText())
                    Text("of \(goal.dailyGoalMinutes) min")
                        .font(.system(size: 10, weight: .medium))
                        .foregroundStyle(Color.widgetForeground.opacity(0.6))
                }
            }
            .frame(width: 92, height: 92)
            .frame(maxWidth: .infinity)
            Spacer(minLength: 0)
        }
        .foregroundStyle(Color.widgetForeground)
        .containerBackground(for: .widget) { Color.widgetBackground }
    }

    private var medium: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .firstTextBaseline) {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Listening Goal")
                        .font(.system(size: 15, weight: .semibold))
                    Text("\(goal.minutesToday) of \(goal.dailyGoalMinutes) min today")
                        .font(.system(size: 12))
                        .foregroundStyle(Color.widgetForeground.opacity(0.6))
                }
                Spacer()
                streak
            }
            Spacer(minLength: 0)
            HStack(spacing: 0) {
                ForEach(goal.days.indices, id: \.self) { index in
                    if index > 0 { Spacer(minLength: 4) }
                    day(index)
                }
            }
        }
        .foregroundStyle(Color.widgetForeground)
        .containerBackground(for: .widget) { Color.widgetBackground }
    }

    private var streak: some View {
        HStack(spacing: 3) {
            Image(systemName: "flame.fill")
                .foregroundStyle(.orange)
            Text("\(goal.streakDays)")
        }
        .font(.system(size: 12, weight: .semibold))
    }

    private func ring(_ value: Double, lineWidth: CGFloat) -> some View {
        ZStack {
            Circle().stroke(Color.widgetForeground.opacity(0.15), lineWidth: lineWidth)
            Circle().trim(from: 0, to: value)
                .stroke(Color.widgetForeground, style: StrokeStyle(lineWidth: lineWidth, lineCap: .round))
                .rotationEffect(.degrees(-90))
        }
    }

    /// Weekday letter over a progress ring; a check when the day's goal was met.
    private func day(_ index: Int) -> some View {
        let value = goal.days[index]
        let isToday = index == goal.todayIndex
        return VStack(spacing: 6) {
            Text(letter(index))
                .font(.system(size: 11, weight: .medium))
                .foregroundStyle(Color.widgetForeground.opacity(isToday ? 1 : 0.5))
            ZStack {
                Circle().fill(Color.widgetForeground.opacity(isToday ? 0.12 : 0.06))
                if value >= 1 {
                    Image(systemName: "checkmark")
                        .font(.system(size: 11, weight: .bold))
                } else {
                    Text("\(dayNumber(index))")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundStyle(Color.widgetForeground.opacity(0.6))
                }
            }
            .frame(width: 30, height: 30)
            .overlay { ring(value, lineWidth: 1.5).frame(width: 36, height: 36) }
            .frame(width: 36, height: 36)
        }
    }

    private func date(_ index: Int) -> Date {
        Calendar.current.date(byAdding: .day, value: index - goal.todayIndex, to: .now) ?? .now
    }

    private func dayNumber(_ index: Int) -> Int { Calendar.current.component(.day, from: date(index)) }

    private func letter(_ index: Int) -> String {
        let weekday = Calendar.current.component(.weekday, from: date(index)) - 1
        return Calendar.current.veryShortWeekdaySymbols[weekday]
    }

    // MARK: Lock Screen

    private var circular: some View {
        Gauge(value: todayProgress) {
            Image(systemName: "headphones")
        } currentValueLabel: {
            Text("\(goal.minutesToday)")
        }
        .gaugeStyle(.accessoryCircular)
        .containerBackground(for: .widget) { Color.clear }
    }

    private var inline: some View {
        Label("\(goal.minutesToday)/\(goal.dailyGoalMinutes) min · \(goal.streakDays)-day streak",
              systemImage: "flame.fill")
            .containerBackground(for: .widget) { Color.clear }
    }
}

#Preview("Small", as: .systemSmall) {
    ListeningGoalWidget()
} timeline: {
    SnapshotEntry(date: .now, snapshot: .placeholder)
}

#Preview("Medium", as: .systemMedium) {
    ListeningGoalWidget()
} timeline: {
    SnapshotEntry(date: .now, snapshot: .placeholder)
}
