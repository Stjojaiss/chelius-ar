import SwiftUI
import SceneKit

/// The Field Notebook — central hub and overview of the CHELIUS experience.
/// Three swipeable pages: Journey progress · Field Collection · Field Notes/achievements.
/// From here the user can continue their journey or re-examine collected specimens.
struct NotebookView: View {

    @EnvironmentObject private var coordinator: AppCoordinator
    @ObservedObject private var store = ProgressStore.shared

    // Dev aid: SIMCTL_CHILD_DEV_NOTEBOOK_PAGE=collection|fieldNotes jumps
    // straight to a page for simulator self-tests (same spirit as DEV_SCREEN).
    @State private var page: Page = {
        switch ProcessInfo.processInfo.environment["DEV_NOTEBOOK_PAGE"] {
        case "collection": return .collection
        case "fieldNotes": return .fieldNotes
        default:           return .journey
        }
    }()
    @State private var showStoneViewer = false

    enum Page: Int, CaseIterable {
        case journey, collection, fieldNotes

        var title: String {
            switch self {
            case .journey:    return "Journey"
            case .collection: return "Collection"
            case .fieldNotes: return "Field Notes"
            }
        }
        var icon: String {
            switch self {
            case .journey:    return "map.fill"
            case .collection: return "cylinder.split.1x2.fill"
            case .fieldNotes: return "doc.text.fill"
            }
        }
    }

    var body: some View {
        ZStack {
            // Aged parchment background — warm gradient + soft vignette so the
            // notebook reads as real 1888 paper, not a flat light-mode screen.
            agedParchment.ignoresSafeArea()

            VStack(spacing: 0) {
                header

                // Tab picker
                tabBar
                    .padding(.top, BrandTokens.Space.s2)

                BrassDivider()
                    .padding(.top, BrandTokens.Space.s2)

                // Swipeable pages
                TabView(selection: $page) {
                    journeyPage
                        .tag(Page.journey)
                    collectionPage
                        .tag(Page.collection)
                    fieldNotesPage
                        .tag(Page.fieldNotes)
                }
                .tabViewStyle(.page(indexDisplayMode: .never))
            }
        }
        // "Back to journey" moved down here, out of the cramped top header —
        // the same premium BrassButton used for every other primary action
        // in the app, anchored bottom-right, in actual thumb reach.
        .overlay(alignment: .bottomTrailing) {
            BrassButton(title: "Back to journey", systemImage: "arrow.right", fullWidth: false) {
                coordinator.resumeFromProgress()
            }
            .padding(.trailing, BrandTokens.Space.s4)
            .padding(.bottom, BrandTokens.Space.s7)
        }
        .sheet(isPresented: $showStoneViewer) {
            stoneDetailSheet
        }
    }

    // MARK: - Aged paper background

    private var agedParchment: some View {
        ZStack {
            LinearGradient(
                colors: [
                    SwiftUI.Color(red: 0.97, green: 0.93, blue: 0.84),
                    BrandTokens.Color.parchment,
                    SwiftUI.Color(red: 0.90, green: 0.83, blue: 0.70)
                ],
                startPoint: .top, endPoint: .bottom
            )
            RadialGradient(
                colors: [.clear, SwiftUI.Color(red: 0.45, green: 0.36, blue: 0.24).opacity(0.20)],
                center: .center, startRadius: 220, endRadius: 640
            )
        }
    }

    // MARK: - Header

    private var header: some View {
        ZStack {
            VStack(spacing: 2) {
                Text("Field Notebook")
                    .font(.system(.title3, design: .serif).bold())
                    .foregroundStyle(BrandTokens.Color.sediment)
                Text("Karl Chelius · 1888")
                    .font(BrandTokens.Typeface.caption)
                    .foregroundStyle(BrandTokens.Color.graniteMist)
            }

            HStack {
                // Back — returns to active experience phase. Same
                // icon-in-a-circle treatment used everywhere else in the
                // app (CheliusMeetingView, FieldStudyView) instead of a
                // plain text link.
                BrassIconButton(systemImage: "chevron.left", label: "Back") {
                    coordinator.resumeFromProgress()
                }
                Spacer()
            }
        }
        .padding(.horizontal, BrandTokens.Space.s5)
        .padding(.vertical, BrandTokens.Space.s4)
        .background(Color.clear)
    }

    // MARK: - Tab Bar

