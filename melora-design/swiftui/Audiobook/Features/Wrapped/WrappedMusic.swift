import AVFoundation
import Observation

/// Looping background music for the Wrapped story (`Resources/Audio/wrapped-music.m4a`,
/// Satie's Gymnopédie No. 1, CC0). Fades in and out, pauses while the story is held.
@Observable
final class WrappedMusic {
    private(set) var isMuted = false
    private var player: AVAudioPlayer?
    private let volume: Float = 0.6

    func start() {
        guard player == nil,
              let url = Bundle.main.url(forResource: "wrapped-music", withExtension: "m4a"),
              let audio = try? AVAudioPlayer(contentsOf: url) else { return }
        try? AVAudioSession.sharedInstance().setCategory(.playback, mode: .default)
        try? AVAudioSession.sharedInstance().setActive(true)
        audio.numberOfLoops = -1
        audio.volume = 0
        audio.play()
        audio.setVolume(isMuted ? 0 : volume, fadeDuration: 1.5)
        player = audio
    }

    func stop() {
        guard let player else { return }
        player.setVolume(0, fadeDuration: 0.4)
        self.player = nil
        Task {
            try? await Task.sleep(for: .milliseconds(450))
            player.stop()
            // Hand the session back to the book player's spoken-audio mode.
            try? AVAudioSession.sharedInstance().setCategory(.playback, mode: .spokenAudio)
        }
    }

    func setPaused(_ paused: Bool) {
        guard let player else { return }
        if paused { player.pause() } else { player.play() }
    }

    func toggleMute() {
        isMuted.toggle()
        player?.setVolume(isMuted ? 0 : volume, fadeDuration: 0.25)
    }
}
