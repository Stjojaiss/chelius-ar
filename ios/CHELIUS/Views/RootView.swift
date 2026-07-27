import SwiftUI

/// Top-level router driven by AppCoordinator.screen.
struct RootView: View {
    @EnvironmentObject private var coord: AppCoordinator

    var body: some View {
        Group {
            switch coord.screen {
            // Onboarding
            case .splash:           SplashView()
            case .studioIntro:      StudioIntroView()
            case .permissions:      PermissionsView()
            case .geoparkAgreement: GeoparkAgreementView()
            case .introCutscene:    IntroCutsceneView()

            // New experience flow
            case .walkingToChelius:
                WalkingView(destination: .chelius) {
                    coord.advance(to: .cheliusMeeting)
                }
            case .cheliusMeeting:
                CheliusMeetingView()
            case .walkingToTool(let kind):
                WalkingView(destination: .tool(kind)) {
                    coord.advance(to: .arToolFinder(kind))
                }
            case .arToolFinder(let kind):
                ARToolFinderView(toolKind: kind) {
                    coord.collectTool(Tool(
                        id: kind.rawValue, kind: kind,
                        name: kind.displayName,
                        shortDescription: kind.shortDescription,
                        markerID: nil, isCollected: true
                    ))
                }
                // Force a fresh view (and thus a fresh AR session/controller)
                // per tool — otherwise SwiftUI reuses the hammer finder's state
                // and the magnifying glass appears "already found".
                .id(kind)
            case .mapReveal:
                MapRevealView()
            case .walkingToStone:
                WalkingView(destination: .stone) {
                    // Go straight to the combined hammer+lupe minigame
                    coord.advance(to: .hammerMinigame)
                }
            case .hammerMinigame, .lupeMinigame:
                // HammerMinigameView handles both hammer AND lupe in one AR session
                // (.lupeMinigame is the resume-from-progress path and enters the same view).
                // onCompleted fires after the lupe crystal-discovery — go straight to belonging.
                HammerMinigameView {
                    coord.completeLupeMinigame()
                }
            case .notebook:
                NotebookView()
            case .fieldStudy:
                FieldStudyView()

            // Post-experience
            case .belonging:        BelongingCardView()
            case .outro:            OutroView()
            case .gallery:          GalleryView()
            case .settings:         SettingsView()
            case .credits:          CreditsView()
            case .shareCard:        ShareCardView()
            }
        }
        .animation(BrandTokens.Motion.standard, value: coord.screen)
        .onAppear { AudioService.shared.apply(screen: coord.screen) }
        .onChange(of: coord.screen) { _, screen in
            AudioService.shared.apply(screen: screen)
        }
    }
}
