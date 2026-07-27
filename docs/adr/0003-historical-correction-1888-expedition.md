# ADR 0003 — Historical Correction: The Expedition Year

**Status** Accepted
**Date** 2026-05-08
**Supersedes** the *1872* expedition framing in `docs/02-concept.md`, `shared/artifacts.json`, `shared/diary-entries.json`, and the project memory.

## Context

The CHELIUS concept, as locked in M1 and refined in ADR 0002, was anchored to a *July 1872 Odenwald expedition by Carl Chelius*. The research dossiers compiled at the start of M5 — `research/chelius-sources/CARL-CHELIUS-DOSSIER.md` and adjacent files — establish that the historical Karl Chelius lived from **9 April 1857 to 5 January 1906**. In 1872 he was a fourteen-year-old schoolboy. He matriculated at Gießen in 1877, completed his doctorate in 1882, and entered the Großherzoglich Hessisches Geologisches Landesamt at Darmstadt as an assistant to Richard Lepsius only in 1888.

A 1872 expedition led by Chelius is therefore historically impossible. The error is structural: every dated diary entry, every "discovered" timestamp in `shared/artifacts.json`, and every exposition surface in the application carries it forward. The error must be corrected before M5 demo rehearsal and before any external review.

## Decision

The in-app expedition is moved to **summer 1888**, Chelius' first field season as a Darmstadt assistant under Lepsius. The diary-entry dates shift accordingly. The narrative gains, rather than loses, from the change.

In 1888 Chelius is thirty-one, freshly doctored, and at the start of the institutional career that will produce his *Geologischer Führer durch den Odenwald* (Stuttgart, Hobbing & Büchle, 1905) and the *Erläuterungen* to several sheets of the geological map of Hessen. The walker now retraces the first season of a field geologist whose later authority on the Odenwald is documented. The biographical arc — apprentice to authority, first season to canonical guide — is stronger than the original frame.

The four-spot and master architecture defined in ADR 0002 is preserved. The geological specimens, the belonging objects, the prized stone at Felsenmeer Lautertal, and the curiosity-outro all survive the year-shift unchanged. Only dates, diary-entry frames, and any onscreen text referencing 1872 are revised.

## Consequences

### Files that must change

`shared/artifacts.json` — the `discovered` field on every entry shifts from `1872-07-XX` to `1888-07-XX`. The exact day-numbers are chosen to fit the documented Brensbach-area mapping campaign window (mid-July).

`shared/diary-entries.json` — entry dates shift. Entry headers and bodies are rewritten to remove any 1872-specific reference. Stand-in German passages flagged in `research/chelius-sources/NARRATIVE-ANCHORS.md` remain as placeholders until real Chelius quotations are pulled from the 1905 *Führer* and the 1890s *Abhandlungen* during defence-day archive work.

`docs/02-concept.md` — the *Premise* paragraph and any explicit date references update from 1872 to 1888.

`planning/milestones.md` — no change required.

`brand/tokens.json` — no change required.

The iOS code does not embed the year as a constant; it reads the date from `shared/artifacts.json`. No code change is required beyond regenerating any cached fixture data and re-running tests.

### Tonal note

Chelius died by suicide in Darmstadt in January 1906. The application does not address this fact, but the closing-diary voice-over and the curiosity-outro should be written with the awareness that the historical figure's life ended early. The brief register of his published prose — sober, descriptive, institutional — is the right register for the application's voice.

### Defence-day priorities

Real Chelius passages are to be sourced in priority order from:

1. *Geologischer Führer durch den Odenwald*, Stuttgart 1905, holdings at HEIDI Heidelberg, GeoLeo, ULB Darmstadt.
2. *Erläuterungen zur Geologischen Karte von Hessen 1:25,000*, sheet **6219 Brensbach** (1897) and sheet **6117 Darmstadt** (1891).
3. *Abhandlungen der Großherzoglich Hessischen Geologischen Landesanstalt zu Darmstadt*, 1880s–1900s monograph series.

Until those passages are pulled, every diary surface in the application carries a discreet footer: *Quellen werden vor Veröffentlichung verifiziert*.

## Alternatives considered

**Keep 1872 and treat the protagonist as fictional.** Rejected. The application's name and brand are *CHELIUS*; the historical figure is the anchor. A fictional protagonist with Chelius only as off-stage authority weakens the narrative without simplifying production.

**Move to 1895–1897 (the Brensbach campaign window).** Accepted as an equally defensible alternative; deferred. The 1888 first-season frame is preferred because it lets the walker retrace a *beginning*, which mirrors the application's role as a beginning — a vertical slice, not a finished product.
