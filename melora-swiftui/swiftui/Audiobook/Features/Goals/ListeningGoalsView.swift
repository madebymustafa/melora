import SwiftUI

/// Listening goals with Period and Daily tabs.
///
/// Period shows long-term progress toward a book target, a half-arc hero and the
/// achievement badges. Daily shows a scrolling calendar of listening days.
struct ListeningGoalsView: View {
    @Environment(MockRepository.self) private var repo

    @State private var tab = 0   // 0 = Period, 1 = Daily
    @State private var dailyMinutes = 30
    @State private var periodBooks = 90
    @State private var periodDays = 365
    @State private var showSheet = false
    @State private var presentedBadge: ProfileBadge?

    private let booksFinished = 56
    private let daysRemaining = 138

    private var todayMinutes: Int { (repo.user?.minutesListenedThisWeek ?? 0) / 5 }
    /// Overall period progress shown in the hero and the progress bar.
    private let periodProgress = 0.74

    var body: some View {
        ScrollView {
            VStack(spacing: Spacing.md) {
                if tab == 1 { dailyContent } else { periodContent }
            }
            .padding(.horizontal, Spacing.md)
            .padding(.bottom, Spacing.xl)
        }
        .background(Color.Theme.background)
        .navigationTitle("Listening Goals")
        .navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $showSheet) {
            SetPeriodGoalSheet(books: $periodBooks, days: $periodDays, minutes: $dailyMinutes, initialTab: tab)
        }
        .sheet(item: $presentedBadge) { badge in
            BadgeUnlockedView(badge: badge) { presentedBadge = nil }
        }
        .animation(Motion.spring, value: tab)
        .task {
            if let goal = repo.user?.dailyGoalMinutes { dailyMinutes = goal }
        }
    }

    // MARK: Daily

    private var dailyContent: some View {
        VStack(alignment: .leading, spacing: Spacing.lg) {
            HStack {
                GoalSegmentedControl(options: ["Period", "Daily"], selection: $tab)
                    .frame(width: 150)
                Spacer()
                editGoalButton(fullWidth: false)
            }
            GoalCalendar(dailyGoal: dailyMinutes, todayMinutes: todayMinutes, books: repo.books)
        }
        .goalCard()
        .transition(.opacity)
    }

    // MARK: Period

    private var periodContent: some View {
        VStack(spacing: Spacing.md) {
            VStack(alignment: .leading, spacing: Spacing.md) {
                GoalSegmentedControl(options: ["Period", "Daily"], selection: $tab)
                    .frame(width: 150)

                VStack(spacing: Spacing.sm) {
                    HStack {
                        HStack(spacing: Spacing.xs) {
                            LucideIcon("circle-dashed", size: 16)
                            Text("Progress").appFont(.base)
                        }
                        .foregroundStyle(Color.Theme.foreground(0.7))
                        Spacer()
                        Text("\(Int((periodProgress * 100).rounded()))%")
                            .appFont(.lgMedium)
                            .foregroundStyle(Color.Theme.foreground)
                    }
                    ProgressBar(value: periodProgress)
                    HStack(alignment: .top) {
                        stat("Book Finished", icon: "book-open", value: booksFinished, total: periodBooks)
                        stat("Days Remaining", icon: "calendar", value: daysRemaining, total: periodDays)
                    }
                    .padding(.top, Spacing.xs)
                }

                HStack(spacing: Spacing.sm) {
                    ShareLink(item: "I've finished \(booksFinished) of \(periodBooks) books this year!") {
                        HStack(spacing: Spacing.xs) {
                            LucideIcon("upload", size: 14)
                            Text("Share").appFont(.smMedium)
                        }
                        .foregroundStyle(Color.Theme.foreground)
                        .padding(.horizontal, Spacing.md)
                        .frame(height: 34)
                        .overlay { Capsule().strokeBorder(Color.Theme.border, lineWidth: 1) }
                    }
                    editGoalButton(fullWidth: true)
                }
            }
            .goalCard()

            GoalProgressHero(progress: periodProgress)

            achievements
        }
        .transition(.opacity)
    }

    private func editGoalButton(fullWidth: Bool) -> some View {
        Button { showSheet = true } label: {
            Text("Edit Goal")
                .appFont(.smMedium)
                .foregroundStyle(Color.Theme.primaryForeground)
                .padding(.horizontal, Spacing.md)
                .frame(maxWidth: fullWidth ? .infinity : nil)
                .frame(height: 34)
                .background(Color.Theme.primary, in: Capsule())
        }
        .buttonStyle(.pressable)
    }

    private func stat(_ title: LocalizedStringKey, icon: String, value: Int, total: Int) -> some View {
        HStack(alignment: .top, spacing: Spacing.xs) {
            LucideIcon(icon, size: 16)
                .foregroundStyle(Color.Theme.foreground(0.7))
            VStack(alignment: .leading, spacing: Spacing.xxs) {
                Text(title)
                    .appFont(.xs)
                    .foregroundStyle(Color.Theme.foreground(0.7))
                Text("\(Text("\(value)").foregroundStyle(Color.Theme.foreground))/\(total)")
                    .appFont(.baseMedium)
                    .foregroundStyle(Color.Theme.foregroundMuted)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var achievements: some View {
        VStack(alignment: .leading, spacing: Spacing.lg) {
            VStack(alignment: .leading, spacing: Spacing.xxs) {
                Text("Achievements")
                    .appFont(.xsMedium)
                    .foregroundStyle(Color.Theme.foreground)
                Text("Collect badges as you read and listen.")
                    .appFont(.xs)
                    .foregroundStyle(Color.Theme.foreground(0.7))
            }
            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: Spacing.sm), count: 3), spacing: 28) {
                ForEach(Array(ProfileBadge.samples.enumerated()), id: \.element.id) { index, badge in
                    Button { presentedBadge = badge } label: {
                        ZStack(alignment: .bottom) {
                            BadgeArt(badge: badge, size: 100)
                            BadgeLabel(title: badge.name)
                        }
                    }
                    .buttonStyle(.pressable)
                    .appear(delay: Double(index) * 0.03)
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .goalCard()
    }
}

// MARK: - Pieces

/// Native progress bar that fills with a spring.
private struct ProgressBar: View {
    let value: Double
    @State private var shown: Double = 0

    var body: some View {
        ProgressView(value: shown)
            .tint(Color.Theme.primary)
            .onAppear { withAnimation(.spring(response: 0.9, dampingFraction: 0.8).delay(0.2)) { shown = value } }
        .onChange(of: value) { _, new in withAnimation(Motion.spring) { shown = new } }
    }
}

/// Vertically stacked months, each with a weekday header and a day grid.
private struct GoalCalendar: View {
    let dailyGoal: Int
    let todayMinutes: Int
    let books: [Book]

    private let calendar = Calendar.current
    private let today = Date()
    private let monthCount = 4

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.lg) {
            ForEach(0..<monthCount, id: \.self) { offset in
                month(offset: offset)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func month(offset: Int) -> some View {
        let base = calendar.date(from: calendar.dateComponents([.year, .month], from: today)) ?? today
        let first = calendar.date(byAdding: .month, value: offset, to: base) ?? base
        let days = calendar.range(of: .day, in: .month, for: first)?.count ?? 30
        let lead = calendar.component(.weekday, from: first) - 1
        let todayNumber = offset == 0 ? calendar.component(.day, from: today) : nil
        let symbols = calendar.veryShortStandaloneWeekdaySymbols

        return VStack(alignment: .leading, spacing: Spacing.sm) {
            Text(first, format: .dateTime.month(.abbreviated))
                .appFont(.xsMedium)
                .foregroundStyle(Color.Theme.foreground(0.9))
            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 0), count: 7), spacing: Spacing.xs) {
                ForEach(cells(symbols: symbols, lead: lead, days: days)) { cell in
                    switch cell.kind {
                    case .weekday(let symbol):
                        Text(symbol)
                            .appFont(.xs)
                            .foregroundStyle(Color.Theme.foregroundMuted)
                    case .blank:
                        Color.clear.frame(height: 40)
                    case .day(let day):
                        DayCell(
                            day: day,
                            progress: progress(day: day, todayNumber: todayNumber),
                            cover: cover(day: day, offset: offset),
                            isToday: day == todayNumber
                        )
                    }
                }
            }
        }
    }

    private struct Cell: Identifiable {
        enum Kind { case weekday(String), blank, day(Int) }
        let id: String
        let kind: Kind
    }

    /// Weekday headers, leading blanks and the days of the month as one flat list with unique ids.
    private func cells(symbols: [String], lead: Int, days: Int) -> [Cell] {
        symbols.enumerated().map { Cell(id: "w\($0.offset)", kind: .weekday($0.element)) }
            + (0..<lead).map { Cell(id: "b\($0)", kind: .blank) }
            + (1...days).map { Cell(id: "d\($0)", kind: .day($0)) }
    }

    /// Fraction of the daily goal listened: sample data for past days, real minutes for today.
    private func progress(day: Int, todayNumber: Int?) -> Double {
        guard let todayNumber else { return 0 }
        if day == todayNumber { return Double(todayMinutes) / Double(max(dailyGoal, 1)) }
        if day > todayNumber { return 0 }
        let bucket = (day * 7 + 3) % 10
        switch bucket {
        case 0...2: return 0
        case 3...5: return 0.35 + Double(bucket - 3) * 0.2
        default: return 1
        }
    }

    private func cover(day: Int, offset: Int) -> String? {
        guard !books.isEmpty else { return nil }
        return books[(day * 5 + offset) % books.count].coverImage
    }
}

