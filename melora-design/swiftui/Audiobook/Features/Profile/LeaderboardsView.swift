import SwiftUI

// MARK: - LeaderboardsView
//
// Listening-time ranking with a period switcher, a top-3 podium and a list
// that highlights the current user.

struct LeaderboardsView: View {
    @Environment(MockRepository.self) private var repo
    @State private var period: LeaderboardPeriod = .week
    @State private var risen = false

    private var entries: [LeaderboardEntry] {
        LeaderboardMock.entries(for: period, user: repo.user)
    }

    var body: some View {
        let entries = entries
        ScrollView {
            VStack(spacing: Spacing.lg) {
                ProfileSegmentedControl(options: LeaderboardPeriod.allCases, title: { $0.title }, selection: $period)
                    .appear()

                if entries.count >= 3 {
                    LeaderboardPodium(first: entries[0], second: entries[1], third: entries[2], risen: risen)
                }

                VStack(spacing: Spacing.xxs) {
                    ForEach(Array(entries.dropFirst(3).enumerated()), id: \.element.id) { index, entry in
                        LeaderboardRow(rank: index + 4, entry: entry)
                            .appear(delay: Motion.stagger * Double(min(index, 6)), offset: 20)
                            .profileScrollFade()
                    }
                }
            }
            .padding(.horizontal, Spacing.md)
            .padding(.bottom, Spacing.xl)
        }
        .background(Color.Theme.background)
        .navigationTitle("Leaderboards \u{1F3C6}")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Image("icon-ellipsis-vertical")
                    .renderingMode(.template)
                    .foregroundStyle(Color.Theme.foreground)
                    .accessibilityHidden(true)
            }
        }
        .task(id: period) {
            risen = false
            try? await Task.sleep(for: .milliseconds(120))
            withAnimation(.spring(response: 0.7, dampingFraction: 0.72)) { risen = true }
        }
    }
}

// MARK: - Podium

private struct LeaderboardPodium: View {
    let first: LeaderboardEntry
    let second: LeaderboardEntry
    let third: LeaderboardEntry
    let risen: Bool

    var body: some View {
        HStack(alignment: .bottom, spacing: 0) {
            column(second, rank: 2, avatar: 70)
            column(first, rank: 1, avatar: 84)
                .offset(y: -14)
            column(third, rank: 3, avatar: 70)
        }
        .padding(.top, Spacing.md)
        .animation(Motion.spring, value: first.id)
    }

    /// Ring / badge color per rank (P3): gold, green, purple.
    private func rankColor(_ rank: Int) -> Color {
        switch rank {
        case 1: Color(p3Dark: (1.0, 0.65, 0.05), p3Light: (0.96, 0.6, 0.02))
        case 2: Color(p3Dark: (0.1, 0.78, 0.55), p3Light: (0.05, 0.7, 0.48))
        default: Color(p3Dark: (0.6, 0.38, 1.0), p3Light: (0.52, 0.3, 0.95))
        }
    }

    private func column(_ entry: LeaderboardEntry, rank: Int, avatar: CGFloat) -> some View {
        let color = rankColor(rank)
        return VStack(spacing: 6) {
            ZStack {
                if rank == 1 {
                    HStack(spacing: avatar * 0.62) {
                        AnimatedLaurel(side: .leading, color: color, height: avatar * 0.62, delay: 0.3)
                        AnimatedLaurel(side: .trailing, color: color, height: avatar * 0.62, delay: 0.3)
                    }
                    .offset(y: avatar * 0.12)
                }

                ProfileAvatar(symbol: entry.symbol, image: entry.image, size: avatar)
                    .padding(3)
                    .overlay { Circle().strokeBorder(color, lineWidth: 2.5) }
                    .scaleEffect(risen ? 1 : 0.6)
                    .opacity(risen ? 1 : 0)
                    .animation(.spring(response: 0.55, dampingFraction: 0.7).delay(Double(rank) * 0.08), value: risen)

                // Rank seal, top-right.
                Text("#\(rank)")
                    .font(.system(size: rank == 1 ? 17 : 14, weight: .bold))
                    .foregroundStyle(.white)
                    .frame(width: rank == 1 ? 40 : 34, height: rank == 1 ? 40 : 34)
                    .background(ProfileMedalShape(lobes: 8).fill(color))
                    .offset(x: avatar * 0.42, y: -avatar * 0.4)

                // Hours pill overlapping the bottom edge.
                Text("\(entry.hours) hours")
                    .appFont(.xsMedium)
                    .foregroundStyle(Color.Theme.foreground(0.8))
                    .contentTransition(.numericText(value: Double(entry.hours)))
                    .padding(.horizontal, Spacing.xs)
                    .padding(.vertical, 4)
                    .background(Color.Theme.elevated, in: Capsule())
                    .overlay(Capsule().strokeBorder(Color.Theme.border, lineWidth: 0.5))
                    .offset(y: avatar / 2 + 4)
            }
            .frame(height: avatar + 6)

            Text(entry.name)
                .appFont(.baseMedium)
                .foregroundStyle(Color.Theme.foreground)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
                .padding(.top, Spacing.sm)
        }
        .frame(maxWidth: .infinity)
        .accessibilityElement(children: .combine)
    }
}

