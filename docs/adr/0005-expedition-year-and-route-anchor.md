# ADR 0005 — Expedition Year and Route Anchor

**Status** Accepted
**Date** 2026-05-09
**Supersedes** the *summer 1888 first-season* frame established in ADR 0003 and the corresponding paragraphs in `docs/02-concept.md`.

## Context

ADR 0003 fixed the in-app expedition year at **summer 1888**, on the reasoning that this was Chelius's first independent field season as a Darmstadt assistant under Richard Lepsius. That date was chosen as defensible-but-not-verbatim: no period source places Chelius on a specific 1888 traverse of the eastern Bergsträßer Odenwald. The 1888 frame was selected for narrative cleanliness — a *first season* mirroring the application's status as a *first vertical slice* — rather than for archival attestation.

Wave-2 deep research (`research/chelius-deep/02-surviving-writings.md` and `research/chelius-deep/04-wahnschaffe-register-samples.md`) surfaces a verbatim period source that anchors a different, sharper date. Wahnschaffe's *Abhandlungen der Großherzoglich Hessischen Geologischen Landesanstalt zu Darmstadt*, Bd. III Heft 4 (1899), p. 4, places Chelius on the following named traverse:

> Als die geologische Aufnahme des krystallinen Gebietes im vorderen Odenwalde durch Prof. Chelius soweit gefördert war, daß die geologische Detailbearbeitung stattfinden konnte, wurde zunächst im Sommer 1895 der Teil von der Bergstraße zwischen Zwingenberg und Heppenheim über den Felsberg und Knodener-Kopf bis nach Neunkirchen und Lindenfels agronomisch im Detail bearbeitet.

The route is named, the season is named, the lead geologist is named, and the work of the season is named. The same passage frames the survey as collaborative — "*die Bodenproben fast überall von dem kartierenden Geologen mit dem Verfasser aufgenommen*" — meaning the kartierende Geologe Chelius walked this line jointly with the agronomic surveyor Wahnschaffe.

A second wave-2 finding compounds the case. By summer 1895 Chelius had already published, in 1892, the petrographic naming paper for **Beerbachit** — a fine-grained gneissic-aplitic dyke rock from the Bachgrund near Beerbach in the northern Frankenstein complex. Wahnschaffe's 1899 monograph cites the term verbatim in the same volume that records the 1895 traverse. Walking with Chelius in summer 1895 therefore means walking with the man who, three years earlier, gave the Frankenstein-complex one of its named rock-types.

## Decision

The in-app expedition is moved to **summer 1895**, and the protagonist's traverse is anchored to the verbatim Wahnschaffe-1899 route: *Bergstraße — Zwingenberg — Heppenheim — Felsberg — Knodener-Kopf — Neunkirchen — Lindenfels.* The on-trail dates in the diary entries shift from `1888-07-XX` to `1895-07-XX`. The signature inscription Chelius leaves at Spot 2 (`C.Ch. 18.VII.95`) reflects the same shift.

The framing change is more substantial than the date alone. In 1888 Chelius was a thirty-one-year-old assistant beginning a career; in 1895 he is thirty-eight, the *kartierende Geologe* operationally leading the eastern crystalline survey, three years past the publication of his Beerbachit paper, and walking the Frankenstein complex toward an outcrop he himself named. The walker who follows him is following a man at the height of a defined institutional task.

The four-spot-plus-master architecture defined in ADR 0002 and refined in the storyline-v2 redesign is preserved unchanged. The geological materials — Buntsandstein, Hornblendegranit, Permo-Carboniferous fern-bearing siltstone, Beerbachit (master) — sit on the same Bergsträßer-eastern-Odenwald spine the 1895 traverse covers.

## Consequences

### Data layer

`shared/artifacts.json` — every `discovered` field shifts from `1888-07-XX` to `1895-07-XX`. The day-numbers cluster within mid-to-late July to fit a plausible week of the *Sommer 1895* campaign. The schema is unchanged.

