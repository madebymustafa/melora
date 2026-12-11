import SwiftUI

/// "Choose Your Narrator" sheet content: filter, narrator list and sample playback.
///
/// Sample playback is simulated (an animated waveform and progress ring); no
/// audio is played. Tapping a row selects the narrator and reports it via `onSelect`.
struct ChooseNarratorView: View {
    let book: Book
    var onSelect: (Narrator) -> Void = { _ in }

    @Environment(MockRepository.self) private var repo
    @Environment(\.dismiss) private var dismiss
    @State private var filter: Filter = .all
    @State private var selectedId: String?
    @State private var playingId: String?
    @State private var sampleTask: Task<Void, Never>?

    private static let sampleDuration: Double = 6

    enum Filter: String, CaseIterable, Identifiable {
        case all = "All", ai = "Ai Voice", narrators = "Narrators"
        var id: String { rawValue }
    }

    /// Mock AI voice offered next to the human narrators.
    private static let aiVoice = Narrator(
        id: "ai-aurora", name: "Aurora", bio: "AI generated voice",
        avatarSymbol: "waveform.circle.fill", avatarImage: "voice-aurora", followers: 9_000
    )

    private var voices: [Narrator] {
        let all = repo.narrators + [Self.aiVoice]
        switch filter {
        case .all: return all
        case .ai: return all.filter(isAI)
        case .narrators: return all.filter { !isAI($0) }
        }
    }

    var body: some View {
        VStack(spacing: Spacing.md) {
            header
            Text("You can change how this book sounds anytime. Pick from professional narrators already available, or let AI generate a voice that matches your style. Once selected, the book will play in that voice.")
                .appFont(.xs)
                .foregroundStyle(Color.Theme.foreground(0.7))
                .multilineTextAlignment(.center)
            filterSegments

            ScrollView {
                LazyVStack(spacing: 0) {
                    ForEach(Array(voices.enumerated()), id: \.element.id) { offset, voice in
                        NarratorRow(
                            narrator: voice,
                            titles: titleCount(for: voice),
                            isAI: isAI(voice),
                            isSelected: (selectedId ?? book.narratorId) == voice.id,
                            isPlaying: playingId == voice.id,
                            sampleDuration: Self.sampleDuration,
                            onToggleSample: { toggleSample(voice.id) },
                            onSelect: { choose(voice) }
                        )
                        .appear(delay: Double(offset) * 0.05, scale: 0.97, offset: 8)
                    }
                }
                .animation(Motion.spring, value: filter)
            }
            .scrollIndicators(.hidden)
        }
        .padding(.horizontal, Spacing.md)
        .padding(.top, Spacing.md)
        .background(Color.Theme.elevated.ignoresSafeArea())
        .onDisappear { stopSample() }
    }

    // MARK: Header & filter

    private var header: some View {
        ZStack {
            Text("Choose Your Narrator")
                .appFont(.baseMedium)
                .foregroundStyle(Color.Theme.foreground)
            HStack {
                Spacer()
                Button { dismiss() } label: {
                    Image("icon-close").renderingMode(.template).resizable()
                        .frame(width: 16, height: 16)
                        .foregroundStyle(Color.Theme.foreground)
                        .frame(width: 40, height: 40)
                        .background(Color.Theme.muted, in: Circle())
                }
                .buttonStyle(.pressable)
                .accessibilityLabel("Close")
            }
        }
        .frame(height: 40)
    }

    private var filterSegments: some View {
        Picker("Voices", selection: $filter.animation(Motion.spring)) {
            ForEach(Filter.allCases) { Text(LocalizedStringKey($0.rawValue)).tag($0) }
        }
        .pickerStyle(.segmented)
        .controlSize(.large)
        .labelsHidden()
        .frame(width: 227)
        .sensoryFeedback(.selection, trigger: filter)
    }

    // MARK: Actions

    private func isAI(_ narrator: Narrator) -> Bool { narrator.id.hasPrefix("ai-") }

    private func titleCount(for narrator: Narrator) -> Int {
        isAI(narrator) ? 12 : max(1, repo.books.filter { $0.narratorId == narrator.id }.count)
    }

    private func choose(_ narrator: Narrator) {
        withAnimation(Motion.pop) { selectedId = narrator.id }
        onSelect(narrator)
    }

    private func toggleSample(_ id: String) {
        if playingId == id {
            stopSample()
            return
        }
        sampleTask?.cancel()
        withAnimation(Motion.spring) { playingId = id }
        sampleTask = Task {
            try? await Task.sleep(for: .seconds(Self.sampleDuration))
            guard !Task.isCancelled else { return }
            withAnimation(Motion.spring) { playingId = nil }
        }
    }

