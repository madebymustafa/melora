import AVFoundation
import MediaPlayer
import Observation
import SwiftUI
import WidgetKit

/// Single source of truth for audio playback.
///
/// - Plays in the background and shows lock-screen / Control Center controls.
/// - Every book plays the bundled sample (`Resources/Audio/sample.m4a`) unless
///   a file named `<book-id>.m4a` exists in the bundle — drop in your own audio
///   files with matching names, or replace `audioURL(for:)` with streaming URLs.
/// - The UI, the mini player and (later) CarPlay all read from this store.
@Observable
final class PlayerStore {
    // MARK: State

    private(set) var book: Book?
    private(set) var chapterIndex = 0
    private(set) var isPlaying = false
    private(set) var currentTime: Double = 0
    private(set) var duration: Double = 0
    var rate: Float = 1.0 { didSet { if isPlaying { player.rate = rate }; updateNowPlaying() } }

    /// Sleep timer end date, if set.
    private(set) var sleepDeadline: Date?

    /// Whether the full-screen player is presented.
    var isExpanded = false

    /// Number of visible full-height screens (chats) that hide the mini player.
    /// A counter, so pushing one chat screen over another can't re-show it early.
    var miniPlayerSuppressionCount = 0
    var isMiniPlayerSuppressed: Bool { miniPlayerSuppressionCount > 0 }

    var chapter: Chapter? {
        guard let book, book.chapters.indices.contains(chapterIndex) else { return nil }
        return book.chapters[chapterIndex]
    }

    /// 0…1 progress within the current chapter.
    var progress: Double { duration > 0 ? currentTime / duration : 0 }

    // MARK: Private

    private let player = AVPlayer()
    private var timeObserver: Any?
    private var endObserver: NSObjectProtocol?
    private var sleepTask: Task<Void, Never>?
    private var lastWidgetKey = ""

    init() {
        configureSession()
        configureRemoteCommands()
        timeObserver = player.addPeriodicTimeObserver(
            forInterval: CMTime(seconds: 0.25, preferredTimescale: 600), queue: .main
        ) { [weak self] time in
            MainActor.assumeIsolated { self?.currentTime = time.seconds }
        }
    }

    // MARK: Playback

    /// Loads a book (if different) and starts playing.
    func play(_ book: Book, chapter: Int = 0) {
        if self.book?.id != book.id || chapterIndex != chapter {
            load(book, chapter: chapter)
        }
        resume()
    }

    /// Loads a book without starting playback (e.g. to restore the last session).
    func prepare(_ book: Book, chapter: Int = 0) {
        load(book, chapter: chapter)
    }

    func togglePlayPause() { isPlaying ? pause() : resume() }

    func resume() {
        guard book != nil else { return }
        try? AVAudioSession.sharedInstance().setActive(true)
        player.playImmediately(atRate: rate)
        isPlaying = true
        updateNowPlaying()
    }

    func pause() {
        player.pause()
        isPlaying = false
        updateNowPlaying()
    }

    func seek(to seconds: Double) {
        let clamped = min(max(0, seconds), duration)
        currentTime = clamped
        player.seek(to: CMTime(seconds: clamped, preferredTimescale: 600), toleranceBefore: .zero, toleranceAfter: .zero)
        updateNowPlaying()
    }

    func skip(by seconds: Double) { seek(to: currentTime + seconds) }

    func nextChapter() {
        guard let book, chapterIndex + 1 < book.chapters.count else { return }
        load(book, chapter: chapterIndex + 1)
        if isPlaying { resume() }
    }

    func previousChapter() {
        guard let book else { return }
        if currentTime > 3 || chapterIndex == 0 { seek(to: 0); return }
        load(book, chapter: chapterIndex - 1)
        if isPlaying { resume() }
    }

    func selectChapter(_ index: Int) {
        guard let book else { return }
        load(book, chapter: index)
        resume()
    }

    // MARK: Sleep timer

    /// Pauses playback after `minutes`. Pass `nil` to cancel.
    func setSleepTimer(minutes: Int?) {
        sleepTask?.cancel()
        guard let minutes else { sleepDeadline = nil; return }
        let deadline = Date.now.addingTimeInterval(Double(minutes) * 60)
        sleepDeadline = deadline
        sleepTask = Task { [weak self] in
            try? await Task.sleep(for: .seconds(Double(minutes) * 60))
            guard !Task.isCancelled else { return }
            self?.pause()
            self?.sleepDeadline = nil
        }
    }

    // MARK: Loading