`shared/diary-entries.json` — entry headers shift to 1895. Dry-mineralogical-register stand-ins remain flagged `is_stand_in: true` until the Wahnschaffe-pattern rewrite (separate sub-task tracked in milestone M5.5) replaces the lyrical wave-1 stand-ins. The 1895 frame removes any need to soften "*Lepsius*" mentions — by 1895 Chelius is operationally autonomous; the Lepsius reference is institutional, not deferential.

`shared/locations.geojson` — coordinates do not change. The Mensa h_da plaza demo offsets remain. A future Geopark deployment would bind the four spawn points to the named-route landmarks (Felsberg block, Knodener-Kopf outcrop, Lindenfels-area Permo-Carboniferous, Beerbach-Bachgrund master).

### Code layer

The application reads the year from `shared/artifacts.json`; no Swift constant carries the year. No code change is required beyond regenerating fixtures.

### Asset layer

The signature normal-map texture on the Spot 2 granite block updates from `C.Ch. 18.VII.88` to `C.Ch. 18.VII.95`. The audio-fragment voice-over text remains date-agnostic. No other asset changes are required.

### Defence-day implications

The 1895 anchor strengthens the academic defence in three ways. First, the date is verbatim-attested, not inferred — every reviewer can open the Internet Archive djvu OCR of Wahnschaffe 1899 and read the sentence. Second, the route is a real route, named by a third-party period source, not a constructed reconstruction. Third, by summer 1895 Chelius's Beerbachit paper is three years in print, which legitimises the master-find anchor to the named rock-type (see ADR 0007 for the breadcrumb-vocabulary lock). The chain *named the rock 1892 → walked the line 1895 → in print as Wahnschaffe-attested 1899* is fully sourced.

The 1888 first-season framing remains documented under `docs/historical/02-concept-v1.md` and in ADR 0003. The defence-day narrative can show the iteration: a clean *first-season* placeholder replaced by a verbatim-sourced *operational-lead* anchor as soon as the deep research surfaced it.

## Alternatives considered

**Keep 1888 first-season.** Rejected. The 1888 frame was always defensible-but-not-verbatim. A verbatim source now exists for 1895; preferring the inferred date over the attested one is academically indefensible in a heritage application that depends for its register on archival accuracy. The narrative gain of *first season* is real but is outweighed by the documentary loss.

**Use the 1897 Brensbach window.** Rejected. The 1897 *Erläuterungen zu Blatt 6219 Brensbach* is a primary Chelius prose source and a defensible alternative anchor. It was rejected because the Brensbach sheet covers the eastern Bergsträßer-Buntsandstein margin rather than the crystalline-pluton spine that carries the master find, and because the Sommer-1895 traverse is the only date that explicitly names Chelius walking *with* a third party — Wahnschaffe — which underwrites the *follow him* frame of the redesigned interaction. The 1897 anchor is preserved as a fallback for a later, longer-trail Geopark deployment that includes the Buntsandstein-Brensbach corridor.

## Sources

- Wahnschaffe et al., *Abhandlungen der Großherzoglich Hessischen Geologischen Landesanstalt zu Darmstadt*, Bd. III Heft 4 (1899), p. 4. Internet Archive: <https://archive.org/details/abhandlungenderg4119unse>. Verified verbatim via OCR full-text on 2026-05-09 and reproduced in `research/chelius-deep/02-surviving-writings.md` and `research/chelius-deep/04-wahnschaffe-register-samples.md`.
- Luedecke, *Abhandlungen* Bd. IV Heft 1 (1901), p. 4 — institutional acknowledgement that the agronomic survey draws from "*einer von Prof. Chelius verfaßten Übersicht über die geologischen Verhältnisse des Odenwaldes*" printed in Volk 1900. Internet Archive: <https://archive.org/details/bub_gb_ay9SAQAAIAAJ>.
- Wikipedia DE, *Karl Chelius* — biographical chronology (1857–1906); Beerbachit paper noted as 1892. <https://de.wikipedia.org/wiki/Karl_Chelius>.