// MARK: - Row

private struct LeaderboardRow: View {
    let rank: Int
    let entry: LeaderboardEntry

    var body: some View {
        HStack(spacing: Spacing.sm) {
            Text("#\(rank)")
                .appFont(.smMedium)
                .foregroundStyle(Color(hex: 0x422006))
                .frame(width: 44, height: 44)
                .background(ProfileMedalShape(lobes: 8).fill(Color(p3Dark: (0.99, 0.82, 0.25), p3Light: (0.99, 0.78, 0.2))))

            VStack(alignment: .leading, spacing: 2) {
                Text(entry.name).appFont(.baseMedium).foregroundStyle(Color.Theme.foreground)
                Text("\(entry.hours) hours")
                    .appFont(.sm)
                    .foregroundStyle(Color.Theme.foregroundMuted)
                    .contentTransition(.numericText(value: Double(entry.hours)))
            }
            Spacer()
            changeLabel
            ProfileAvatar(symbol: entry.symbol, image: entry.image, size: 48)
        }
        .padding(.horizontal, Spacing.sm)
        .padding(.vertical, Spacing.xs)
        .accessibilityElement(children: .combine)
    }

    @ViewBuilder
    private var changeLabel: some View {
        if entry.change == 0 {
            Text("\u{2014}").appFont(.sm).foregroundStyle(Color.Theme.foregroundMuted)
        } else {
            VStack(spacing: 2) {
                Text("\(abs(entry.change))")
                    .appFont(.sm)
                    .foregroundStyle(Color.Theme.foreground)
                Image(systemName: entry.change > 0 ? "chevron.up" : "chevron.down")
                    .font(.system(size: 11, weight: .bold))
                    .foregroundStyle(entry.change > 0 ? Color.Theme.successBright : Color.Theme.destructive)
            }
        }
    }
}

// MARK: - Mock data

/// Time window of the leaderboard.
enum LeaderboardPeriod: CaseIterable, Hashable {
    case week, month, allTime

    var title: LocalizedStringKey {
        switch self {
        case .week: "This Week"
        case .month: "This Month"
        case .allTime: "All Time"
        }
    }
}

struct LeaderboardEntry: Identifiable {
    let id: String
    let name: String
    let symbol: String
    let image: String?
    let hours: Int
    /// Positions gained (positive) or lost (negative) since the previous period.
    let change: Int
    let isCurrentUser: Bool
}

/// Fictional leaderboard data. Replace with a backend response.
enum LeaderboardMock {
    private static let roster: [(name: String, symbol: String, image: String)] = [
        ("Anna Kov\u{00E1}cs", "leaf.fill", "avatar-person-13"),
        ("Liam Carter", "moon.stars.fill", "avatar-person-14"),
        ("Sofia Mendes", "sparkles", "avatar-person-15"),
        ("Mateo Rossi", "headphones", "avatar-person-16"),
        ("Elena Petrova", "book.fill", "avatar-person-17"),
        ("Jonas M\u{00FC}ller", "star.fill", "avatar-person-10"),
        ("Isabella Chen", "flame.fill", "avatar-person-11"),
        ("David Kim", "bolt.fill", "avatar-person-09"),
        ("Lucas Silva", "cloud.sun.fill", "avatar-person-08")
    ]

    private static func data(for period: LeaderboardPeriod) -> (hours: [Int], changes: [Int], user: Int, userChange: Int) {
        switch period {
        case .week:
            ([23, 17, 16, 15, 15, 14, 13, 11, 9], [1, 2, -2, 1, -1, 0, 2, 2, 2], 38, 3)
        case .month:
            ([96, 88, 81, 74, 70, 66, 61, 55, 49], [0, 1, 2, -1, 1, 2, -2, 0, 1], 79, 2)
        case .allTime:
            ([412, 388, 361, 340, 322, 301, 280, 262, 240], [0, 0, 1, -1, 0, 2, -1, 1, 0], 305, 1)
        }
    }

    static func entries(for period: LeaderboardPeriod, user: UserProfile?) -> [LeaderboardEntry] {
        let values = data(for: period)
        var result = roster.enumerated().map { index, person in
            LeaderboardEntry(
                id: person.name, name: person.name, symbol: person.symbol, image: person.image,
                hours: values.hours[index], change: values.changes[index], isCurrentUser: false
            )
        }
        result.append(LeaderboardEntry(
            id: "current-user", name: user?.name ?? "You", symbol: user?.avatarSymbol ?? "person.fill", image: user?.avatarImage,
            hours: values.user, change: values.userChange, isCurrentUser: true
        ))
        return result.sorted { $0.hours > $1.hours }
    }
}

#Preview {
    NavigationStack { LeaderboardsView() }
        .environment(MockRepository())
}
