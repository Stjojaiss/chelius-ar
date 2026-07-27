import AVFoundation
import Foundation

/// Manages the app-wide background score: one looping track per screen group,
/// with fade transitions and ducking while Chelius narration plays.
/// Short one-shot effects live in SoundEngine.
@MainActor
final class AudioService: ObservableObject {
    static let shared = AudioService()

    private var musicPlayer: AVAudioPlayer?
    private var ambiencePlayer: AVAudioPlayer?
    private var currentTrack: String?
    /// Volume the current track should sit at when no narration is playing.
    private var baseVolume: Float = 0.5
    /// Increments on every duck so a stale un-duck can't cancel a newer one.
    private var duckGeneration = 0

    private init() {}

    // MARK: - Screen scoring

    /// Which track a screen wants, and how loud. AR screens keep the score
    /// low so ambience and narration carry the scene; the post-experience
    /// screens switch to the outro theme.
    func apply(screen: AppCoordinator.Screen) {
        switch screen {
        case .belonging, .outro, .gallery, .credits, .shareCard:
            setTrack("outro", volume: 0.55)
            setAmbience(volume: 0)
        case .cheliusMeeting, .arToolFinder, .hammerMinigame, .lupeMinigame, .fieldStudy,
             .mapReveal:
            // Much quieter than before — AR moments (and Chelius talking)
            // were getting drowned out by the score.
            setTrack("score-main", volume: 0.08)
            setAmbience(volume: 0.5)
        case .walkingToChelius, .walkingToTool, .walkingToStone:
            setTrack("score-main", volume: 0.35)
            setAmbience(volume: 0.8)
        default:
            setTrack("score-main", volume: 0.45)
            setAmbience(volume: 0)
        }
    }

    /// Looping forest-wind bed under the outdoor scenes. The file itself is
    /// mastered very quiet (≈ -28 LUFS), so volume 1.0 stays subtle.
    private func setAmbience(volume: Float) {
        if ambiencePlayer == nil {
            guard let url = Bundle.main.url(forResource: "ambience-forest", withExtension: "m4a"),
                  let player = try? AVAudioPlayer(contentsOf: url) else { return }
            player.numberOfLoops = -1
            player.volume = 0
            ambiencePlayer = player
        }
        guard let ambiencePlayer else { return }
        if volume > 0 && !ambiencePlayer.isPlaying { ambiencePlayer.play() }
        ambiencePlayer.setVolume(volume, fadeDuration: 1.5)
        if volume == 0 {
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.6) { [weak self] in
                guard let self, let p = self.ambiencePlayer, p.volume < 0.01 else { return }
                p.pause()
            }
        }
    }

    /// Switch to `name` (fading the old track out) or just adjust volume if
    /// the track is already playing.
    private func setTrack(_ name: String, volume: Float) {
        baseVolume = volume
        if currentTrack == name {
            musicPlayer?.setVolume(volume, fadeDuration: 1.0)
            return
        }
        let old = musicPlayer
        old?.setVolume(0, fadeDuration: 0.8)
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.85) { old?.stop() }

        currentTrack = name
        guard let url = Bundle.main.url(forResource: name, withExtension: "m4a"),
              let player = try? AVAudioPlayer(contentsOf: url) else {
            musicPlayer = nil
            return
        }
        try? AVAudioSession.sharedInstance().setCategory(.ambient, mode: .default)
        try? AVAudioSession.sharedInstance().setActive(true)
        player.numberOfLoops = -1
        player.volume = 0
        player.play()
        player.setVolume(volume, fadeDuration: 1.2)
        musicPlayer = player
    }

    // MARK: - Ducking

    /// Dip the score while a narration line plays; restores after `duration`.
    func duck(for duration: TimeInterval) {
        duckGeneration += 1
        let generation = duckGeneration
        // Deep duck (was 0.25×) — Chelius's voice was still fighting the
        // score for attention while he talks.
        musicPlayer?.setVolume(baseVolume * 0.08, fadeDuration: 0.25)
        DispatchQueue.main.asyncAfter(deadline: .now() + duration + 0.3) { [weak self] in
            guard let self, self.duckGeneration == generation else { return }
            self.musicPlayer?.setVolume(self.baseVolume, fadeDuration: 0.9)
        }
    }

    func stopBackgroundMusic(fadeOut: Bool = false) {
        if fadeOut {
            musicPlayer?.setVolume(0, fadeDuration: 1.5)
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.6) { [weak self] in
                self?.musicPlayer?.stop()
            }
        } else {
            musicPlayer?.stop()
        }
        currentTrack = nil
    }
}