    private func stopSample() {
        sampleTask?.cancel()
        withAnimation(Motion.spring) { playingId = nil }
    }
}

// MARK: - Row

private struct NarratorRow: View {
    let narrator: Narrator
    let titles: Int
    let isAI: Bool
    let isSelected: Bool
    let isPlaying: Bool
    let sampleDuration: Double
    let onToggleSample: () -> Void
    let onSelect: () -> Void

    @State private var progress: CGFloat = 0

    var body: some View {
        HStack(spacing: Spacing.md) {
            Button(action: onToggleSample) { avatar }
                .buttonStyle(.pressable)
                .accessibilityLabel(isPlaying ? "Pause sample" : "Play sample")
            Button(action: onSelect) {
                VStack(alignment: .leading, spacing: Spacing.xs) {
                    HStack(spacing: Spacing.md) {
                        HStack(spacing: Spacing.xxs) {
                            Text(isAI ? "\(narrator.name) (AI Voice)" : narrator.name)
                                .appFont(.smMedium)
                                .foregroundStyle(Color.Theme.foreground(0.9))
                                .lineLimit(1)
                            if isAI {
                                HStack(spacing: Spacing.xxs) {
                                    Image("icon-sparkles").renderingMode(.template).resizable().frame(width: 14, height: 14)
                                    Text("AI").appFont(.xsMedium)
                                }
                                .foregroundStyle(Color.white)
                                .padding(.horizontal, Spacing.xs)
                                .frame(height: 24)
                                .background(Color(hexString: "#4C2A9A"), in: Capsule())
                                .overlay { Capsule().strokeBorder(Color(hexString: "#7C5CE0").opacity(0.5), lineWidth: 1) }
                            } else {
                                PersonVerifiedBadge()
                            }
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        ExploreMoreIcon()
                    }
                    if isPlaying {
                        NarratorWaveform()
                            .frame(height: 16)
                            .transition(.opacity)
                    } else {
                        HStack(spacing: Spacing.xxs) {
                            Text("\(ExploreCount.compact(narrator.followers)) Followers")
                            Text("•").foregroundStyle(Color.Theme.foreground(0.5))
                            Text(titles == 1 ? "1 Title" : "\(titles) Titles")
                        }
                        .appFont(.xs)
                        .foregroundStyle(Color.Theme.foreground(0.6))
                        .transition(.opacity)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .contentShape(Rectangle())
            }
            .buttonStyle(.pressable)
        }
        .padding(.vertical, Spacing.sm)
        .overlay(alignment: .bottom) {
            Rectangle().fill(Color.Theme.border).frame(height: 0.5).padding(.leading, 80)
        }
        .animation(Motion.spring, value: isPlaying)
        .sensoryFeedback(.selection, trigger: isSelected)
        .onChange(of: isPlaying) { _, playing in
            if playing {
                progress = 0
                withAnimation(.linear(duration: sampleDuration)) { progress = 1 }
            } else {
                withAnimation(.easeOut(duration: 0.2)) { progress = 0 }
            }
        }
    }

    private var avatar: some View {
        ZStack {
            Avatar(image: narrator.avatarImage, symbol: narrator.avatarSymbol, size: 64)
            if isPlaying {
                Circle().fill(Color.black.opacity(0.35)).frame(width: 64, height: 64)
                Image("icon-pause").renderingMode(.template).resizable()
                    .frame(width: 18, height: 18)
                    .foregroundStyle(Color.white)
            }
            Circle()
                .trim(from: 0, to: progress)
                .stroke(Color.Theme.destructive, style: StrokeStyle(lineWidth: 3, lineCap: .round))
                .rotationEffect(.degrees(-90))
                .frame(width: 68, height: 68)
        }
        .frame(width: 68, height: 68)
    }
}

// MARK: - Waveform

/// Small animated bar waveform shown while a sample "plays".
private struct NarratorWaveform: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        TimelineView(.animation(paused: reduceMotion)) { context in
            let t = context.date.timeIntervalSinceReferenceDate
            HStack(spacing: 3) {
                ForEach(0..<24, id: \.self) { index in
                    let wave = (sin(t * 6 + Double(index) * 0.7) + sin(t * 3.3 + Double(index) * 1.9) + 2) / 4
                    Capsule()
                        .fill(Color.Theme.foreground(0.8))
                        .frame(width: 3, height: 4 + 14 * (reduceMotion ? 0.5 : wave))
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }
}

#Preview {
    let repo = MockRepository()
    Color.Theme.background
        .ignoresSafeArea()
        .sheet(isPresented: .constant(true)) {
            ChooseNarratorView(book: repo.books[0])
                .presentationDetents([.fraction(0.85)])
        }
        .environment(repo)
        .preferredColorScheme(.dark)
}
