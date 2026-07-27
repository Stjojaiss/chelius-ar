# ADR 0007 — Hint Trail and Breadcrumb Vocabulary

> ⚠️ **SUPERSEDED by ADR 0012 (2026-06-18).** The breadcrumb / hint-trail vocabulary
> (parchment-fold-clue, compass-needle, scratched-mark, etc.) belonged to the "follow him /
> unseen" frame. Carl is now a present 3D guide who points the way directly. Tools are found
> by walking with GPS + proximity vibration. Do NOT implement the breadcrumb vocabulary from
> this ADR. Current flow → `AGENTS.md §4` + ADR 0012.

**Status** Superseded by ADR 0012
**Date** 2026-05-09
**Refines** ADR 0002 §2 (Interaction Grammar) by introducing two new primitive families — *hint-trail* and *breadcrumb-anchor* — and locks the closed vocabulary of objects the protagonist leaves behind on the trail.

## Context

The v1 mechanic was *find four artifacts and a master*, supported by a haptic geiger counter and a mini-map. The walker's relationship to Chelius was thin: he was named in diary entries and on the master beat, but the trail itself bore no traces of his passing. The polish review that produced ADR 0002 surfaced this thinness; the v2 redesign answers it by reframing the experience as *follow him*. The walker is now a tracker. Chelius is one bend ahead. The trail must therefore carry *evidence of his recent passing* — small, period-correct objects and marks that the walker reads and uses to find the next spot.

Wave-2 deep research (`research/chelius-deep/05-breadcrumb-material.md`) catalogues which kinds of artefacts a Lepsius-school field geologist would plausibly have left on a Bergsträßer-Odenwald traverse and which are archaeologically defensible after one hundred and thirty years. Six categories survive the tier-1 / tier-2 / reject screening: discarded specimen with fresh hammer face, reconstructed Sütterlin notebook page, engraved outcrop numeral, brass specimen tag with stamped serial, *Höhenmesser-Säule* at the master beat, and the 1897 *Erläuterungen* pamphlet. The interaction-design-v2 document (`.ai/scratch/2026-05-08-interaction-design-v2.md`) translates a closely overlapping set of six elements into composable SwiftUI primitives.

The synthesizer's task is to lock a single canonical vocabulary that satisfies both the historical-defensibility brief and the interaction-design brief, in a form the implementation can build against without further negotiation.

## Decision

The CHELIUS hint-trail uses **six breadcrumb elements**, no more. New surfaces inherit one of the six rather than invent a seventh.

1. **Parchment-fold-clue** — a small folded square of parchment (~5 cm rendered scale) wedged under a stone or pinned to a rock fold, carrying a handwritten sketch or a grid-reference. Surfaces via `PageUnfold` at one-third scale (`PageUnfold(scale: .small, foleyVolume: 0.4)`). Appears at Spot 1 (under the host block) and Spot 4 (the larger handover variant).
2. **Brass-compass-needle** — a single brass needle on a graduated quarter-arc dial, anchored as a HUD ornament at the lower-right of the AR overlay (56 × 56 pt, 16 pt edge offset). Earned at Spot 1 completion. Re-bears toward the next spot via a single `BrassGleamSweep` (1200 ms) on each arrival event. Persistent for the rest of the session; dims at master beat arrival.
3. **Pencil-sketch-pin** — a small pencil sketch on translucent parchment (the only place parchment is permitted below 100 % opacity) pinned with a brass tack to a parchment edge. Surfaces under a chipped matrix at Spots 2 and 4. The drawing is a Lepsius-circle field-sketch, graphite + iron-gall ink, no colour, and is the structural pointer to the next outcrop.
4. **Footprint-track decal** — a low-opacity hobnailed-leather boot-print pattern (1880s German pattern), placed via `ARRaycastQuery` against the floor mesh, brass-edged at 1 pt at 30 % alpha. Cumulative path-length fade after 8 m. Maximum twelve imprints alive at once. Visible at Beat 0 (approach) and Beat 5 (terminal, at master). Subliminal — never tappable, never highlighted.
5. **Three-stage audio fragment** — a low, sub-bass-filtered Chelius voice-over clip in three intelligibility states across the run: indistinct (Beat 3), almost-clear with one intelligible phrase (Beat 3 trigger-radius entry), fully clear (Beat 6 master voice-over). Same voice across all three states. Pre-cut clips live in `shared/assets/audio/voice-fragments/`.
6. **Scratched rock-mark** — an etched inscription `C.Ch. 18.VII.95` on a granite block at Spot 2, surfaced as a normal-mapped detail and translated by a single `RibbonUnfurl` to the Söhne caption *Carl Chelius, 18. Juli 1895* on tap. The only first-person *signature* in the trail. After Beat 2, the walker knows whom they follow by name.

