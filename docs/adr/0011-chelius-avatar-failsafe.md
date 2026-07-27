# ADR 0011 — Chelius 3D Avatar as Failsafe on Trail

**Status** Accepted
**Date** 2026-06-18
**Amends** ADR 0008 (Carl Bookend Presence) — extends Carl's appearance to include
an in-trail failsafe role in addition to the 2D-ink bookends.

---

## Context

ADR 0008 locked Carl Chelius as a 2D ink illustration at intro and outro only, never
as a real-time 3D character on the trail. The reasons given were cost, uncanny-valley
risk, and material-register conflict.

The new distance-based spot structure (3 Spots + Master, no GPS geofence) means the
user has to actively search for each Belonging within a ~5 m trigger radius after
arriving in the ~15 m approach zone. If the user stalls — circles the spot without
finding the Belonging — there is no escalation path beyond the passive breadcrumb trail
(compass-needle gleam, footprint decals). A text-ribbon failsafe ("tap here") would
break the diegetic register. An audio cue alone is too subtle outdoors.

The team decided: **Chelius himself briefly appears in AR worldspace** when the user has
been in the trigger radius for too long without finding the Belonging. He visibly searches
or crouches near the item, giving away its location through action — not through UI.

This is narratively consistent: he was there moments ago. The walker arrives and catches
him in the act of leaving. Once the Belonging is picked up (or a short animation completes),
he disappears again.

---

## Decision

**Chelius appears as a low-poly stylised 3D figure in AR worldspace as a time-based
failsafe on the trail.** Specifically:

- **Trigger:** user has been inside the 5 m radius for **≥ 60 s** without picking up the
  Belonging.
- **Appearance:** a silhouette-first reveal (brass/ink-shaded, non-photoreal) — Chelius
  crouches or gestures toward the Belonging location, then fades after ~6 s or on pick-up.
- **Once only per spot** — does not repeat if the user ignores him.
- **Second failsafe at 90 s:** if still not found, a subtle parchment-ribbon appears with
  a one-line directive (existing v2 mechanic). The avatar is the first escalation; the
  ribbon is the last resort.
- **Style constraint:** non-photoreal, ink/brass-tinted, silhouette-readable at outdoor
  brightness. Must not look like a game NPC or tourist mascot. Think: the ghost of a
  field geologist, not a tour guide. Material register stays within the 4-material rule
  (brass edge, parchment tint — no white glow, no neon).

**ADR 0008 is NOT superseded** — the bookend 2D ink illustrations remain as-is. This ADR
adds one new context: in-trail failsafe only. Carl still never speaks on the trail,
never points with a UI arrow, and never breaks the follow-him frame.

---

## Consequences

### Assets
- One rigged low-poly Chelius figure (USDZ), ~3–5 animations: crouch-search, gesture-
  toward, fade-in/out. Brass/ink shader applied in Reality Composer Pro.
- Lives in `shared/assets/3d/usdz/chelius-avatar-failsafe.usdz`.
- Animation controller in `ios/CHELIUS/Services/FailsafeAvatarController.swift`.

### Code
- `FailsafeAvatarController` observes dwell-time on each spot; fires after 60 s.
- Same spot-timer already used for the 90 s parchment-ribbon — avatar slot inserts
  at 60 s, ribbon at 90 s.
- Avatar must anchor to a fixed world-position near the Belonging spawn point
  (not screen-space).

### Narrative
- Carl remains silent on the trail — no new VO lines for the failsafe.
- His action (crouching near the object) is the only communication.
- He disappears before the walker can "follow" him further — one bend ahead, always.

### Risk
- **Asset cost:** one rigged character is non-trivial. Priansh owns 3D; timeline must
  be confirmed. If the rig is not ready for M7, the 60 s slot falls through to the
  existing 90 s parchment-ribbon (graceful degradation — no code change needed).
- **Uncanny valley:** mitigated by non-photoreal shader and silhouette-first reveal.
  Do not use a scanned face or photorealistic texture.

---

## Alternatives considered

**Text-ribbon at 30 s ("Das Notizbuch liegt hinter dem Stein").**
Rejected — breaks diegetic register, reads as a UI tutorial, not as a trail.

**Audio fragment escalation only (louder / clearer voice).**
Rejected — unreliable outdoors; does not give spatial information.

**Compass-needle pulse toward Belonging.**
Already in the passive breadcrumb layer. Not enough for a full stall.
