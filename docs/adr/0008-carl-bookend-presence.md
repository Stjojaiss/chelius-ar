# ADR 0008 — Carl Bookend Presence

**Status** Proposed
**Date** 2026-06-16
**Refines** ADR 0002 §1 (Narrative Frame) by defining when, and in what form, Carl Chelius appears as a figure.

## Context

The locked frame is *"In Chelius' Fußstapfen"* (follow him): on the trail the walker traces a geologist who is always one bend ahead and never on screen. Planning raised that the experience lacks a human opening and closing — a face to meet and to thank. A full real-time 3D avatar of Carl was considered and rejected on three grounds: it is the most expensive and time-risky asset for a two-person team before the deadline, it invites the uncanny valley, and a photoreal human fights the ink/parchment material register locked in `docs/05-brand-guidelines.md`.

## Decision

Carl appears **only at the bookends — intro and outro — as a 2D ink/painterly illustration** (still art plus voice-over), never as a real-time 3D character. On the trail he remains unseen; the follow-him discipline is unchanged. The illustration uses the Pinyon/parchment register so Carl reads as a figure stepping out of his own diary, not as a game mascot (see `AGENTS.md §8`).

## Consequences

### Assets
- Two to four 2D ink portraits of Carl (intro greeting, outro thanks/curiosity hook) in `shared/assets/images/`, plus the existing voice-over lines. No rig, no animation, no USDZ human.
- Reuses the existing `IntroCutsceneView` and `OutroView`; no new screen architecture.

### Narrative
- The bookends supply warmth and a clear beginning/end without breaking the unseen-on-trail rule.
- Carl's lines stay terse and source-grounded (never imply quotes he did not write — `AGENTS.md §8`).

## Alternatives considered

**Full real-time 3D hybrid avatar (form-real, ink-shaded).** Rejected for this cycle — cost, uncanny-valley risk, and material-register conflict. May be revisited post-submission.

**Fully unseen (no figure at all).** Rejected — loses the human meeting/closing that makes the curiosity hook land.
