import SwiftUI

/// Primary action button styled with the brass/parchment theme.
/// Premium feel: brass gradient, soft glow, gentle press response.
///
/// One button language for every nav/confirm action in the app (Next, Back,
/// Continue, Got it, …) — `.primary` for the main call to action on a
/// screen, `.secondary` for a same-shape/same-font outlined variant so
/// paired or lesser actions (Back, Skip, Leave it) still read as part of
/// the same premium system instead of falling back to plain text links.
struct BrassButton: View {
    enum Prominence { case primary, secondary }

    let title: String
    var systemImage: String = "chevron.right"
    var prominence: Prominence = .primary
    var fullWidth: Bool = true
    let action: () -> Void

    var body: some View {
        Button {
            SoundEngine.shared.tap()
            HapticEngine.impact(.light)
            action()
        } label: {
            HStack(spacing: BrandTokens.Space.s2) {
                Image(systemName: systemImage)
                    .font(.system(size: 17, weight: .semibold))
                Text(title)
                    .font(.system(.body, design: .serif).weight(.semibold))
                    .tracking(0.3)
            }
            .foregroundStyle(prominence == .primary ? BrandTokens.Color.sediment : BrandTokens.Color.brass)
            .padding(.vertical, BrandTokens.Space.s4)
            .padding(.horizontal, BrandTokens.Space.s5)
            .frame(maxWidth: fullWidth ? .infinity : nil)
            .background(background)
            .overlay(strokeOverlay)
            .shadow(color: BrandTokens.Color.brass.opacity(prominence == .primary ? 0.35 : 0),
                    radius: 14, y: 5)
        }
        .buttonStyle(BrassPressStyle())
    }

    @ViewBuilder private var background: some View {
        switch prominence {
        case .primary:
            Capsule()
                .fill(
                    LinearGradient(
                        colors: [
                            Color(red: 0.95, green: 0.80, blue: 0.50),
                            BrandTokens.Color.brass,
                            Color(red: 0.76, green: 0.59, blue: 0.32)
                        ],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
        case .secondary:
            Capsule().fill(BrandTokens.Color.sediment.opacity(0.35))
        }
    }

    @ViewBuilder private var strokeOverlay: some View {
        switch prominence {
        case .primary:
            Capsule()
                .strokeBorder(
                    LinearGradient(
                        colors: [Color.white.opacity(0.55), Color.clear],
                        startPoint: .top,
                        endPoint: .bottom
                    ),
                    lineWidth: 1
                )
        case .secondary:
            Capsule().strokeBorder(BrandTokens.Color.brass.opacity(0.6), lineWidth: 1.5)
        }
    }
}

/// Circular icon button — the second half of the button language.
///
/// Back, settings, replay, close, notebook and the narration speaker were all
/// hand-rolled at each call site, and drifted: icons ranged 14–22 pt, padding
/// alternated between `s3` and `s4`, and some carried the dark disc behind
/// them while others floated bare on the AR feed. They now come from here, so
/// every icon action is the same size, the same disc, and the same press
/// response as `BrassButton`.
struct BrassIconButton: View {
    enum Size {
        /// Navigation and chrome (back, settings, replay, close).
        case standard
        /// Inline with text or inside a dense row.
        case compact

        var icon: CGFloat { self == .standard ? 18 : 15 }
        var padding: CGFloat { self == .standard ? BrandTokens.Space.s3 : BrandTokens.Space.s2 }
    }

    let systemImage: String
    var size: Size = .standard
    var tint: Color = BrandTokens.Color.parchment
    /// Accessibility label — icon-only controls carry no text for VoiceOver.
    var label: String
    let action: () -> Void

    var body: some View {
        Button {
            SoundEngine.shared.tap()
            HapticEngine.impact(.light)
            action()
        } label: {
            Image(systemName: systemImage)
                .font(.system(size: size.icon, weight: .semibold))
                .foregroundStyle(tint)
                .padding(size.padding)
                .background(Circle().fill(BrandTokens.Color.sediment.opacity(0.65)))
                .overlay(Circle().strokeBorder(BrandTokens.Color.brass.opacity(0.28), lineWidth: 1))
        }
        .buttonStyle(BrassPressStyle())
        .accessibilityLabel(label)
    }
}

/// Scales down slightly and dims the glow while pressed.
struct BrassPressStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.965 : 1.0)
            .opacity(configuration.isPressed ? 0.88 : 1.0)
            .animation(.spring(response: 0.25, dampingFraction: 0.7),
                       value: configuration.isPressed)
    }
}
