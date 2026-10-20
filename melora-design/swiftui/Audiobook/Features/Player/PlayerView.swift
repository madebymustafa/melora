import SwiftUI

/// Full-screen player ("Listening").
///
/// A radial glow in the cover color sits behind plain white controls: toolbar,
/// cover with title, chapter row, scrubber, transport controls and a footer
/// with the sleep timer. Skipping shows a short "+15 sec" confirmation pill.
struct PlayerView: View {
    @Environment(PlayerStore.self) private var player
    @Environment(MockRepository.self) private var repo
    @Environment(\.dismiss) private var dismiss

    @State private var scrubValue: Double?
    @State private var sheet: Sheet?
    @State private var skipLabel: String?
    @State private var skipTask: Task<Void, Never>?

    enum Sheet: String, Identifiable {
        case chapters, sleep, bookmarks, share, gift
        var id: String { rawValue }
    }

    /// Foreground color of the player (it always sits on a dark backdrop).
    private let ink = Color(hex: 0xFAFAFA)

    var body: some View {
        if let book = player.book {
            content(book)
        }
    }

    private func content(_ book: Book) -> some View {
        let tint = Color(hexString: book.coverColor)

        return VStack(spacing: 0) {
            toolbar(book)
            bookDetail(book)
                .padding(.top, Spacing.lg + Spacing.xxl)
            Spacer(minLength: Spacing.md)
            info.padding(.horizontal, Spacing.lg)
            controls.padding(.top, Spacing.sm)
            footer
        }
        .foregroundStyle(ink)
        .background { PlayerBackground(tint: tint).ignoresSafeArea() }
        .overlay { skipOverlay }
        // The player is always dark: it sits on a dark, cover-tinted backdrop.
        .environment(\.colorScheme, .dark)
        .sheet(item: $sheet) { sheet in
            switch sheet {
            case .chapters: ChaptersSheet()
            case .sleep: SleepTimerSheet()
            case .bookmarks: BookmarksSheet()
            case .share: ShareBookSheet(book: book)
            case .gift: GiftView(book: book).presentationDragIndicator(.visible)
            }
        }
    }

    // MARK: Toolbar

    private func toolbar(_ book: Book) -> some View {
        HStack(spacing: Spacing.md) {
            Button { dismiss() } label: { KitIcon("chevron.down", size: 24) }
            Spacer()
            Button { sheet = .gift } label: { KitIcon("gift", size: 20) }
                .accessibilityLabel("Gift this book")
            Button { sheet = .share } label: { KitIcon("square.and.arrow.up", size: 20) }
        }
        .buttonStyle(.plain)
        .overlay {
            Text(book.title)
                .font(.system(size: 16, weight: .medium))
                .lineLimit(1)
                .padding(.horizontal, 64)
        }
        .padding(.horizontal, Spacing.md)
        .frame(height: 40)
    }

    // MARK: Cover

    private func bookDetail(_ book: Book) -> some View {
        VStack(spacing: Spacing.lg) {
            BookCover(book: book, width: 256, cornerRadius: Radius.sm)
                .scaleEffect(player.isPlaying ? 1 : 0.92)
                .animation(.spring(response: 0.5, dampingFraction: 0.7), value: player.isPlaying)
                .appear(delay: 0.05, scale: 0.9, offset: 20)
            VStack(spacing: Spacing.xs) {
                Text(book.title).font(.system(size: 22, weight: .semibold))
                Text(repo.author(book.authorId)?.name ?? "")
                    .font(.system(size: 16))
                    .foregroundStyle(ink.opacity(0.8))
            }
            .lineLimit(1)
            .minimumScaleFactor(0.8)
            .frame(width: 296)
            .appear(delay: 0.1)
        }
    }

    // MARK: Chapter + scrubber

