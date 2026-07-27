# ADR 0012 — Carl as a Present 3D Guide (Narrative Pivot)

**Status** Accepted
**Date** 2026-06-18
**Supersedes** the "unseen on trail" element of ADR 0002 §1; supersedes ADR 0008
(2D-ink-bookend-only) and ADR 0011 (3D avatar as failsafe only) as the governing
decision on how Carl appears. Promotes ADR 0009 (device-motion hammer) to primary input.

---

## Context

ADRs 0002 / 0008 / 0011 locked a "follow him" frame: Carl Chelius is **never seen** on
the trail; the walker traces an absent geologist and only meets him as a 2D ink
illustration at the bookends. The tagline *"Wer war der Mann, dem Sie gefolgt sind?"*
depended on that absence.

This frame is poetic but, for an interactive AR vertical slice demoed live on the
Mensa-Plaza, it is dramaturgically weak: an absent character gives no one to talk to,
no clear tutorial voice, and no emotional anchor for a five-minute walk-up demo. The
team decided to pivot to a **present-character, "help the lost geologist"** frame, which
is warmer, more demo-legible, and gives a natural in-world tutorial.

The quality bar is explicit: the app should read as if it had a ~€500k production budget
— a high-fidelity, character-led AR experience, not a poetic scavenger hunt.

---

## Decision

**Carl Chelius is a present, full 3D character in AR worldspace, met at the start and
accompanying the walker as a guide throughout.**

### Opening (in AR, not a 2D cutscene)
- After onboarding, the AR view opens on **Carl seated, in 3D, slightly confused**: he
  has lost his field tools on the route.
- He asks the walker for help. The walker accepts (tap / button).
- Carl shows his **map** and says, in effect: *"We need to get there — I must have dropped
  my tools along the way. Let's walk back."*

### On the trail
- Carl is a recurring presence/guide — he points the way, comments when a tool is found,
  and frames the search for the stone. He is no longer unseen.
- His lines stay source-grounded and never imply quotes he did not write (`AGENTS.md §8`).

### Tools (found by walking, not mined)
1. **Notizbuch** — found first; becomes the persistent hub/menu (see below).
2. **Hammer** — found next; added to the notebook kit.
3. **Lupe** — found next; added to the notebook kit.
- Between tools the phone may sleep; **proximity triggers a vibration / local
  notification** prompting the walker to raise the phone.
- After all three: Carl says *"Now we have everything a geologist always carries — we can
  look for the stone I began to study."*

### The stone (the one specimen — Melaquarzdiorit / Beerbachit)
Examined with all three tools, selected from the notebook:
1. **Hammer** → select from notebook, then **real device-motion swings** (CMMotionManager)
   to strike the stone in AR — intuitive, body-completes-the-gesture.
2. **Pinsel** → finger-swipe on the touchscreen to brush matrix-dust off the fresh break.
3. **Lupe** → **camera zoom** (AVCaptureDevice zoom via the UI) onto the fresh break edge
   to identify the crystal structure.
- The walker then learns what the stone is: composition, how it forms, its societal /
  historical value. The entry is added to the notebook.

### Ending
- Final vision: the experience ends at the **Felsenmeer Lautertal**.
- This submission (Mensa demo): the same structure, compressed into a **small plaza area**.

### The notebook is the only 2D UI layer
- Everything menu-like — progress, collected entries, tool selection, browsing, context
  — lives in the **Notizbuch**, styled as Carl's own field book (parchment, Pinyon Script).
- It can be toggled open/closed at any time after it is found.
- **~90% of the experience is in the AR view**; the notebook is the deliberate 2D
  exception.

---

## Consequences

### Supersedes / amends
- **ADR 0002 §1** — "unseen on trail" is dropped. The trace-an-absent-geologist framing
  is replaced by accompany-and-help.
- **ADR 0008** — Carl is no longer 2D-only. 2D ink art may still be used inside the
  notebook / outro, but the trail presence is 3D.
- **ADR 0011** — the 3D avatar is no longer a 60s stall failsafe; Carl is a primary,
  always-available guide. (A stuck-state hint may still exist, but it is not Carl's only
  role.)
- **ADR 0009** — device-motion hammer is now the **primary** mining input for this build
  too (not just the Felsenmeer final). Tap-rhythm remains the accessibility fallback.

### Tagline
- *"Wer war der Mann, dem Sie gefolgt sind?"* no longer fits a present companion.
  **Open item:** new tagline needed (tracked in `planning/open-questions.md`).

### Assets (Priansh)
- One rigged 3D Carl character (USDZ): seated idle, stand, gesture/point, react-on-find,
  ink/brass-shaded, non-photoreal, silhouette-readable outdoors. Replaces the
  failsafe-only avatar scope of ADR 0011.
- Carl's map object (3D or notebook-2D) for the opening beat.

### Code (Xcode)
- `IntroCutsceneView` (passive 8-line text) → replaced by an **AR opening scene** with
  Carl + accept interaction.
- `MiningView` Phase 1 (tap-zone) → **CMMotionManager** swing detection as primary.
- `MiningView` Phase 3 (scale/opacity loupe) → **AVCaptureDevice camera zoom** on the
  break edge during the ARKit session.
- `NotebookView` elevated from a post-spot-0 sheet to the central, always-toggleable hub
  with tool selection.
- Title/Splash double-render bug fixed (Splash and Onboarding must not both show the
  wordmark twice).

### Risk
- **Background vibration:** iOS blocks haptics when backgrounded. Use a **local
  notification + system sound** on region entry (background `location` mode), not native
  haptics.
- **Camera zoom in ARKit:** `AVCaptureDevice` zoom during an `ARSession` needs explicit
  handling; verify the AR feed and zoom coexist on the target device.
- **Motion hammer false-triggers** while walking — define a deliberate swing threshold so
  ordinary movement does not register strikes.
- **3D Carl is the largest new asset.** If the rig is not ready for M7, the opening
  degrades gracefully to a 2D Carl + voice-over (the old ADR 0008 art) — no code rewrite.

---

## Alternatives considered

**Keep the unseen "follow him" frame.** Rejected — beautiful but gives no tutorial voice,
no emotional anchor, and reads as a quiet scavenger hunt rather than a €500k-tier
character-led AR experience.

**Carl present but 2D-overlay only (not in AR worldspace).** Rejected — breaks the
"~90% in AR" goal and the sense that you are physically with him on the plaza.