/// One calendar day: plain number, or a cover thumbnail with a progress ring.
private struct DayCell: View {
    let day: Int
    let progress: Double
    let cover: String?
    let isToday: Bool

    private let gold = Color(p3Dark: (0.98, 0.75, 0.14), p3Light: (0.92, 0.65, 0.02))

    var body: some View {
        let done = progress >= 1
        ZStack {
            if isToday {
                Circle().fill(gold.opacity(0.18))
                Circle().strokeBorder(gold, lineWidth: 2)
            } else if progress > 0, let cover {
                Image(cover)
                    .resizable()
                    .scaledToFill()
                    .frame(width: 34, height: 34)
                    .clipShape(Circle())
                    .overlay { Circle().fill(.black.opacity(done ? 0.55 : 0.35)) }
                Circle()
                    .stroke(Color.Theme.foreground(0.25), lineWidth: 2)
                if !done {
                    Circle()
                        .trim(from: 0, to: min(progress, 1))
                        .stroke(Color.Theme.foreground, style: StrokeStyle(lineWidth: 2, lineCap: .round))
                        .rotationEffect(.degrees(-90))
                }
            }
            if done && !isToday {
                Image(systemName: "checkmark")
                    .font(.system(size: 12, weight: .bold))
                    .foregroundStyle(.white)
            } else {
                Text("\(day)")
                    .appFont(.xs)
                    .foregroundStyle(progress > 0 && !isToday ? Color.white : Color.Theme.foreground(0.7))
            }
        }
        .frame(width: 36, height: 36)
        .frame(maxWidth: .infinity, minHeight: 40)
    }
}

#Preview {
    NavigationStack { ListeningGoalsView() }
        .environment(MockRepository())
}
