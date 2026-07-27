# CHELIUS — Native iOS AR App

An **augmented-reality app** that guides visitors through the Odenwald in the footsteps of geologist **Carl Chelius (1857–1906)**. Point the camera to find stones, crack them open with a hammer mechanic, and reveal hidden crystals — guided by a tracker drone that highlights the search area live.

Built at **Hochschule Darmstadt** (B.A. Augmented and Virtual Reality Design, 4th semester, SoSe 2026) together with the **Geo-Naturpark Bergstraße-Odenwald**, tied to the UN Sustainable Development Goals.

> **Source-only repository — my own code.** This holds the Swift/SwiftUI source, content schema and docs I wrote. Large 3D assets (USDZ models, AI-generated character animations) and Xcode build artifacts are **not included** for size reasons. The full project is not a runnable checkout.

## My role

**Lead developer** on a two-person project — I owned the complete technical implementation. My partner handled sound design and submission coordination.

## Highlights

| Area | What's in here |
|---|---|
| **AR core** | ARKit + RealityKit scene setup, world/plane anchoring, tap-to-place, hammer-strike interaction, crystal reveal |
| **Tracker drone** | Live search-area guidance overlay |
| **App flow** | SwiftUI navigation, onboarding, location-based experience states |
| **Content** | Data-driven artifacts / diary / locations via JSON schema (`shared/`) |
| **AI pipeline** | 3D assets generated and integrated via a Claude Code + local-model workflow (assets excluded here) |

~11,100 lines of Swift across 77 files.

## Tech

Swift · SwiftUI · ARKit · RealityKit · iOS 17.

## Notes

- Extracted source, not a buildable checkout (3D assets & Xcode project artifacts excluded).
- Academic project, 2026.

---

**Johannes Jaißle** · [Portfolio](https://johannes-portfolio-swart.vercel.app) · [github.com/Stjojaiss](https://github.com/Stjojaiss)