    private var info: some View {
        let value = scrubValue ?? player.currentTime
        let total = max(player.duration, 1)

        return VStack(spacing: Spacing.sm + Spacing.xs) {
            HStack {
                Text(player.chapter?.title ?? "")
                    .font(.system(size: 14, weight: .semibold))
                    .lineLimit(1)
                    .contentTransition(.opacity)
                    .animation(.easeInOut, value: player.chapterIndex)
                Spacer()
                Button { sheet = .chapters } label: { KitIcon("list.bullet", size: 24) }
                    .buttonStyle(.plain)
            }
            VStack(spacing: Spacing.sm) {
                Slider(
                    value: Binding(get: { min(max(value, 0), max(total, 1)) }, set: { scrubValue = $0 }),
                    in: 0...max(total, 1)
                ) { editing in
                    guard !editing else { return }
                    if let scrubValue { player.seek(to: scrubValue) }
                    scrubValue = nil
                }
                .tint(ink)

                HStack {
                    Text(DurationFormat.clock(value))
                    Spacer()
                    Text(DurationFormat.clock(total))
                }
                .font(.system(size: 13))
                .monospacedDigit()
                .foregroundStyle(ink.opacity(0.7))
            }
        }
        .sensoryFeedback(.selection, trigger: scrubValue == nil)
    }

    // MARK: Controls

    private var controls: some View {
        HStack(spacing: Spacing.xl) {
            transportButton { KitIcon("arrow.down.circle", size: 28) } action: {}
            transportButton {
                skipIcon("icon-rotate-ccw", label: "15")
            } action: { skip(by: -15) }
            Button { player.togglePlayPause() } label: {
                Image(player.isPlaying ? "icon-pause-solid" : "icon-play-solid")
                    .renderingMode(.template).resizable().frame(width: 24, height: 24)
                    .id(player.isPlaying)
                    .transition(.scale.combined(with: .opacity))
                    .foregroundStyle(.black)
                    .frame(width: 54, height: 54)
                    .background(ink, in: Circle())
            }
            .buttonStyle(.pressable)
            .sensoryFeedback(.impact(weight: .medium), trigger: player.isPlaying)
            transportButton {
                skipIcon("icon-rotate-cw", label: "15")
            } action: { skip(by: 15) }
            transportButton { KitIcon("bookmark", size: 28) } action: { sheet = .bookmarks }
        }
        .padding(.vertical, Spacing.md)
    }

    private func transportButton<Label: View>(@ViewBuilder label: () -> Label, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            label().frame(width: 44, height: 44)
        }
        .buttonStyle(.pressable)
    }

    private func skipIcon(_ asset: String, label: String) -> some View {
        ZStack {
            Image(asset).renderingMode(.template).resizable().frame(width: 28, height: 28)
            Text(label).font(.system(size: 11, weight: .medium))
        }
    }

    private func skip(by seconds: Double) {
        player.skip(by: seconds)
        skipTask?.cancel()
        withAnimation(.easeOut(duration: 0.2)) {
            skipLabel = seconds > 0 ? "+\(Int(seconds)) sec" : "\(Int(seconds)) sec"
        }
        skipTask = Task {
            try? await Task.sleep(for: .seconds(1))
            guard !Task.isCancelled else { return }
            withAnimation(.easeIn(duration: 0.25)) { skipLabel = nil }
        }
    }

    /// Dimmed player with a centered confirmation pill while skipping.
    @ViewBuilder
    private var skipOverlay: some View {
        if let skipLabel {
            ZStack {
                Color.black.opacity(0.75).ignoresSafeArea()
                Text(skipLabel)
                    .font(.system(size: 14, weight: .medium))
                    .frame(width: 188, height: 51)
                    .appGlass(in: Capsule())
            }
            .transition(.opacity)
            .allowsHitTesting(false)
        }
    }

    // MARK: Footer

    private var footer: some View {
        HStack {
            Button {} label: { Image("icon-cast").renderingMode(.template).resizable().frame(width: 16, height: 16).frame(width: 44, height: 44) }
            Spacer()
            Button { sheet = .sleep } label: {
                KitIcon("moon", size: 16).frame(width: 44, height: 44)
            }
        }
        .buttonStyle(.plain)
        .padding(Spacing.md)
        .padding(.bottom, -Spacing.xs)
    }
}

// MARK: - Background

/// Radial glow in the cover color fading to black, as in the design.
private struct PlayerBackground: View {
    let tint: Color

    var body: some View {
        GeometryReader { geo in
            RadialGradient(
                colors: [tint, .black],
                center: UnitPoint(x: 0.5, y: 190 / 874),
                startRadius: 0, endRadius: geo.size.height * 0.58
            )
            .background(Color.black)
        }
    }
}