The six elements compose under three rules. **First**, no more than two hint-trail elements are simultaneously surfaced at a single spot, plus the always-on compass-needle and ambient footprint decals. **Second**, audio fragments do not stack — a second trigger waits for the first to finish. **Third**, no breadcrumb element is glossed by tooltip or microcopy. The walker decodes them by handling them.

In addition to the six in-spot elements, the redesign introduces a **breadcrumb-anchor inventory** — persistent HUD surfaces that survive across spots and accumulate. The inventory has four anchors: the brass compass-needle (above), a *field-bag inventory dot-row* (a parchment strip across the top of the HUD with five 24 × 24 pt slots — four belongings plus the master stone, each filling on earn with a single `BrassGleamSweep`), *map-ink-marks* (graphite annotations the walker draws via 450 ms pinch-and-hold on a parchment-fold-clue, persisted via `@AppStorage`, exported on the share-card), and the auto-fading *footprint decals* (above). The field-bag strip pulls down on tap as a `PageUnfold` carrying earned belongings as a parchment grid; tapping any tile re-shows its diary excerpt.

The breadcrumb-anchor inventory replaces the v1 mini-map for Beats 2 onward. The mini-map is preserved for Beats 0 – 1 only — the walker is still being onboarded into trail-reading — and dissolves into the compass-needle on Beat 1 completion. The full per-element interaction specification, including motion timings, AR anchoring, particle caps, and CoreHaptics events, is in `.ai/scratch/2026-05-08-interaction-design-v2.md` §2 and §3 and is not duplicated here.

## Consequences

### Code layer

A new `Services/BreadcrumbDirector` owns the hint-trail state machine and emits HUD updates to `Views/Components/CompassNeedleHUD`, `Views/Components/FieldBagStripView`, and `Views/Components/MapInkMarksLayer`. A new `Services/AudioFragmentService` schedules the three-stage voice clip with the appropriate low-pass filter on Beat 3. A new `Services/ARGroundDecalRenderer` handles the footprint-track decals with a non-LiDAR fallback to a single ground-anchored entity. A new `Models/Breadcrumb` Codable model is persisted in a new `shared/breadcrumbs.json` data file, sister to `shared/artifacts.json`.

### Asset layer

Each of the four narrative spots and the master beat carries one breadcrumb-clue plus one specimen plus one diary-fragment, replacing the v1 belonging-instrument. Six breadcrumb assets are added (parchment-fold × 2 variants, pencil-sketch-pin × 2 variants, scratched-mark normal-map, audio-fragment WAV stems × 3 intelligibility takes). The footprint decal is one shared texture. The 1897 *Erläuterungen* pamphlet from the wave-2 breadcrumb-material catalogue is held as a defensible *future addition* for the Phase 3 Geopark deployment but is not in the v2 vertical-slice scope.

### Defence-day disclosure

Each breadcrumb in the public-Git documentation carries a one-line provenance note in the form *Reconstructed object, period-method-attestable per Wahnschaffe 1899; not a verified Chelius artefact unless and until [archive request] returns a real one.* This disclosure pattern is identical to the one already used for the diary stand-ins, and it is the safety-rail that lets the application invoke real period objects without claiming verified Chelius provenance.

## Alternatives considered

**Open-ended hint vocabulary.** Rejected. An open vocabulary defers the discipline that makes the trail read as *one walker's traces* rather than as a treasure-hunt prop pile. The closed six-element list constrains future surfaces to compose from the same kit; new elements require an ADR amendment.

**Drop the audio fragment.** Rejected. The three-stage audio arc is the only way the walker hears Chelius's *voice* rather than reads it, and the indistinct → almost-clear → fully-clear progression is the affective spine of the *follow him* frame. The voice arrives at the master beat because the walker has caught up.

**Keep the v1 mini-map throughout.** Rejected. The mini-map collapses the walker's relationship to the trail into a satellite-view affordance and undermines the breadcrumb-anchor inventory. Preserving the mini-map for Beats 0 – 1 only is the trade-off: onboarding clarity without long-tail crutch.

## Sources

- `research/chelius-deep/05-breadcrumb-material.md` — period-defensibility matrix.
- `.ai/scratch/2026-05-08-interaction-design-v2.md` §2 (hint-trail) and §3 (breadcrumb-anchor inventory) — full per-element interaction specification, retained as the implementation reference.
- `.ai/decisions-raw/2026-05-08-storyline-v2.md` §3 — overlapping vocabulary that this ADR reconciles with the interaction-design brief into a single canonical six-element list.
