import XCTest
import RealityKit

/// Migration spike: validates that all 10 Meshy animation USDZs can be loaded
/// by RealityKit and that a clip extracted from one USDZ plays on the entity
/// of another (shared skeleton → crossfade migration is viable).
final class RealityKitSpikeTests: XCTestCase {

    private static let clipNames = [
        "Meshy_AI_Animation_Sleep_Normally",
        "Meshy_AI_Animation_Toss_and_Turn",
        "Meshy_AI_Animation_Wake_Up_and_Look_Up",
        "Meshy_AI_Animation_Look_Around_Dumbfounded",
        "Meshy_AI_Animation_Stand_Up3",
        "Meshy_AI_Animation_Stand_and_Chat",
        "Meshy_AI_Animation_Shrug",
        "Meshy_AI_Animation_Talk_with_Left_Hand_on_Hip",
        "Meshy_AI_Animation_Formal_Bow",
    ]

    private func url(for clip: String) throws -> URL {
        let bundle = Bundle(for: RealityKitSpikeTests.self)
        // Models live in the app bundle, not the test bundle
        let appBundle = Bundle(identifier: "ai.zebra.chelius") ?? bundle
        guard let url = appBundle.url(forResource: clip, withExtension: "usdz")
                ?? appBundle.url(forResource: clip, withExtension: "usdz",
                                 subdirectory: "Carl Chelius") else {
            throw XCTSkip("USDZ \(clip) not found in bundle")
        }
        return url
    }

    /// Every animation USDZ loads and exposes at least one animation.
    @MainActor
    func testAllClipsLoadWithAnimations() throws {
        for clip in Self.clipNames {
            let entity = try Entity.load(contentsOf: url(for: clip))
            let animations = entity.availableAnimations
            XCTAssertFalse(animations.isEmpty, "\(clip) has no animations")
        }
    }

    /// The core migration assumption: a clip from USDZ B plays on the
    /// entity loaded from USDZ A (identical joint names across exports).
    @MainActor
    func testCrossEntityAnimationRetargeting() throws {
        let base = try Entity.load(contentsOf: url(for: "Meshy_AI_Animation_Stand_and_Chat"))

        for clip in Self.clipNames where clip != "Meshy_AI_Animation_Stand_and_Chat" {
            let donor = try Entity.load(contentsOf: url(for: clip))
            guard let animation = donor.availableAnimations.first else {
                XCTFail("\(clip): no animation to retarget"); continue
            }
            let controller = base.playAnimation(animation.repeat(),
                                                transitionDuration: 0.3,
                                                startsPaused: false)
            XCTAssertTrue(controller.isValid,
                          "\(clip): retargeted playback controller invalid — joint names differ?")
            controller.stop()
        }
    }
}