    private var tabBar: some View {
        HStack(spacing: 0) {
            ForEach(Page.allCases, id: \.rawValue) { p in
                Button {
                    withAnimation(.easeInOut(duration: 0.25)) { page = p }
                } label: {
                    VStack(spacing: BrandTokens.Space.s1) {
                        Image(systemName: p.icon)
                            .font(.system(size: 14))
                        Text(p.title)
                            .font(BrandTokens.Typeface.caption.weight(page == p ? .bold : .regular))
                    }
                    .foregroundStyle(page == p ? BrandTokens.Color.sediment : BrandTokens.Color.graniteMist)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, BrandTokens.Space.s2)
                    .overlay(alignment: .bottom) {
                        if page == p {
                            BrandTokens.Color.brass
                                .frame(height: 2)
                        }
                    }
                }
            }
        }
        .padding(.horizontal, BrandTokens.Space.s3)
    }

    // MARK: - Page 1: Journey

    private var journeyPage: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 0) {
                Text("Your Path Through the Felsenmeer")
                    .font(BrandTokens.Typeface.caption)
                    .foregroundStyle(BrandTokens.Color.graniteMist)
                    .padding(.horizontal, BrandTokens.Space.s5)
                    .padding(.top, BrandTokens.Space.s5)
                    .padding(.bottom, BrandTokens.Space.s4)

                ForEach(journeySteps.indices, id: \.self) { i in
                    journeyStepRow(journeySteps[i], isLast: i == journeySteps.count - 1)
                }
            }
            .padding(.bottom, BrandTokens.Space.s8)
        }
        .background(Color.clear)
    }

    // MARK: - Journey step data

    private struct JourneyStep {
        let icon: String
        let title: String
        let subtitle: String
        let done: Bool
        let active: Bool   // the step currently in progress
    }

    private var journeySteps: [JourneyStep] {
        let p = store.progress
        let phase = p.currentPhase

        return [
            JourneyStep(
                icon: "person.fill",
                title: "Meet Karl Chelius",
                subtitle: "AR encounter on a detected surface",
                done: phase != .cheliusMeeting,
                active: phase == .cheliusMeeting
            ),
            JourneyStep(
                icon: "book.closed.fill",
                title: "Receive the Field Notebook",
                subtitle: "Every discovery must be recorded",
                done: p.collectedToolIDs.contains("notizbuch"),
                active: phase == .notebookGift
            ),
            JourneyStep(
                icon: "hammer.fill",
                title: "Find the Geologist's Hammer",
                subtitle: "Pan the camera — locate the tool in AR",
                done: p.collectedToolIDs.contains("hammer"),
                active: phase == .walkingToHammer || phase == .hammerFound
            ),
            JourneyStep(
                icon: "magnifyingglass.circle.fill",
                title: "Find the Magnifying Glass",
                subtitle: "Second tool — look closely",
                done: p.collectedToolIDs.contains("lupe"),
                active: phase == .walkingToLupe || phase == .lupeFound
            ),
            JourneyStep(
                icon: "map.fill",
                title: "Discover the Way",
                subtitle: "Chelius shows you his hand-drawn map",
                done: phase == .walkingToStone || phase == .stoneRevealed
                    || phase == .hammerMinigame || phase == .lupeMinigame || phase == .outro,
                active: phase == .mapReveal
            ),
            JourneyStep(
                icon: "circle.hexagongrid.fill",
                title: "Find the Melaquartz Diorite",
                subtitle: "Locate the stone in AR",
                done: phase == .hammerMinigame || phase == .lupeMinigame || phase == .outro,
                active: phase == .walkingToStone || phase == .stoneRevealed
            ),
            JourneyStep(
                icon: "flame.fill",
                title: "Crack Open the Stone",
                subtitle: "Swing your phone like a hammer",
                done: p.hasCompletedHammerMinigame || p.hasCompletedLupeMinigame || phase == .outro,
                active: phase == .hammerMinigame
            ),
            JourneyStep(
                icon: "sparkles",
                title: "Examine the Crystals",
                subtitle: "Use the magnifying glass on the fracture",
                done: p.hasCompletedLupeMinigame,
                active: phase == .lupeMinigame
            ),
        ]
    }

    private func journeyStepRow(_ step: JourneyStep, isLast: Bool) -> some View {
        // Future steps stay a mystery — showing "Find the Melaquartz
        // Diorite" three steps ahead spoils what's coming. Only reveal
        // title/subtitle once a step is active or done.
        let locked = !step.done && !step.active
        let displayIcon = locked ? "questionmark" : step.icon
        let displayTitle = locked ? "To be discovered…" : step.title
        let displaySubtitle = locked ? "Keep going to find out" : step.subtitle

        return HStack(alignment: .top, spacing: 0) {
            // Timeline spine
            VStack(spacing: 0) {
                // Dot
                ZStack {
                    if step.done {
                        Circle().fill(BrandTokens.Color.brass)
                    } else if step.active {
                        Circle().fill(BrandTokens.Color.magma.opacity(0.85))
                    } else {
                        // Outlined ring instead of a low-contrast filled disc —
                        // the old grey-on-grey fill made future steps read as
                        // broken/missing icons rather than "not reached yet".
                        Circle()
                            .strokeBorder(BrandTokens.Color.graniteMist.opacity(0.5), lineWidth: 1.5)
                            .background(Circle().fill(BrandTokens.Color.sediment.opacity(0.04)))
                    }
                    Image(systemName: step.done ? "checkmark" : displayIcon)
                        .font(.system(size: step.done ? 12 : 11, weight: .bold))
                        .foregroundStyle(step.done || step.active
                                         ? .white
                                         : BrandTokens.Color.sediment.opacity(0.4))
                }
                .frame(width: 30, height: 30)

                // Vertical line connecting to next
                if !isLast {
                    Rectangle()
                        .fill(BrandTokens.Color.graniteMist.opacity(0.3))
                        .frame(width: 2)
                        .frame(maxHeight: .infinity)
                        .padding(.vertical, 2)
                }
            }
            .frame(width: 46)
            .padding(.leading, BrandTokens.Space.s5)

            // Content
            VStack(alignment: .leading, spacing: BrandTokens.Space.s1) {
                Text(displayTitle)
                    .font(.system(.callout, design: .serif).weight(step.active ? .bold : .regular))
                    .italic(locked)
                    .foregroundStyle(step.done || step.active
                                     ? BrandTokens.Color.sediment
                                     : BrandTokens.Color.sediment.opacity(0.55))

                Text(displaySubtitle)
                    .font(BrandTokens.Typeface.caption)
                    .foregroundStyle(BrandTokens.Color.sediment.opacity(0.45))

                if step.active {
                    Text("CURRENTLY ACTIVE")
                        .font(.system(size: 15, weight: .bold))
                        .tracking(1.5)
                        .foregroundStyle(BrandTokens.Color.magma)
                        .padding(.top, 1)
                }
            }
            .padding(.leading, BrandTokens.Space.s3)
            .padding(.bottom, isLast ? BrandTokens.Space.s4 : BrandTokens.Space.s5)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    // MARK: - Page 2: Field Collection

    private var collectionPage: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: BrandTokens.Space.s5) {
                Text("Tools & Finds from the Field")
                    .font(BrandTokens.Typeface.caption)
                    .foregroundStyle(BrandTokens.Color.graniteMist)
                    .padding(.top, BrandTokens.Space.s5)
                    .padding(.horizontal, BrandTokens.Space.s5)

                // Tools grid
                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible()), GridItem(.flexible())],
                          spacing: BrandTokens.Space.s4) {
                    collectionCard(.notizbuch)
                    collectionCard(.hammer)
                    collectionCard(.lupe)
                }
                .padding(.horizontal, BrandTokens.Space.s5)

                BrassDivider()
                    .padding(.horizontal, BrandTokens.Space.s5)

                // Stones section — trophy wall
                VStack(alignment: .leading, spacing: 2) {
                    Text("Stone Collection")
                        .font(.system(.callout, design: .serif).bold())
                        .foregroundStyle(BrandTokens.Color.sediment)
                    Text("Trophies from the field — and mysteries yet to find")
                        .font(BrandTokens.Typeface.caption)
                        .foregroundStyle(BrandTokens.Color.graniteMist)
                }
                .padding(.horizontal, BrandTokens.Space.s5)

                stoneSectionContent

            }
            .padding(.bottom, BrandTokens.Space.s8)
        }
        .background(Color.clear)
    }

    private func collectionCard(_ kind: ToolKind) -> some View {
        let collected = store.progress.collectedToolIDs.contains(kind.rawValue)
        return VStack(spacing: BrandTokens.Space.s2) {
            ZStack {
                RoundedRectangle(cornerRadius: 12)
                    .fill(collected ? BrandTokens.Color.brass.opacity(0.12) : Color.white.opacity(0.4))
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(collected ? BrandTokens.Color.brass.opacity(0.6) : BrandTokens.Color.graniteMist.opacity(0.25), lineWidth: 1)
                    )
                    .aspectRatio(1, contentMode: .fit)

                if collected {
                    ToolSceneView(toolKind: kind, preferredFPS: 20)
                        .padding(8)
                        .opacity(1.0)
                } else {
                    Image(systemName: toolIcon(kind))
                        .font(.system(size: 26))
                        .foregroundStyle(BrandTokens.Color.graniteMist.opacity(0.35))
                }
            }

            Text(kind.displayName)
                .font(BrandTokens.Typeface.caption)
                .foregroundStyle(collected ? BrandTokens.Color.sediment : BrandTokens.Color.graniteMist.opacity(0.5))
                .multilineTextAlignment(.center)
                .lineLimit(2)
        }
        .opacity(collected ? 1 : 0.55)
    }

    /// The stone appears in the collection as soon as it has been cracked
    /// open — not only after the full loupe phase (players open the notebook
    /// mid-minigame and expect their find to be there).
    private var stoneDiscovered: Bool {
        let p = store.progress
        return p.hasCompletedLupeMinigame
            || p.hasCompletedHammerMinigame
            || p.notebookEntries.contains { $0.id == "note-stone-cracked" }
            || p.currentPhase == .outro
    }

    /// Trophy-wall grid, driven by the belongings catalog (stones only):
    /// collected finds show as real tiles, everything else is a veiled gray
    /// stone silhouette — a shape still waiting to be discovered.
    private var stoneSectionContent: some View {
        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())],
                  spacing: BrandTokens.Space.s4) {
            ForEach(Array(BelongingsCatalog.stones.enumerated()), id: \.element.id) { index, artifact in
                if isCollected(artifact) {
                    if artifact.kind == .prizedStone {
                        discoveredStoneTile
                    } else {
                        discoveredFindTile(artifact)
                    }
                } else {
                    lockedStoneTile(hint: lockedHint(for: artifact), variant: index)
                }
            }
        }
        .padding(.horizontal, BrandTokens.Space.s5)
    }

    private func isCollected(_ artifact: Artifact) -> Bool {
        store.progress.collectedArtifactIDs.contains(artifact.id)
            || (artifact.kind == .prizedStone && stoneDiscovered)
    }

    /// Vague per-find teasers — hint at what's out there without naming it.
    private func lockedHint(for artifact: Artifact) -> String {
        switch artifact.kind {
        case .prizedStone:   return "Complete the journey to reveal your first find"
        case .buntsandstein: return "Red walls in the southern Odenwald…"
        case .graniteQuartz: return "Something glitters in the northern hills…"
        case .fernFossil:    return "A trace of ancient life, pressed in stone…"
        case .inkBottle:     return ""   // not part of the stone collection
        }
    }

    /// A collected non-stone find (e.g. the ink bottle).
    private func discoveredFindTile(_ artifact: Artifact) -> some View {
        VStack(spacing: BrandTokens.Space.s2) {
            ZStack {
                RoundedRectangle(cornerRadius: 14)
                    .fill(BrandTokens.Color.sediment.opacity(0.10))
                    .overlay(
                        RoundedRectangle(cornerRadius: 14)
                            .stroke(BrandTokens.Color.brass.opacity(0.6), lineWidth: 1.5)
                    )
                    .aspectRatio(1, contentMode: .fit)

                Image(systemName: findIcon(artifact.kind))
                    .font(.system(size: 34, weight: .light))
                    .foregroundStyle(BrandTokens.Color.brass)
            }

            Text(artifact.name)
                .font(BrandTokens.Typeface.caption.weight(.bold))
                .foregroundStyle(BrandTokens.Color.sediment)
                .lineLimit(1)
            Text("Odenwald · 1888")
                .font(BrandTokens.Typeface.caption)
                .foregroundStyle(BrandTokens.Color.graniteMist)
        }
    }

    private func findIcon(_ kind: Artifact.Kind) -> String {
        switch kind {
        case .prizedStone:   return "diamond.fill"
        case .buntsandstein: return "square.stack.3d.up.fill"
        case .graniteQuartz: return "sparkles"
        case .fernFossil:    return "leaf.fill"
        case .inkBottle:     return "drop.fill"
        }
    }

    /// The player's real find — tap to open it on Chelius's field table in AR.
    private var discoveredStoneTile: some View {
        Button {
            showStoneViewer = true
        } label: {
            VStack(spacing: BrandTokens.Space.s2) {
                ZStack {
                    RoundedRectangle(cornerRadius: 14)
                        .fill(BrandTokens.Color.sediment.opacity(0.10))
                        .overlay(
                            RoundedRectangle(cornerRadius: 14)
                                .stroke(BrandTokens.Color.brass.opacity(0.6), lineWidth: 1.5)
                        )
                        .aspectRatio(1, contentMode: .fit)

                    StoneSceneView(artifactKind: .prizedStone)
                        .padding(10)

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
                        .padding(.bottom, 8)
                    }
                }

                Text("Melaquartz Diorite")
                    .font(BrandTokens.Typeface.caption.weight(.bold))
                    .foregroundStyle(BrandTokens.Color.sediment)
                    .lineLimit(1)
                Text("Odenwald · 1888")
                    .font(BrandTokens.Typeface.caption)
                    .foregroundStyle(BrandTokens.Color.graniteMist)
            }
        }
        .buttonStyle(.plain)
    }

    /// A veiled future-discovery tile: a colorless stone silhouette — the
    /// shape is there, the find isn't.
    private func lockedStoneTile(hint: String, variant: Int = 0) -> some View {
        VStack(spacing: BrandTokens.Space.s2) {
            ZStack {
                RoundedRectangle(cornerRadius: 14)
                    .fill(BrandTokens.Color.sediment.opacity(0.05))
                    .overlay(
                        RoundedRectangle(cornerRadius: 14)
                            .strokeBorder(style: StrokeStyle(lineWidth: 1, dash: [5, 4]))
                            .foregroundStyle(BrandTokens.Color.graniteMist.opacity(0.35))
                    )
                    .aspectRatio(1, contentMode: .fit)

                StoneSilhouetteShape(variant: variant)
                    .fill(BrandTokens.Color.graniteMist.opacity(0.30))
                    .overlay(
                        StoneSilhouetteShape(variant: variant)
                            .stroke(BrandTokens.Color.graniteMist.opacity(0.45), lineWidth: 1)
                    )
                    .padding(22)
            }

            Text("Not yet discovered")
                .font(BrandTokens.Typeface.caption.weight(.bold))
                .foregroundStyle(BrandTokens.Color.graniteMist.opacity(0.6))
            Text(hint)
                .font(BrandTokens.Typeface.caption)
                .foregroundStyle(BrandTokens.Color.graniteMist.opacity(0.45))
                .multilineTextAlignment(.center)
                .lineLimit(2)
        }
    }

    // MARK: - Page 3: Field Notes

    private var fieldNotesPage: some View {
        ScrollView(showsIndicators: false) {
            LazyVStack(spacing: BrandTokens.Space.s4) {
                let entries = store.progress.notebookEntries
                if entries.isEmpty {
                    emptyFieldNotes
                } else {
                    ForEach(entries) { entry in
                        NotebookEntryCard(entry: entry)
                    }
                }
            }
            .padding(.horizontal, BrandTokens.Space.s5)
            .padding(.vertical, BrandTokens.Space.s5)
        }
        .background(Color.clear)
    }

    private var emptyFieldNotes: some View {
        VStack(spacing: BrandTokens.Space.s3) {
            Image(systemName: "book.closed")
                .font(.system(size: 40))
                .foregroundStyle(BrandTokens.Color.graniteMist)
            Text("No field notes yet.")
                .font(BrandTokens.Typeface.caption)
                .foregroundStyle(BrandTokens.Color.graniteMist)
            Text("Complete tasks to collect entries.")
                .font(BrandTokens.Typeface.caption)
                .foregroundStyle(BrandTokens.Color.graniteMist.opacity(0.6))
        }
        .padding(.top, BrandTokens.Space.s9)
    }

    // MARK: - Stone Detail Sheet

    private var stoneDetailSheet: some View {
        VStack(spacing: 0) {
            // Sheet handle
            RoundedRectangle(cornerRadius: 2)
                .fill(BrandTokens.Color.graniteMist.opacity(0.4))
                .frame(width: 36, height: 4)
                .padding(.top, BrandTokens.Space.s3)

            HStack {
                Spacer()
                BrassIconButton(systemImage: "xmark", label: "Close") {
                    showStoneViewer = false
                }
                .padding(BrandTokens.Space.s4)
            }

            Text("Melaquartz Diorite")
                .font(.system(.title2, design: .serif).bold())
                .foregroundStyle(BrandTokens.Color.sediment)

            Text("Variscan orogeny · approx. 340 million years old · Odenwald")
                .font(BrandTokens.Typeface.caption)
                .foregroundStyle(BrandTokens.Color.graniteMist)
                .padding(.top, 2)
                .multilineTextAlignment(.center)
                .padding(.horizontal)

            // Open the AR field-study table (Chelius's examination setup)
            BrassButton(title: "Study in AR", systemImage: "arkit") {
                showStoneViewer = false
                coordinator.advance(to: .fieldStudy)
            }
            .padding(.horizontal, BrandTokens.Space.s5)
            .padding(.vertical, BrandTokens.Space.s3)

            BrassDivider()
                .padding(.vertical, BrandTokens.Space.s4)

            // Interactive 3D stone viewer
            StoneSceneView(artifactKind: .prizedStone)
                .frame(maxWidth: .infinity)
                .frame(height: UIScreen.main.bounds.height * 0.38)
                .clipShape(RoundedRectangle(cornerRadius: 20))
                .overlay(
                    RoundedRectangle(cornerRadius: 20)
                        .stroke(BrandTokens.Color.brass.opacity(0.3), lineWidth: 1)
                )
                .padding(.horizontal, BrandTokens.Space.s5)

            Text("Drag to rotate · Pinch to zoom")
                .font(BrandTokens.Typeface.caption)
                .foregroundStyle(BrandTokens.Color.graniteMist)
                .padding(.top, BrandTokens.Space.s3)

            BrassDivider()
                .padding(.vertical, BrandTokens.Space.s4)

            ScrollView {
                Text("Melaquartz diorite is a plutonic igneous rock, formed roughly 340 million years ago during the Variscan orogeny. The molten rock cooled slowly, 12 to 15 kilometers beneath the Earth's surface — which is why its crystals are visible to the naked eye: light feldspar and quartz, dark hornblende and biotite. Woolsack weathering rounded the boulders, and during the last ice age they slid down the slope of the Felsberg as a block field. Karl Chelius mapped the Odenwald from 1888 onward for the Geological Survey in Darmstadt.")
                    .font(.system(.callout, design: .serif))
                    .foregroundStyle(BrandTokens.Color.sediment.opacity(0.85))
                    .multilineTextAlignment(.leading)
                    .padding(.horizontal, BrandTokens.Space.s5)
            }

            Spacer()
        }
        .background(BrandTokens.Color.parchment.ignoresSafeArea())
        .presentationDetents([.large])
        .presentationDragIndicator(.hidden)
    }

    // MARK: - Helpers

    private func toolIcon(_ kind: ToolKind) -> String {
        switch kind {
        case .hammer:    return "hammer.fill"
        case .lupe:      return "magnifyingglass.circle.fill"
        case .notizbuch: return "book.closed.fill"
        }
    }
}

