import SwiftUI

/// One-shot particle burst rendered as a SwiftUI overlay (Canvas +
/// TimelineView). Used over AR views for moments RealityKit can't do on
/// iOS 17 (ParticleEmitterComponent is iOS 18+): stone-crack dust, crystal
/// sparkle, Chelius's golden materialize motes.
///
/// Usage: `.overlay(ParticleBurstView(preset: .dust, trigger: crackCount))`
/// — each change of `trigger` fires one burst at `origin` (unit coords).
struct ParticleBurstView: View {
    enum Preset {
        case dust        // earthy puff, falls with gravity
        case sparkle     // bright glints rising slightly
        case goldenMotes // slow warm motes drifting upward

        var config: Config {
            switch self {
            case .dust:
                return Config(count: 26, colors: [
                    Color(red: 0.45, green: 0.36, blue: 0.26),
                    Color(red: 0.55, green: 0.47, blue: 0.36),
                    Color(red: 0.35, green: 0.29, blue: 0.22),
                ], speed: 120...300, size: 3...9, lifetime: 0.9...1.6,
                   gravity: 260, spread: .pi, upwardBias: -60, fadePower: 1.4)
            case .sparkle:
                return Config(count: 22, colors: [
                    .white,
                    Color(red: 0.85, green: 0.92, blue: 1.0),
                    Color(red: 0.75, green: 0.85, blue: 1.0),
                ], speed: 60...190, size: 2...5, lifetime: 0.6...1.2,
                   gravity: -30, spread: 2 * .pi, upwardBias: 0, fadePower: 2.0)
            case .goldenMotes:
                return Config(count: 18, colors: [
                    Color(red: 0.85, green: 0.70, blue: 0.35),
                    Color(red: 0.95, green: 0.85, blue: 0.55),
                ], speed: 25...80, size: 2...6, lifetime: 1.4...2.4,
                   gravity: -45, spread: 2 * .pi, upwardBias: -20, fadePower: 1.2)
            }
        }
    }

    struct Config {
        let count: Int
        let colors: [Color]
        let speed: ClosedRange<Double>
        let size: ClosedRange<Double>
        let lifetime: ClosedRange<Double>
        let gravity: Double        // pt/s² (negative = floats up)
        let spread: Double         // radians around straight up
        let upwardBias: Double     // initial vertical velocity offset
        let fadePower: Double
    }

    private struct Particle {
        let birth: Date
        let lifetime: Double
        let velocity: CGVector
        let size: Double
        let color: Color
    }

    let preset: Preset
    let trigger: Int
    /// Burst origin in unit coordinates of the overlay (0…1).
    var origin: UnitPoint = .init(x: 0.5, y: 0.55)

    @State private var particles: [Particle] = []

    var body: some View {
        TimelineView(.animation(paused: particles.isEmpty)) { timeline in
            Canvas { context, canvasSize in
                let now = timeline.date
                let start = CGPoint(x: canvasSize.width * origin.x,
                                    y: canvasSize.height * origin.y)
                let config = preset.config
                for p in particles {
                    let age = now.timeIntervalSince(p.birth)
                    guard age >= 0, age < p.lifetime else { continue }
                    let t = age / p.lifetime
                    let x = start.x + p.velocity.dx * age
                    let y = start.y + p.velocity.dy * age + 0.5 * config.gravity * age * age
                    let alpha = pow(1 - t, config.fadePower)
                    let rect = CGRect(x: x - p.size / 2, y: y - p.size / 2,
                                      width: p.size, height: p.size)
                    context.opacity = alpha
                    context.fill(Ellipse().path(in: rect), with: .color(p.color))
                }
            }
        }
        .allowsHitTesting(false)
        .onChange(of: trigger) { _, _ in burst() }
    }

    private func burst() {
        let config = preset.config
        let now = Date()
        var fresh: [Particle] = []
        for _ in 0..<config.count {
            let angle = -Double.pi / 2 + Double.random(in: -config.spread / 2 ... config.spread / 2)
            let speed = Double.random(in: config.speed)
            fresh.append(Particle(
                birth: now,
                lifetime: Double.random(in: config.lifetime),
                velocity: CGVector(dx: cos(angle) * speed,
                                   dy: sin(angle) * speed + config.upwardBias),
                size: Double.random(in: config.size),
                color: config.colors.randomElement() ?? .white))
        }
        // Keep at most the latest two bursts' worth of particles.
        particles = Array((particles + fresh).suffix(config.count * 2))
        // Clear once everything has died so TimelineView can pause.
        let maxLife = config.lifetime.upperBound
        DispatchQueue.main.asyncAfter(deadline: .now() + maxLife + 0.1) {
            particles.removeAll { Date().timeIntervalSince($0.birth) >= $0.lifetime }
        }
    }
}
