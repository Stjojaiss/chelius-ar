import SwiftUI

// MARK: - Studio Intro

/// Cinematic "developed together with" reveal — one big centre-stage beat at a
/// time (SDGs → Geopark → Hochschule Darmstadt). The user taps through each,
/// every tap gives a click + haptic. Ends into onboarding.
struct StudioIntroView: View {
    @EnvironmentObject private var coord: AppCoordinator
    @State private var stage = 0
    @State private var shown = false

    private struct Beat {
        let kicker: String
        let logos: [String]
        let title: String
        let caption: String
        let big: Bool          // single hero logo vs. a row of smaller ones
    }

    private let beats: [Beat] = [
        Beat(kicker: "IN SUPPORT OF",
             logos: ["sdg-04", "sdg-11", "sdg-15"],
             title: "Sustainable Development Goals",
             caption: "Quality Education · Sustainable Cities · Life on Land",
             big: false),
        Beat(kicker: "SET IN",
             logos: ["geopark-logo"],
             title: "UNESCO Global Geopark",
             caption: "Bergstraße · Odenwald",
             big: true),
        Beat(kicker: "A PROJECT AT",
             logos: ["hda-logo"],
             title: "Hochschule Darmstadt",
             caption: "AVRD · Elective P4 · 2026",
             big: true)
    ]

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [
                    Color(red: 0.09, green: 0.08, blue: 0.07),
                    BrandTokens.Color.sediment,
                    BrandTokens.Color.quartzSurface
                ],
                startPoint: .top, endPoint: .bottom
            )
            .ignoresSafeArea()

            RadialGradient(
                colors: [BrandTokens.Color.brass.opacity(0.14), .clear],
                center: .center, startRadius: 4, endRadius: 420
            )
            .ignoresSafeArea()

            // Studio label pinned near the top
            VStack {
                Text("DEVELOPED TOGETHER WITH")
                    .font(.system(size: 17, weight: .bold))
                    .tracking(4)
                    .foregroundStyle(BrandTokens.Color.brass.opacity(0.9))
                    .padding(.top, BrandTokens.Space.s9)
                Spacer()
            }

            // The current beat, centre stage
            beatView(beats[stage])
                .id(stage)
                .scaleEffect(shown ? 1 : 0.9)
                .opacity(shown ? 1 : 0)
                .padding(.horizontal, BrandTokens.Space.s5)

            // Progress dots + tap hint
            VStack {
                Spacer()
                HStack(spacing: BrandTokens.Space.s2) {
                    ForEach(0..<beats.count, id: \.self) { i in
                        Circle()
                            .fill(i == stage ? BrandTokens.Color.brass
                                              : BrandTokens.Color.graniteMist.opacity(0.4))
                            .frame(width: 7, height: 7)
                    }
                }
                Text("Swipe to continue")
                    .font(BrandTokens.Typeface.caption)
                    .foregroundStyle(BrandTokens.Color.parchment.opacity(0.5))
                    .padding(.top, BrandTokens.Space.s4)
                    .padding(.bottom, BrandTokens.Space.s9)
            }
        }
        .preferredColorScheme(.dark)
        .contentShape(Rectangle())
        .gesture(
            DragGesture(minimumDistance: 24)
                .onEnded { value in
                    guard abs(value.translation.width) > abs(value.translation.height) else { return }
                    next()
                }
        )
        .onAppear { reveal() }
    }

    private func beatView(_ beat: Beat) -> some View {
        VStack(spacing: BrandTokens.Space.s5) {
            Text(beat.kicker)
                .font(.system(size: 17, weight: .semibold))
                .tracking(3)
                .foregroundStyle(BrandTokens.Color.brass.opacity(0.9))

            HStack(spacing: BrandTokens.Space.s4) {
                ForEach(beat.logos, id: \.self) { name in
                    Image(name)
                        .resizable()
                        .renderingMode(name == "hda-logo" ? .template : .original)
                        .aspectRatio(contentMode: .fit)
                        .foregroundStyle(BrandTokens.Color.parchment)
                        .frame(height: beat.big ? 130 : 96)
                }
            }
            .shadow(color: BrandTokens.Color.brass.opacity(0.3), radius: 26)

            Text(beat.title)
                .font(.system(.title, design: .serif).bold())
                .foregroundStyle(BrandTokens.Color.parchment)
                .multilineTextAlignment(.center)

            Text(beat.caption)
                .font(.system(.callout, design: .serif))
                .foregroundStyle(BrandTokens.Color.parchment.opacity(0.85))
                .multilineTextAlignment(.center)
                .padding(.horizontal, BrandTokens.Space.s6)
        }
    }

    private func reveal() {
        shown = false
        withAnimation(.spring(response: 0.6, dampingFraction: 0.82)) { shown = true }
    }

    private func next() {
        SoundEngine.shared.tap()
        HapticEngine.impact(.light)
        if stage + 1 < beats.count {
            withAnimation(.easeIn(duration: 0.2)) { shown = false }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
                stage += 1
                reveal()
            }
        } else {
            // No separate onboarding/resume screen — decide directly:
            // returning players drop back into their saved phase, new
            // players go straight to permissions.
            let p = ProgressStore.shared.progress
            if p.currentPhase != .cheliusMeeting || !p.collectedToolIDs.isEmpty {
                coord.resumeFromProgress()
            } else {
                coord.advance(to: .permissions)
            }
        }
    }
}