// MARK: - Entry Card

private struct NotebookEntryCard: View {
    let entry: NotebookEntry

    var body: some View {
        VStack(alignment: .leading, spacing: BrandTokens.Space.s2) {
            HStack {
                kindIcon
                    .font(.callout)
                    .foregroundStyle(BrandTokens.Color.brass)
                Text(entry.title)
                    .font(.system(.callout, design: .serif).bold())
                    .foregroundStyle(BrandTokens.Color.sediment)
                Spacer()
            }
            Text(entry.dateUnlocked, style: .date)
                .font(BrandTokens.Typeface.caption)
                .foregroundStyle(BrandTokens.Color.graniteMist)
            BrassDivider()
            Text(entry.body)
                .font(BrandTokens.Typeface.caption)
                .foregroundStyle(BrandTokens.Color.sediment.opacity(0.8))
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(BrandTokens.Space.s4)
        .background(
            RoundedRectangle(cornerRadius: BrandTokens.Radius.card)
                .fill(BrandTokens.Color.parchment)
                .shadow(color: .black.opacity(0.06), radius: 4, y: 2)
        )
        .overlay(
            RoundedRectangle(cornerRadius: BrandTokens.Radius.card)
                .stroke(BrandTokens.Color.brass.opacity(0.25), lineWidth: 1)
        )
    }

    private var kindIcon: Image {
        switch entry.kind {
        case .achievement:     return Image(systemName: "star.fill")
        case .cheliusDocument: return Image(systemName: "doc.text.fill")
        case .userPhoto:       return Image(systemName: "photo.fill")
        }
    }
}
