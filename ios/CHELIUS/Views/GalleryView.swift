import SwiftUI

/// Field Collection: the stones the walker has gathered, plus colorless
/// silhouettes of finds still out there. Tapping the prized stone reopens
/// Chelius's field-study table in AR to re-examine it.
struct GalleryView: View {
    @EnvironmentObject private var coord: AppCoordinator
    @ObservedObject private var store = ProgressStore.shared

    private func isCollected(_ artifact: Artifact) -> Bool {
        store.progress.collectedArtifactIDs.contains(artifact.id)
    }

    var body: some View {
        ZStack {
            BrandTokens.Color.sediment.ignoresSafeArea()
            VStack(spacing: 0) {
                RibbonLabel(text: "Field Collection")
                    .padding(.top, BrandTokens.Space.s7)

                ScrollView {
                    // Tools — Chelius's own equipment, not just what you find
                    // in the ground.
                    VStack(alignment: .leading, spacing: BrandTokens.Space.s3) {
                        Text("Tools")
                            .font(.system(.callout, design: .serif).bold())
                            .foregroundStyle(BrandTokens.Color.parchment)
                        HStack(spacing: BrandTokens.Space.s4) {
                            toolCard(.hammer)
                            toolCard(.lupe)
                        }
                    }
                    .padding(.horizontal, BrandTokens.Space.s5)
                    .padding(.top, BrandTokens.Space.s4)

                    LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())],
                              spacing: BrandTokens.Space.s4) {
                        ForEach(Array(BelongingsCatalog.stones.enumerated()),
                                id: \.element.id) { index, artifact in
                            if isCollected(artifact) {
                                collectedCard(artifact)
                            } else {
                                lockedCard(variant: index)
                            }
                        }
                    }
                    .padding(BrandTokens.Space.s5)

                    // Editorial video banners (only shown once links are set
                    // in MediaLinksCatalog).
                    if !MediaLinksCatalog.available.isEmpty {
                        VStack(alignment: .leading, spacing: BrandTokens.Space.s3) {
                            Text("The Story Behind the Stones")
                                .font(.system(.callout, design: .serif).bold())
                                .foregroundStyle(BrandTokens.Color.parchment)
                            ForEach(MediaLinksCatalog.available) { link in
                                VideoBannerView(link: link)
                            }
                        }
                        .padding(.horizontal, BrandTokens.Space.s5)
                        .padding(.bottom, BrandTokens.Space.s5)
                    }
                }

                HStack(spacing: BrandTokens.Space.s4) {
                    BrassIconButton(systemImage: "gearshape.fill",
                                    size: .compact,
                                    label: "Settings") {
                        coord.advance(to: .settings)
                    }
                    Spacer()
                }
                .padding(.horizontal, BrandTokens.Space.s6)
                .padding(.bottom, BrandTokens.Space.s6)
            }
        }
        .preferredColorScheme(.dark)
    }

    // MARK: - Tool card

    private func toolCard(_ kind: ToolKind) -> some View {
        let collected = store.progress.collectedToolIDs.contains(kind.rawValue)
        return ParchmentCard {
            VStack(spacing: BrandTokens.Space.s2) {
                if collected {
                    ToolSceneView(toolKind: kind)
                        .frame(height: 70)
                        .clipShape(RoundedRectangle(cornerRadius: 8))
                    Text(kind.displayName)
                        .font(BrandTokens.Typeface.caption.weight(.bold))
                        .foregroundStyle(BrandTokens.Color.sediment)
                } else {
                    Image(systemName: kind == .hammer ? "hammer.fill" : "magnifyingglass.circle.fill")
                        .font(.system(size: 26))
                        .foregroundStyle(BrandTokens.Color.graniteMist.opacity(0.35))
                        .frame(height: 70)
                    Text("Not yet found")
                        .font(BrandTokens.Typeface.caption)
                        .foregroundStyle(BrandTokens.Color.graniteMist.opacity(0.55))
                }
            }
            .frame(maxWidth: .infinity)
        }
    }

    // MARK: - Collected stone

    private func collectedCard(_ artifact: Artifact) -> some View {
        Button {
            guard artifact.kind == .prizedStone else { return }
            // Re-open Chelius's study table in AR; come back here afterwards.
            coord.fieldStudyReturn = .gallery
            coord.advance(to: .fieldStudy)
        } label: {
            ParchmentCard {
                VStack(alignment: .leading, spacing: BrandTokens.Space.s2) {
                    ZStack {
                        StoneSceneView(artifactKind: artifact.kind)
                            .frame(height: 110)
                            .clipShape(RoundedRectangle(cornerRadius: 10))
                            .allowsHitTesting(false)

                        if artifact.kind == .prizedStone {
                            VStack {
                                Spacer()
                                HStack(spacing: 4) {
                                    Image(systemName: "arkit").font(.system(size: 9))
                                    Text("Study in AR")
                                        .font(.system(size: 16, design: .serif).weight(.semibold))
                                }
                                .foregroundStyle(BrandTokens.Color.parchment)
                                .padding(.horizontal, 8)
                                .padding(.vertical, 4)
                                .background(Capsule().fill(BrandTokens.Color.brass.opacity(0.9)))
                                .padding(.bottom, 6)
                            }
                        }
                    }

                    Text(artifact.name)
                        .font(.system(.callout, design: .serif).bold())
                        .foregroundStyle(BrandTokens.Color.sediment)
                        .lineLimit(2)
                    Text(artifact.shortDescription)
                        .font(BrandTokens.Typeface.caption)
                        .foregroundStyle(BrandTokens.Color.sediment.opacity(0.7))
                        .lineLimit(3)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
        .buttonStyle(.plain)
    }

    // MARK: - Locked slot

    private func lockedCard(variant: Int) -> some View {
        VStack(spacing: BrandTokens.Space.s2) {
            ZStack {
                RoundedRectangle(cornerRadius: BrandTokens.Radius.card)
                    .fill(Color.white.opacity(0.04))
                    .overlay(
                        RoundedRectangle(cornerRadius: BrandTokens.Radius.card)
                            .strokeBorder(style: StrokeStyle(lineWidth: 1, dash: [5, 4]))
                            .foregroundStyle(BrandTokens.Color.graniteMist.opacity(0.3))
                    )

                StoneSilhouetteShape(variant: variant)
                    .fill(BrandTokens.Color.graniteMist.opacity(0.22))
                    .overlay(
                        StoneSilhouetteShape(variant: variant)
                            .stroke(BrandTokens.Color.graniteMist.opacity(0.4), lineWidth: 1)
                    )
                    .padding(30)
            }
            .frame(height: 150)

            Text("Not yet discovered")
                .font(BrandTokens.Typeface.caption)
                .foregroundStyle(BrandTokens.Color.graniteMist.opacity(0.55))
        }
        .frame(maxWidth: .infinity)
    }
}