    private func load(_ book: Book, chapter: Int) {
        self.book = book
        chapterIndex = chapter
        currentTime = 0

        let item = AVPlayerItem(url: audioURL(for: book))
        player.replaceCurrentItem(with: item)

        if let endObserver { NotificationCenter.default.removeObserver(endObserver) }
        endObserver = NotificationCenter.default.addObserver(
            forName: AVPlayerItem.didPlayToEndTimeNotification, object: item, queue: .main
        ) { [weak self] _ in
            MainActor.assumeIsolated { self?.handleItemEnded() }
        }

        Task {
            let seconds = (try? await item.asset.load(.duration).seconds) ?? 0
            if self.player.currentItem === item {
                self.duration = seconds.isFinite ? seconds : 0
                self.updateNowPlaying()
            }
        }
    }

    /// Book-specific audio if bundled, otherwise the shared sample clip.
    private func audioURL(for book: Book) -> URL {
        Bundle.main.url(forResource: book.id, withExtension: "m4a")
            ?? Bundle.main.url(forResource: "sample", withExtension: "m4a")!
    }

    private func handleItemEnded() {
        guard let book else { return }
        if chapterIndex + 1 < book.chapters.count {
            load(book, chapter: chapterIndex + 1)
            resume()
        } else {
            isPlaying = false
            seek(to: 0)
        }
    }

    // MARK: System integration

    private func configureSession() {
        try? AVAudioSession.sharedInstance().setCategory(.playback, mode: .spokenAudio)
    }

    private func configureRemoteCommands() {
        let center = MPRemoteCommandCenter.shared()
        center.playCommand.addTarget { [weak self] _ in self?.resume(); return .success }
        center.pauseCommand.addTarget { [weak self] _ in self?.pause(); return .success }
        center.togglePlayPauseCommand.addTarget { [weak self] _ in self?.togglePlayPause(); return .success }
        center.skipForwardCommand.preferredIntervals = [15]
        center.skipForwardCommand.addTarget { [weak self] _ in self?.skip(by: 15); return .success }
        center.skipBackwardCommand.preferredIntervals = [15]
        center.skipBackwardCommand.addTarget { [weak self] _ in self?.skip(by: -15); return .success }
        center.changePlaybackPositionCommand.addTarget { [weak self] event in
            guard let event = event as? MPChangePlaybackPositionCommandEvent else { return .commandFailed }
            self?.seek(to: event.positionTime)
            return .success
        }
    }

    private func updateNowPlaying() {
        updateWidgets()
        guard let book else {
            MPNowPlayingInfoCenter.default().nowPlayingInfo = nil
            return
        }
        var info: [String: Any] = [
            MPMediaItemPropertyTitle: chapter?.title ?? book.title,
            MPMediaItemPropertyAlbumTitle: book.title,
            MPMediaItemPropertyPlaybackDuration: duration,
            MPNowPlayingInfoPropertyElapsedPlaybackTime: currentTime,
            MPNowPlayingInfoPropertyPlaybackRate: isPlaying ? Double(rate) : 0,
        ]
        if let image = UIImage(named: book.coverImage) {
            info[MPMediaItemPropertyArtwork] = Self.artwork(for: image)
        }
        MPNowPlayingInfoCenter.default().nowPlayingInfo = info
    }

    /// Shares the current book with the widgets and reloads them when something
    /// they show has changed (book, chapter, play state or a minute of progress).
    private func updateWidgets() {
        guard let book else { return }
        let chapters = max(book.chapters.count, 1)
        let progress = min((Double(chapterIndex) + self.progress) / Double(chapters), 1)
        var snapshot = WidgetStore.load()
        snapshot.nowPlaying = .init(
            bookId: book.id,
            title: book.title,
            author: AppServices.repository.author(book.authorId)?.name ?? "",
            coverImage: book.coverImage,
            chapterTitle: chapter?.title ?? "",
            progress: progress,
            secondsLeft: Int(Double(book.durationSeconds) * (1 - progress)),
            isPlaying: isPlaying
        )
        let key = "\(book.id)|\(chapterIndex)|\(isPlaying)|\(Int(progress * 100))"
        guard key != lastWidgetKey else { return }
        lastWidgetKey = key
        WidgetStore.save(snapshot)
        WidgetCenter.shared.reloadTimelines(ofKind: WidgetStore.continueListeningKind)
    }

    /// The artwork handler is called by the system on a background queue,
    /// so it must not be main-actor isolated.
    private nonisolated static func artwork(for image: UIImage) -> MPMediaItemArtwork {
        MPMediaItemArtwork(boundsSize: image.size) { @Sendable _ in image }
    }
}
