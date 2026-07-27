# ADR 0009 — Device-Motion Hammer as the Hero Input

**Status** Accepted — **promoted to PRIMARY for this build by ADR 0012 (2026-06-18).**
Device-motion is now the default mining input for the Mensa demo too, not just the
Felsenmeer final. Tap-rhythm remains the silent accessibility fallback. The
context-split below is retained for historical record.
**Date** 2026-06-16 (promoted 2026-06-18)
**Refines** ADR 0006 (Mining Input Reconciliation) by making the default input context-dependent.

## Context

ADR 0006 set tap-rhythm as the primary mining input and motion-tap as an optional toggle, chosen for the Mensa-Plaza demo: a phone-swinging walker on a public plaza reads as a player, not a reader, and tap is reliable in bright light. Planning wants the *physical* hammer swing to be the signature mechanic — the "you become the geologist" moment — for the Felsenmeer / final direction, where the experience is on a real geology trail, the spectacle concern disappears, and the body-completes-the-gesture reading is the point.

The two positions are not in conflict once the default is made per-context rather than global. ADR 0006 already binds both inputs to the same abstract `stroke-detected` event, so changing which is default is a configuration and UI choice, not a pipeline rebuild.

## Decision

The default mining input is **context-dependent**:
- **Mensa midterm demo:** tap-rhythm remains the default (per ADR 0006 — low spectacle, plaza-reliable).
- **Felsenmeer / final direction:** device-motion (the physical swing) is the hero default; tap-rhythm remains available as a **silent fallback** after repeated undetected strokes (accessibility, never a failure state).

Both paths continue to emit the same `MiningController.didDetectStroke` event; haptics, audio, VFX, and stroke tables are unchanged.

## Consequences

- Default input is selected by build/context, not hard-coded globally; the Settings toggle from ADR 0006 still allows manual override.
- Rehearsal covers both: tap for the plaza demo, motion for the on-site/final pass.
- The technical report's interaction chapter documents the context split and the rationale.

## Alternatives considered

**Motion-tap everywhere, including the plaza.** Rejected — reintroduces the plaza-spectacle and bright-light reliability problems ADR 0006 solved.

**Tap-rhythm everywhere, including the final.** Rejected — forfeits the physical signature that fits the real Felsenmeer and the "become the geologist" learning goal.
