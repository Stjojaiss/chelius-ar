import AVFoundation
import AudioToolbox
import Foundation

/// Low-level sound engine for short UI/effect sounds.
/// Supports both .m4a and .mp3 files.
/// Higher-level callers should use AudioService for background music.
final class SoundEngine {
    static let shared = SoundEngine()

    private var players: [String: AVAudioPlayer] = [:]

    /// The narration line currently sounding, and the one line allowed to
    /// wait behind it (see `playVoice`).
    private var activeVoiceKey: String?
    private var pendingVoice: (key: String, volume: Float)?
    private var voiceFollowUp: Timer?

    private init() {
        // Prime known effect files with clean semantic keys
        prime("pickaxe",  resourceName: "creatorshome-pickaxe-blow-333695")
        prime("collect",  resourceName: "collect sound")
        prime(keys: ["ar-place", "tool-found", "stone-crack",
                     "crystal-shimmer", "chelius-appear",
                     "voice-meeting-1", "voice-meeting-2", "voice-meeting-3",
                     "voice-map-1", "voice-map-2", "voice-map-3",
                     "voice-congrats", "voice-hammer-intro", "voice-lupe-intro",
                     "voice-intro-1", "voice-intro-2", "voice-intro-3",
                     "voice-walk-1", "voice-walk-2", "voice-walk-3",
                     "voice-walk-4", "voice-walk-5", "voice-walk-6",
                     "voice-outro-prompt", "voice-belonging",
                     "voice-quote-hammer", "voice-quote-lupe",
                     "catch-prized-stone", "catch-buntsandstein",
                     "catch-granite-quartz", "catch-fern-fossil",
                     "catch-ink-bottle"])
    }

    /// Prime a sound using a clean semantic key and the actual bundle resource name.
    /// Tries `.m4a` then `.mp3`.
    func prime(_ key: String, resourceName: String) {
        guard players[key] == nil else { return }
        for ext in ["m4a", "mp3"] {
            guard let url = Bundle.main.url(forResource: resourceName, withExtension: ext),
                  let player = try? AVAudioPlayer(contentsOf: url)
            else { continue }
            player.prepareToPlay()
            players[key] = player
            return
        }
    }

    /// Prime by keys where the key IS the bundle resource name (tries m4a then mp3).
    func prime(keys: [String]) {
        for key in keys {
            prime(key, resourceName: key)
        }
    }

    func play(_ key: String, volume: Float = 1.0) {
        guard let player = players[key] else { return }
        player.volume = volume
        player.currentTime = 0
        player.play()
    }

    /// Crisp UI click for button taps and step-throughs. Uses a built-in iOS
    /// system sound so it needs no bundled asset. Pair with a light haptic.
    func tap() {
        AudioServicesPlaySystemSound(1104)   // light keyboard "tock"
    }

    /// Duration of a primed clip, e.g. to time auto-advance to a narration line.
    func duration(of key: String) -> TimeInterval? {
        players[key]?.duration
    }

    /// Play a narration line.
    ///
    /// If another line is still speaking, this one *waits* for it instead of
    /// cutting it off. Voice lines used to stop each other outright, so any
    /// screen that queued its next line off a timer — or simply moved on —
    /// chopped Chelius off mid-sentence; `voice-congrats` (12.7 s) losing the
    /// second half of its own sentence to `voice-lupe-intro` was the worst of
    /// them. Only one line can be pending: a newer request replaces an older
    /// waiting one, so a burst of triggers still ends on the most recent line
    /// rather than working through a backlog.
    ///
    /// The background score ducks for the length of the clip.
    /// - Parameter interrupting: `true` for genuine user-driven replays/skips,
    ///   where cutting the current line off is the intent.
    func playVoice(_ key: String, volume: Float = 1.0, interrupting: Bool = false) {
        guard players[key] != nil else { return }

        if !interrupting, isSpeaking {
            pendingVoice = (key, volume)
            return
        }

        stopVoices()
        startVoice(key, volume: volume)
    }

    /// True while a narration line is actually sounding.
    var isSpeaking: Bool {
        guard let activeVoiceKey, let player = players[activeVoiceKey] else { return false }
        return player.isPlaying
    }

    /// Stop every currently-playing narration line (keys prefixed "voice-")
    /// and drop anything waiting behind them.
    func stopVoices() {
        pendingVoice = nil
        activeVoiceKey = nil
        voiceFollowUp?.invalidate()
        voiceFollowUp = nil
        for (key, player) in players where key.hasPrefix("voice-") {
            if player.isPlaying { player.stop(); player.currentTime = 0 }
        }
    }

    // MARK: - Voice queue internals

    private func startVoice(_ key: String, volume: Float) {
        activeVoiceKey = key
        play(key, volume: volume)

        let duration = players[key]?.duration ?? 0
        Task { @MainActor in
            AudioService.shared.duck(for: duration)
        }

        // AVAudioPlayer's delegate callback is the obvious hook, but it does
        // not fire on `stop()`, so a timer keyed to the clip length keeps the
        // queue moving in every case. The small tail is breathing room between
        // two lines — back-to-back narration reads as one run-on sentence.
        voiceFollowUp?.invalidate()
        voiceFollowUp = Timer.scheduledTimer(withTimeInterval: duration + 0.35,
                                             repeats: false) { [weak self] _ in
            Task { @MainActor in self?.voiceDidFinish(key) }
        }
    }

    @MainActor
    private func voiceDidFinish(_ key: String) {
        guard activeVoiceKey == key else { return }
        activeVoiceKey = nil
        guard let next = pendingVoice else { return }
        pendingVoice = nil
        startVoice(next.key, volume: next.volume)
    }
}
