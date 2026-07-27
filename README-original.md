# CHELIUS — Discover with Chelius

An iOS **augmented-reality experience** that lets visitors walk in the footsteps of
the geologist **Karl Chelius** (1857–1906, staged artistically in the year 1888)
through the **Felsenmeer** in the Odenwald — part of the UNESCO Global Geopark
Bergstraße-Odenwald. You meet a confused, tool-losing Chelius in AR, help him find
his hammer and magnifying glass, walk to a stone, crack it open, and read the
minerals inside — collecting your finds on a trophy wall along the way.

- **Course:** AVRD, Elective **P4**, Hochschule Darmstadt, Summer Semester 2026
- **Team:** Johannes Jaissle · Priansh Jangley
- **Final submission:** 2026-07-22
- **Stack:** SwiftUI · ARKit · RealityKit (AR) · SceneKit (3D icons), iOS 17+, iPhone target

## Repository map

| Path | What lives here |
|------|-----------------|
| [`ios/`](ios/) | **The app.** Xcode project `CHELIUS.xcodeproj` (SwiftUI). See [`ios/CLAUDE.md`](ios/CLAUDE.md) for the architecture overview, experience flow, and key files. |
| [`shared/`](shared/) | Shared content the app/tests read: dialogue lines, examination cards, markers, tools (JSON) + assets. |
| [`brand/`](brand/) | Brand tokens and visual identity source. |
| [`docs/dokumentation/`](docs/dokumentation/) | The written project **documentation** (chapters 00–08: summary, problem, research, design-thinking, SDGs, technical, project management, outlook). |
| [`docs/praesentation/`](docs/praesentation/) | **Presentations** — slide decks, Gantt chart, trailer storyboard. |
| [`docs/adr/`](docs/adr/) | Architecture Decision Records. |
| [`docs/review/`](docs/review/) | Review material (recorded voice-line takes, notes). |
| [`docs/device-test-r4-backlog.md`](docs/device-test-r4-backlog.md) | Live, prioritised polish backlog from on-device testing. |
| [`research/`](research/) | Background research and sources. |
| `OUTPUT/`, `.ai/` | Local working output (git-ignored). |

## Build & run the app

The app is a standard Xcode project — no package manager needed.

```bash
open ios/CHELIUS.xcodeproj      # then Run (⌘R) on an iPhone (iOS 17+)
```

AR features (Chelius avatar, tool finding, hammer swing, magnifying glass) require a
**physical device with a camera** — they cannot be exercised in the Simulator. The
2D flow (cover, studio intro, permissions, geopark warning, notebook) does render in
the Simulator. A developer shortcut jumps straight to any screen:

```bash
SIMCTL_CHILD_DEV_SCREEN=notebook xcrun simctl launch booted ai.zebra.chelius
```

(Screen keys are defined in `AppCoordinator.devStartScreen`.)

## Experience flow

```
Cover → Studio Intro (developed together with) → Permissions → Geopark Warning
→ Meet Chelius (AR) → Find Hammer (AR) → Find Magnifying Glass (AR)
→ Map → Walk to the Stone → Crack it open + examine crystals (AR)
→ Belonging / Outro · Field Notebook (journey · stone collection · notes) throughout
```

## Remote

HdA GitLab: `code.fbi.h-da.de/avrd/2026sose/avrd-p4/2026-ss-avrd-p-4-group-07`