// MARK: - Sheets

/// Chapter list; the current chapter shows a pause/play badge.
struct ChaptersSheet: View {
    @Environment(PlayerStore.self) private var player
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(spacing: 0) {
            ScrollView {
                VStack(spacing: 0) {
                    let chapters = player.book?.chapters ?? []
                    ForEach(Array(chapters.enumerated()), id: \.element.id) { index, chapter in
                        Button {
                            player.selectChapter(index)
                            dismiss()
                        } label: {
                            HStack {
                                VStack(alignment: .leading, spacing: Spacing.xs) {
                                    Text(chapter.title).font(.system(size: 14, weight: .medium))
                                    Text(DurationFormat.short(chapter.durationSeconds))
                                        .font(.system(size: 12))
                                        .foregroundStyle(Color.Theme.foreground(0.6))
                                }
                                Spacer()
                                if index == player.chapterIndex {
                                    Image(player.isPlaying ? "icon-pause-solid" : "icon-play-solid")
                                        .renderingMode(.template).resizable().frame(width: 16, height: 16)
                                        .foregroundStyle(Color.Theme.primaryForeground)
                                        .frame(width: 44, height: 44)
                                        .background(Color.Theme.primary, in: Circle())
                                }
                            }
                            .foregroundStyle(Color.Theme.foreground)
                            .frame(minHeight: 76)
                            .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                        if index < chapters.count - 1 {
                            Rectangle().fill(Color.Theme.border).frame(height: 0.5)
                        }
                    }
                }
                .padding(.horizontal, Spacing.md)
            }
            .scrollIndicators(.hidden)
        }
        .extrasSheet(title: LocalizedStringKey(player.book?.title ?? ""))
        .presentationDetents([.height(560), .large])
        .presentationDragIndicator(.visible)
    }
}

/// Sleep timer: a ruler to pick the minutes, then "Start".
struct SleepTimerSheet: View {
    @Environment(PlayerStore.self) private var player
    @Environment(\.dismiss) private var dismiss
    @State private var minutes: Int? = 20
    private let steps = Array(1...24).map { $0 * 5 }

    var body: some View {
        VStack(spacing: 0) {
            Text("\(minutes ?? 20) min")
                .font(.system(size: 20, weight: .medium))
                .contentTransition(.numericText())
                .animation(.snappy, value: minutes)
                .padding(.top, Spacing.xs)
            ruler
                .padding(.top, Spacing.md)
            Button {
                if player.sleepDeadline != nil {
                    player.setSleepTimer(minutes: nil)
                } else {
                    player.setSleepTimer(minutes: minutes ?? 20)
                }
                dismiss()
            } label: {
                Text(player.sleepDeadline != nil ? "Turn off" : "Start")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundStyle(Color.Theme.primaryForeground)
                    .frame(maxWidth: .infinity)
                    .frame(height: 48)
                    .background(Color.Theme.primary, in: Capsule())
            }
            .buttonStyle(.pressable)
            .padding(.horizontal, Spacing.md)
            .padding(.top, Spacing.md)
            .padding(.bottom, Spacing.md)
        }
        .foregroundStyle(Color.Theme.foreground)
        .extrasSheet(title: "Sleep timer")
        .presentationDetents([.height(340)])
        .presentationDragIndicator(.visible)
    }

    private var ruler: some View {
        GeometryReader { geo in
            ScrollView(.horizontal) {
                HStack(spacing: 0) {
                    ForEach(steps, id: \.self) { step in
                        let selected = step == minutes
                        Capsule()
                            .fill(Color.Theme.foreground(selected ? 0.9 : 0.25))
                            .frame(width: 1, height: selected ? 90 : 48)
                            .frame(width: 24, height: 96)
                            .id(step)
                    }
                }
                .scrollTargetLayout()
            }
            .contentMargins(.horizontal, (geo.size.width - 24) / 2, for: .scrollContent)
            .scrollTargetBehavior(.viewAligned)
            .scrollPosition(id: $minutes, anchor: .center)
            .scrollIndicators(.hidden)
            .task { minutes = nil; try? await Task.sleep(for: .milliseconds(50)); minutes = 20 }
            .sensoryFeedback(.selection, trigger: minutes)
        }
        .frame(height: 96)
    }
}
