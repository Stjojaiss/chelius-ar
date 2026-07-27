# Overnight Autonomous Work Plan (Claude)

Set up 2026-07-06, ~02:00, at Johannes's request: keep developing the app and
prepare full project content overnight while he sleeps. Content-heavy writing is
delegated to **Sonnet** subagents; the app screenshot-loop is run inline.
Everything is **committed and pushed** after each step. Written material is a
**draft for Johannes to review** — existing graded chapters are improved, not
silently replaced.

## Workstreams

### A · App polish (simulator-verifiable, inline)
Screenshot → self-critique → fix → rebuild sim → verify → commit → push.
Targets: onboarding restyle, Notebook pages darker/in-world, Map/Walking
alignment, button-label lengths, screen-transition fades, general readability.
AR flows + the Chelius avatar are **not** simulator-testable (camera) — logic
tweaks only, flagged for on-device verification. Meshy USDZ clips are the
accepted avatar source; the task there is correct ordering, not re-rigging.

### B · Documentation (Sonnet agents → drafts under `docs/dokumentation/`)
Review the existing chapters 00–08, do web research to strengthen them
(Karl Chelius, Felsenmeer geology, melaquartz diorite, UNESCO Geopark
Bergstraße-Odenwald, AR-in-education, the mapped SDGs 4/11/15), and expand /
tighten each with cited facts. Drafts land as clearly-marked proposals.

### C · Presentation slides (Sonnet → `docs/praesentation/`)
Improve the deck: a clean final presentation structure (problem → concept →
design process → tech → SDGs → outlook), consistent with the app's brand.

### D · Trailer storyboard (Sonnet → `docs/praesentation/trailer-storyboard.md`)
Expand into a shot-by-shot storyboard matching the real app flow (cover →
studio intro → meeting Chelius → tools → stone → crystals → collection).

## Loop mechanics
- Each wakeup: run one App-polish iteration inline + spawn Sonnet agent(s) for
  B/C/D on **non-overlapping files** (no git races); agents write files but do
  not commit — the orchestrator commits + pushes.
- Update `docs/device-test-r4-backlog.md` as app items complete.
- Then schedule the next wakeup. Keep a concise running summary for Johannes.

## For Johannes when back
- Verify on device: Chelius meeting animation order; the "Study in AR" field
  table (what happens on tap?).
- Review the drafted docs/slides/storyboard and mark what to keep.
