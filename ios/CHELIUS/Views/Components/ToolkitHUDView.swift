import SwiftUI

/// Right-side overlay showing the player's collected toolkit as small 3D icons.
/// Each slot lights up with a brass border once the corresponding tool is collected.
/// Tapping the notebook slot opens the full notebook hub.
struct ToolkitHUDView: View {

    @EnvironmentObject private var coordinator: AppCoordinator
    @ObservedObject private var store = ProgressStore.shared

    @State private var showNotebookTooltip = false

    private let slotSize: CGFloat = 60
    private static let tooltipShownKey = "hud-tooltip-shown"

    var body: some View {
        VStack(spacing: 10) {
            notebookSlot
            toolSlot(.hammer)
            toolSlot(.lupe)
        }
        .padding(10)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(.black.opacity(0.50))
                .overlay(
                    RoundedRectangle(cornerRadius: 20)
                        .stroke(BrandTokens.Color.brass.opacity(0.30), lineWidth: 1)
                )
        )
        .overlay(alignment: .topLeading) {
            if showNotebookTooltip {
                notebookTooltip
                    .transition(.opacity.combined(with: .move(edge: .trailing)))
            }
        }
        .onAppear { maybeShowTooltip() }
    }

    // MARK: - First-Time Notebook Tooltip

    private var notebookTooltip: some View {
        HStack(spacing: 0) {
            Text("Your field notebook — tap to open")
                .font(.system(size: 16, weight: .semibold, design: .serif))
                .foregroundStyle(BrandTokens.Color.sediment)
                .multilineTextAlignment(.leading)
                .padding(.horizontal, 10)
                .padding(.vertical, 8)
                .background(
                    RoundedRectangle(cornerRadius: 10)
                        .fill(BrandTokens.Color.parchment)
                        .shadow(color: .black.opacity(0.35), radius: 4, y: 2)
                )

            // Small arrow pointing at the notebook slot
            Triangle()
                .fill(BrandTokens.Color.parchment)
                .frame(width: 8, height: 12)
        }
        .frame(width: 230, alignment: .trailing)
        .offset(x: -234, y: 14)
        .onTapGesture { dismissTooltip() }
    }

    private func maybeShowTooltip() {
        let notebookCollected = store.progress.collectedToolIDs.contains(ToolKind.notizbuch.rawValue)
        guard notebookCollected,
              !UserDefaults.standard.bool(forKey: Self.tooltipShownKey) else { return }
        UserDefaults.standard.set(true, forKey: Self.tooltipShownKey)
        withAnimation(.easeOut(duration: 0.35).delay(0.5)) {
            showNotebookTooltip = true
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 4.5) {
            dismissTooltip()
        }
    }

    private func dismissTooltip() {
        guard showNotebookTooltip else { return }
        withAnimation(.easeIn(duration: 0.3)) {
            showNotebookTooltip = false
        }
    }

    // MARK: - Notebook Slot (tappable)

    private var notebookSlot: some View {
        let collected = store.progress.collectedToolIDs.contains(ToolKind.notizbuch.rawValue)
        return VStack(spacing: 2) {
            Button {
                dismissTooltip()
                coordinator.advance(to: .notebook)
            } label: {
                slotContent(kind: .notizbuch, collected: collected)
            }
            .buttonStyle(.plain)

            if collected {
                Text("Notebook")
                    .font(.system(size: 15, weight: .semibold))
                    .tracking(0.5)
                    .foregroundStyle(BrandTokens.Color.brass.opacity(0.85))
            }
        }
        .animation(.easeInOut(duration: 0.4), value: collected)
    }

    // MARK: - Regular Slot

    @ViewBuilder
    private func toolSlot(_ kind: ToolKind) -> some View {
        let collected = store.progress.collectedToolIDs.contains(kind.rawValue)
        slotContent(kind: kind, collected: collected)
            .animation(.easeInOut(duration: 0.4), value: collected)
    }

    // MARK: - Shared Slot Visual

    private func slotContent(kind: ToolKind, collected: Bool) -> some View {
        ZStack {
            // Background circle
            Circle()
                .fill(collected
                      ? BrandTokens.Color.brass.opacity(0.18)
                      : Color.white.opacity(0.06))
                .frame(width: slotSize, height: slotSize)

            // Border
            Circle()
                .stroke(
                    collected ? BrandTokens.Color.brass.opacity(0.80) : Color.white.opacity(0.18),
                    lineWidth: collected ? 2 : 1
                )
                .frame(width: slotSize, height: slotSize)

            // 3D model — low FPS to save GPU since it's a tiny icon
            ToolSceneView(toolKind: kind, preferredFPS: 15)
                .frame(width: slotSize - 8, height: slotSize - 8)
                .clipShape(Circle())
                .opacity(collected ? 1.0 : 0.28)
                .grayscale(collected ? 0.0 : 0.85)

            // Brass gleam dot for collected tools
            if collected {
                Circle()
                    .fill(BrandTokens.Color.brass)
                    .frame(width: 8, height: 8)
                    .offset(x: (slotSize / 2) - 8, y: -(slotSize / 2) + 8)
            }
        }
    }
}

/// Small right-pointing arrow used by the tooltip balloon.
private struct Triangle: Shape {
    func path(in rect: CGRect) -> Path {
        var p = Path()
        p.move(to: CGPoint(x: rect.minX, y: rect.minY))
        p.addLine(to: CGPoint(x: rect.maxX, y: rect.midY))
        p.addLine(to: CGPoint(x: rect.minX, y: rect.maxY))
        p.closeSubpath()
        return p
    }
}
