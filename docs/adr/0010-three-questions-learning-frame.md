# ADR 0010 — "Three Questions Every Stone Answers" Learning Frame

**Status** Proposed
**Date** 2026-06-16
**Relates to** `docs/02-concept.md` (learning model) and the curiosity-transfer goal in ADR 0002.

## Context

The project's stated success metric is curiosity transfer — the walker leaves wanting to read more, ideally searching "Carl Chelius" or "Felsenmeer Lautertal" after the outro. Curiosity transfer was a goal but not an explicit teaching structure, so per-spot content risked being inconsistent and the payoff diffuse. A simple, repeatable frame is needed so each specimen teaches the same kind of thing and the final "wow" lands.

## Decision

Adopt an explicit learning frame: **every stone answers three questions.**

1. **Earth** — how did I form, and how long did it take? (e.g. large visible crystals = slow cooling deep underground = frozen deep time.)
2. **People** — what have humans done with me? (e.g. the Felsenmeer as a Roman quarry; building and tool stone.)
3. **Family** — what am I, and what is my kin? (classification — igneous/plutonic — so the walker can recognise relatives of this stone anywhere.)

The experience ends on the open question: *"and what might the next stone tell you?"*

Paired with this, adopt the **anti-vandalism steward ethic** as taught content, not just a warning: the walker only ever works a **virtual** AR stone; the app teaches study-loose-samples / leave-no-trace; at the real Felsenmeer the phone goes away and the walker **observes only**.

## Consequences

- Diary fragments, specimen captions, and the notebook are organised around the three questions; this gives `shared/diary-entries.json` and the per-spot context a consistent shape.
- The learning frame and the steward ethic become explicit chapters in the technical report and a beat in the slide narrative (supports SDG 4, 11, 15).
- All three answers per stone must trace to verified sources in `research/` (no unsourced geology — `AGENTS.md §8`).

## Alternatives considered

**Pure exposure (no explicit frame).** Rejected — payoff is inconsistent and hard to assess.

**Facts-only labels.** Rejected — delivers information without the transferable way-of-seeing that the curiosity-transfer goal depends on.
