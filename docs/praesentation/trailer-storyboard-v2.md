# CHELIUS — Trailer-Storyboard v2 (erweitert, Shot-für-Shot)

**Länge:** ~80 Sekunden (Zielkorridor 60–90s)
**Format:** 9:16 primär (Beamer/Social), 16:9-Fassung optional per Reframe
**Status-Hinweis:** App-UI-Texte sind seit der Geräte-Testrunde (4. Juli 2026) auf **Englisch** final — dieses Storyboard-Dokument selbst bleibt auf Deutsch (Produktionssprache/Präsentation), Screencaptures zeigen also englische In-App-Texte. Das ist beabsichtigt und deckungsgleich mit `ios/CLAUDE.md`.

Dieses Dokument ist eine **Erweiterung/Alternative** zu `trailer-storyboard.md` (v1) — mit stärkerem Fokus auf: Kino-Opener mit dem 3D-Chelius im Nebel, eigene "Entwickelt mit"-Studio-Card, klarerer Dramaturgie um den *verwirrten* Chelius, der seine Werkzeuge verloren hat, und einer "Trophäenwand"-Szene der Steinsammlung vor dem Abspann. v1 wird nicht verändert.

---

## Ton & Haltung (bevor man dreht/schneidet lesen)

CHELIUS soll sich nicht wie eine Uni-Demo anfühlen, sondern wie der Trailer zu einem kleinen **Story-Adventure-Game**: mysteriös im Einstieg, dann abenteuerlich-verspielt in der Mitte, am Ende warm und bedeutsam. Leitgedanke: **"Geh in den Fußstapfen eines Geologen"** — der Nutzer wird nicht bloß informiert, er wird in eine Rolle geholt (Werkzeuge suchen, dem Weg folgen, den Stein selbst öffnen).

Drei Stimmungs-Phasen, an denen sich Bild, Schnitt-Tempo und Musik orientieren:

1. **Mysteriös** (Cover + Studio-Card + Ersttreffen): Nebel, gedämpftes Licht, langsame Kamera, wenig Schnitt — der Nutzer weiß noch nicht, worauf er sich einlässt.
2. **Abenteuerlich / verspielt** (Werkzeugsuche → Karte → Wanderung → Hammerschlag): Schnitt-Tempo zieht spürbar an, Handkamera/POV, Spielenergie, kleine Erfolgsmomente (Sammel-SFX, Fund-Glow).
3. **Bedeutsam / warm** (Kristalle → Belonging → Sammlung → Titel): Kamera beruhigt sich wieder, Farbtemperatur wärmer, Musik reduziert sich auf ein einfaches, andächtiges Motiv.

Kein Screen sollte länger als nötig stehen — die Jury soll das Gefühl bekommen "das ist ein echtes, spielbares Erlebnis", nicht "das ist eine Slide-Show aus App-Screenshots". Deshalb wechseln reale Felsenmeer-Aufnahmen und App-Screencaptures im Rhythmus von 4–7 Sekunden.

---

## Musik- & Sound-Regie (Gesamtbogen)

Basis: `score-main.m4a` (Ziel-Charakter warmer, leicht mysteriöser D-dorischer Ambient — aktuell laut `ios/CLAUDE.md` noch Platzhalter/stumme 4-KB-Datei, für den Trailer **eigene Musikspur unabhängig vom App-Sound-Design produzieren**, wenn App-Score bis Drehtermin nicht fertig ist).

| Phase | Zeit | Musik | Warum |
|---|---|---|---|
| Cover/Nebel | 0–8s | Tiefer Drone/Pad, fast kein Rhythmus, dazu leiser Wind- und Nebel-Atmo | Mysterium aufbauen, Publikum "einfangen" bevor irgendein Text erklärt |
| Studio-Card | 8s (Teil von Shot 2) | Drone hält, ein einzelner Glocken-/Ping-Akzent beim Erscheinen des Textes | Signalisiert Seriosität/Produktionswert ohne Stimmung zu brechen |
| Ersttreffen Chelius | 8–19s | Leises Piano-/Pad-Motiv setzt ein, synchron zu Chelius' Erscheinen (`chelius-appear`-SFX) | Wendepunkt hörbar machen |
| Werkzeugsuche → Karte | 19–39s | Motiv wird dichter, ab ~30s leichte Percussion-Schicht, Tempo zieht spürbar an | Spielgefühl, Vorfreude auf die Wanderung |
| Wanderung → Hammerschlag | 39–51s | Spannungsaufbau, Musik "hält die Luft an" kurz vor dem Schlag (1–2s fast Stille) | Klassischer Suspense-Cut vor dem Klimax |
| Klimax: Stein bricht → Kristalle | 51–56s | Harter `stone-crack`-Schnitt, sofort gefolgt vom hellen, glockigen `crystal-shimmer`-Akzent, Score-Peak | Emotionaler/akustischer Höhepunkt des Trailers |
| Belonging → Sammlung | 56–69s | Score fällt zurück auf ruhiges, warmes Motiv, sparsam instrumentiert | Bedeutsamkeit, kein Bombast |
| Panorama → Titel | 69–80s | Musik läuft in einen letzten, ausgehaltenen Akkord aus | Ruhiger, würdevoller Abgang |
| Abspann | 80–83s | Stille bis auf sehr leisen Nachklang von `crystal-shimmer` | Letzter Ohrwurm-Moment, dann Ruhe |

**Voiceover:** optional identisch zum in v1 entwickelten Chelius-Skript ("Manche Steine schweigen ihr ganzes Leben…", ~80 Wörter) — bei diesem strafferen 80s-Schnitt entweder gekürzt auf ~40 Wörter verwenden oder ganz weglassen und stattdessen nur mit Text-Overlays + Musik arbeiten (weniger Risiko, da TTS/Sprecher zusätzliche Produktionszeit kostet). Empfehlung: **Kurzfassung**, nur 2 Sätze, platziert über Shot 5–6 (Werkzeugsuche) und Shot 11 (Kristalle).

---

## Shot-für-Shot

### AKT 1 — MYSTERIUM (0:00–0:19)

**Shot 1 — Kino-Cover — 0:00–0:05 (5s)**
- **Bild:** Der 3D-Chelius (Rig aus `Carl Chelius/*.usdz`) freigestellt/gerendert in dichtem Nebel, nur schemenhaft erkennbar, warmes Streiflicht von der Seite — reines Stimmungsbild, kein UI.
- **Kamera:** Sehr langsamer Kran- oder Orbit-Move um die Figur (leichte Rotation), kein harter Schnitt.
- **Realisierung:** Render aus dem 3D-Modell (Blender/Cinema4D-Export der USDZ-Datei oder Higgsfields `generate_3d`/`generate_video` mit Standbild-zu-Video „19th century geologist figure standing in dense fog, cinematic rim light, slow orbit camera, mysterious mood, volumetric mist"). Alternativ: In-App-Screencapture von `cheliusMeeting` kurz vor dem Erscheinen, in Post mit Nebel-Compositing verstärkt.
- **Ton:** Tiefer Drone, Wind, Nebel-Atmo, keine Beats.
- **Text-Overlay:** keiner (Bild trägt den ersten Eindruck).

**Shot 2 — Studio-Card — 0:05–0:08 (3s)**
- **Bild:** Schwarzer/nebliger Hintergrund (Standbild aus Shot 1, leicht unscharf), Text blendet zentriert ein.
- **Kamera:** Statisch.
- **Realisierung:** Reine Grafik-Overlay, kein neues Filmmaterial nötig.
- **Ton:** Drone hält, ein einzelner heller Glocken-Akzent beim Text-Einblenden.
- **Text-Overlay:** **„Entwickelt mit der Hochschule Darmstadt"** darunter kleiner: „im UNESCO Global Geopark Bergstraße-Odenwald".

**Shot 3 — Der stumme Stein — 0:08–0:12 (4s)**
- **Bild:** Realer moosbewachsener Felsblock im Felsenmeer, ruhiges Tageslicht, niemand in der Nähe — der Ort, bevor irgendetwas passiert.
- **Kamera:** Langsamer Push-in, leicht tiefer Winkel.
- **Realisierung:** Vor-Ort-Dreh im Felsenmeer (Stativ/Gimbal, Cinematic-Modus 24fps). Higgsfields-Fallback: `generate_video` „static moss-covered granite boulder in a german forest, overcast diffuse light, slow subtle push-in, documentary realism".
- **Ton:** Wind, entfernte Vogelrufe, Drone verklingt langsam.
- **Text-Overlay:** keiner.

**Shot 4 — Chelius erscheint, verwirrt — 0:12–0:19 (7s)**
- **Bild:** AR-Screencapture aus `CheliusMeetingView` (`DEV_SCREEN=cheliusMeeting`): Chelius materialisiert neben dem Stein (`Wake_Up_and_Look_Up`), schaut sich suchend um, dann Dialogzeile 2 mit `Shrug`-Animation — er wirkt sichtlich ratlos/verwirrt.
- **Kamera:** App-Original-Aufnahme, Telefon leicht schwenkend wie natürlich in der Hand gehalten. Schnitt-Punkt exakt auf den Moment, in dem Chelius' Kopf hochschaut (Wendepunkt-Gefühl wie in v1 Shot 3).
- **Realisierung:** Live-Screen-Recording auf echtem Gerät vor Ort (ARKit läuft nicht im Simulator) — `DEV_SCREEN=cheliusMeeting`.
- **Ton:** `chelius-appear`-SFX beim Materialisieren, danach Piano-/Pad-Einsatz (Musik-Wendepunkt), Dialog-Audio/Untertitel „Oh no… my hammer and my magnifying glass — I must have lost them somewhere among these rocks!"
- **Text-Overlay:** groß, kurz: **„Ein Geologe, der seine Werkzeuge verloren hat."**

---

### AKT 2 — ABENTEUER (0:19–0:51)

**Shot 5 — Hammer finden — 0:19–0:25 (6s)**
- **Bild:** `ARToolFinderView` (Hammer): Nutzerhände schwenken das Telefon suchend über den Waldboden, AR-Glow markiert den Hammer, Sammel-Moment mit Aufleucht-Animation.
- **Kamera:** POV/Über-Schulter der Hände mit Telefon, Schnitt-Tempo zieht hier hörbar an.
- **Realisierung:** Screen-Recording `DEV_SCREEN=arToolFinderHammer` vor Ort, kombiniert mit realer Over-Shoulder-Aufnahme (Splitscreen oder schneller Wechselschnitt).
- **Ton:** `collect`-SFX beim Aufheben, Musik verdichtet sich weiter.
- **Text-Overlay:** „Hilf ihm, seine Werkzeuge wiederzufinden."

**Shot 6 — Lupe finden — 0:25–0:30 (5s)**
- **Bild:** Gleicher Beat wie Shot 5, diesmal die Lupe (`ARToolFinderView` .lupe), kurzer Zitat-Einblendung im UI: „Only under the lens does the rock reveal its true face…" (Chelius-Zitat).
- **Kamera:** Wie Shot 5, etwas näher am Fundobjekt (Detail-Insert).
- **Realisierung:** Screen-Recording `DEV_SCREEN=arToolFinderLupe`.
- **Ton:** `collect`-SFX, Musik-Percussion-Layer setzt hier ein.
- **Text-Overlay:** keiner (Zitat im UI trägt die Zeile).

**Shot 7 — Notizbuch / HUD-Blitzblick — 0:30–0:34 (4s)**
- **Bild:** Kurzer Blick ins `NotebookView` — Journey-Timeline mit den beiden gerade gesammelten Werkzeugen, ToolkitHUD sichtbar am rechten Bildrand.
- **Kamera:** Direkte UI-Aufnahme, leichtes Zoom auf das HUD zuerst, dann Notebook-Öffnen.
- **Realisierung:** Screen-Recording `DEV_SCREEN=notebook`, Studio/Innenraum reicht (kein AR nötig).
- **Ton:** Musik-Continuo, evtl. dezentes Seiten-SFX.
- **Text-Overlay:** „Jede Entdeckung wird festgehalten."

**Shot 8 — Die Karte — 0:34–0:39 (5s)**
- **Bild:** `MapReveal`-Screen — illustrierte Karte zeigt den Weg zum Stein, Chelius kommentiert kurz.
- **Kamera:** UI-Screen, sanfter Pan über die Illustration.
- **Realisierung:** Screen-Recording `DEV_SCREEN=mapReveal`, Studio ausreichend.
- **Ton:** Musik dichter, Percussion trägt jetzt durchgängig.
- **Text-Overlay:** „Folge der Karte zum Melaquarzdiorit."

**Shot 9 — Die Wanderung — 0:39–0:45 (6s)**
- **Bild:** `WalkingToStone` — Nutzer läuft real durchs Felsenmeer, GPS-Navigations-Overlay im Vordergrund sichtbar, echte Umgebung: Felsblöcke, Sonnenflecken, Wald.
- **Kamera:** Seitlicher Tracking-Shot oder rückwärts gehende Steadicam-Aufnahme, zeigt Person + Landschaft + verschwommenes Phone-UI im Vordergrund.
- **Realisierung:** Vor-Ort-Dreh (zweite Person mit Gimbal), parallel Screen-Recording `DEV_SCREEN=walkingToStone` für Splitscreen-Insert. Higgsfields-Fallback: `generate_video` „person walking through a mossy boulder forest holding a smartphone with a navigation AR overlay, tracking shot, golden hour light, adventurous mood".
- **Ton:** Schritte auf Fels, Wald-Atmo, Musik weiter im Aufbau.
- **Text-Overlay:** keiner (Bild trägt die Szene).

**Shot 10 — Der Hammerschlag — 0:45–0:51 (6s)**
- **Bild:** `HammerMinigameView` — Nutzer schwingt das Handy wie einen Hammer, AR zeigt den Stein, erste Risse erscheinen, Spannung baut sich zu.
- **Kamera:** Kombination Screen-Recording (AR-View) + reale Over-Shoulder-Aufnahme der Schwungbewegung, Schnitt-Tempo am höchsten Punkt des Trailers.
- **Realisierung:** Screen-Recording `DEV_SCREEN=hammerMinigame` vor Ort am echten Melaquarzdiorit-Stein, plus reale Armbewegung.
- **Ton:** Musik hält kurz die Luft an (1–2s fast Stille) direkt vor dem Treffer — klassischer Suspense-Beat.
- **Text-Overlay:** keiner.

---

### KLIMAX (0:51–0:56)

**Shot 11 — Stein bricht, Kristalle — 0:51–0:56 (5s)**
- **Bild:** Der Stein bricht auf (`stone-crack`-Effekt), sofortiger Übergang in die Lupe-Phase: Kristalle glitzern im Inneren, digitaler Zoom (`scaleEffect` auf die AR-View) fährt nah heran.
- **Kamera:** Harter Schnitt Hammer-Treffer → Zoom/Push-in auf die Kristalle, kurzer Slow-Motion-Frame beim Aufleuchten.
- **Realisierung:** Screen-Recording `DEV_SCREEN=hammerMinigame` (Lupe-Phase). Higgsfields-Ergänzung, falls In-App-Rendering zu klein/unscharf: `generate_video` „macro shot of a cracked rock revealing sparkling crystal inclusions, light catching the facets, magical realism, slow motion accent". Optional: echte Steinprobe mit Kristallen als Macro-Cutaway (iPhone-Makromodus).
- **Ton:** `crystal-shimmer`-SFX (Klimax-Akzent, hell/glockig), Musik-Score erreicht hier den Peak.
- **Text-Overlay:** groß, kurz: **„Was Jahrmillionen verborgen war."**

---

### AKT 3 — BEDEUTUNG & TROPHÄEN (0:56–1:15)

**Shot 12 — Chelius' Dank / Belonging — 0:56–1:02 (6s)**
- **Bild:** `BelongingCardView` — emotionaler Abschluss, Nutzer hält sein „Zertifikat"/seine Entdeckungskarte in der Hand (Screen + reale Hand mit Telefon kombiniert).
- **Kamera:** UI-Screen-Aufnahme, dann Cutaway auf eine zufrieden lächelnde Person, die das Telefon betrachtet.
- **Realisierung:** Screen-Recording `DEV_SCREEN=belonging` + echte Reaktionsaufnahme einer Testperson vor Ort. **Hinweis:** BelongingCard-Texte sind laut `ios/CLAUDE.md` noch Platzhalter — vor dem Dreh mit finalen Inhalten befüllen (TODO #4), sonst wirkt der Screen im Trailer unfertig.
- **Ton:** Musik fällt zurück auf ruhiges, warmes Motiv.
- **Text-Overlay:** „Du gehörst jetzt zu seiner Geschichte."

**Shot 13 — Die Trophäenwand — 1:02–1:09 (7s)**
- **Bild:** `Gallery`/`OutroView` — die wachsende Sammlung aus Werkzeugen, Steinproben und Kristallen wird wie eine kleine Trophäenwand/Vitrine präsentiert; Kamera wandert langsam über mehrere gesammelte Objekte.
- **Kamera:** Sanfter horizontaler Pan über die UI-Sammlung, evtl. kurze Zoom-Stopps auf einzelne Objekte (wie beim Durchblättern einer Trophäensammlung).
- **Realisierung:** Screen-Recording `DEV_SCREEN=gallery` bzw. `outro`, Studio ausreichend. **Hinweis:** laut TODO-Liste ist ein edukativer Eintrag zum gefundenen Stein in der Gallery noch offen (TODO #8) — falls bis zum Dreh nicht fertig, Szene knapper halten oder mit vorhandenem Placeholder-Content arbeiten.
- **Ton:** Musik ruhig, fast andächtig, ein letzter dezenter `crystal-shimmer`-Nachklang beim Objekt-Wechsel.
- **Text-Overlay:** „Jeder Fund erzählt eine Geschichte."

**Shot 14 — Panorama Felsenmeer — 1:09–1:15 (6s)**
- **Bild:** Weiter Panoramablick über das echte Felsenmeer bei goldenem Licht — derselbe Stein wie in Shot 3 liegt still da, jetzt weiß der Betrachter, was in ihm steckt.
- **Kamera:** Langsamer Drohnen- oder Handheld-Weitwinkel-Pan über die Steinlandschaft.
- **Realisierung:** Vor-Ort-Dreh, Weitwinkel-Objektiv, Gimbal-Pan, goldene Stunde einplanen. Higgsfields-Fallback: `generate_video` „aerial drone shot slowly panning over a mystical boulder field forest at golden hour, cinematic, serene".
- **Ton:** Score läuft in den letzten ausgehaltenen Akkord, Naturambiente wieder hörbar.
- **Text-Overlay:** keiner (Bild wirkt allein).

---

### SCHLUSS (1:15–1:23)

**Shot 15 — Titel-Card — 1:15–1:20 (5s)**
- **Bild:** Dunkler/unscharfer Felsenmeer-Hintergrund, App-Logo/Titel „CHELIUS" erscheint zentriert, sanft eingeblendet.
- **Kamera:** Statisch.
- **Realisierung:** Standbild aus dem Felsenmeer-Dreh als Hintergrund, Titel in Post. Higgsfields-Fallback für Hintergrund: `generate_image` „dark blurred forest boulder background, cinematic bokeh".
- **Ton:** Letzter Musik-Akkord verklingt.
- **Text-Overlay:** **„CHELIUS"** (groß), darunter **„Geh in seinen Fußstapfen."**

**Shot 16 — Abspann — 1:20–1:23 (3s)**
- **Bild:** Reiner Text auf dunklem/neutralem Hintergrund.
- **Kamera:** Statisch.
- **Realisierung:** Grafik-Overlay, kein neues Filmmaterial.
- **Ton:** Sehr leiser `crystal-shimmer`-Nachklang, dann Stille.
- **Text-Overlay (Closing Card, punchy):** **„CHELIUS — Manche Steine warten hundert Jahre darauf, gehört zu werden."** darunter klein: „Ein P4-Projekt im UNESCO Global Geopark Bergstraße-Odenwald · Hochschule Darmstadt".

---

## Shot-Übersicht (Kurzreferenz)

| # | Zeit | Dauer | Akt | Quelle primär |
|---|---|---|---|---|
| 1 | 0:00–0:05 | 5s | Mysterium | 3D-Chelius-Render/Nebel |
| 2 | 0:05–0:08 | 3s | Mysterium | Grafik-Card |
| 3 | 0:08–0:12 | 4s | Mysterium | Felsenmeer-Dreh |
| 4 | 0:12–0:19 | 7s | Mysterium→Abenteuer | App-Screencapture (cheliusMeeting) |
| 5 | 0:19–0:25 | 6s | Abenteuer | App-Screencapture (arToolFinderHammer) |
| 6 | 0:25–0:30 | 5s | Abenteuer | App-Screencapture (arToolFinderLupe) |
| 7 | 0:30–0:34 | 4s | Abenteuer | App-Screencapture (notebook) |
| 8 | 0:34–0:39 | 5s | Abenteuer | App-Screencapture (mapReveal) |
| 9 | 0:39–0:45 | 6s | Abenteuer | Felsenmeer-Dreh + App-Screencapture (walkingToStone) |
| 10 | 0:45–0:51 | 6s | Abenteuer | App-Screencapture (hammerMinigame) + Dreh |
| 11 | 0:51–0:56 | 5s | Klimax | App-Screencapture (hammerMinigame, Lupe-Phase) + KI-Macro |
| 12 | 0:56–1:02 | 6s | Bedeutung | App-Screencapture (belonging) + Reaktions-Dreh |
| 13 | 1:02–1:09 | 7s | Bedeutung | App-Screencapture (gallery/outro) |
| 14 | 1:09–1:15 | 6s | Bedeutung | Felsenmeer-Dreh (Drohne/Weitwinkel) |
| 15 | 1:15–1:20 | 5s | Schluss | Titel-Grafik |
| 16 | 1:20–1:23 | 3s | Schluss | Abspann-Grafik |

**Gesamt: 16 Shots, ~83 Sekunden.**

---

## Offene Abhängigkeiten (aus `ios/CLAUDE.md`, relevant für diesen Cut)

- `score-main.m4a`/`outro.m4a` sind laut CLAUDE.md aktuell stumme 4-KB-Platzhalter — für diesen Trailer eine eigene Musikspur produzieren, unabhängig vom finalen App-Sound-Design.
- `BelongingCardView` (Shot 12) und `Gallery`/`OutroView` (Shot 13) haben laut TODO-Liste noch Platzhalter-Inhalte — vor dem Dreh mit finalen Texten/Objekten befüllen, sonst wirken die Screencaptures unfertig.
- Alle AR-Screens (`cheliusMeeting`, `arToolFinderHammer`, `arToolFinderLupe`, `walkingToStone`, `hammerMinigame`) benötigen ein echtes Gerät vor Ort im Felsenmeer — ARKit läuft nicht im Simulator.
- App-Zielsprache ist Englisch (Entscheidung 4. Juli 2026) — alle In-App-Screencaptures zeigen entsprechend englische Dialoge/UI-Texte; deutsche Text-Overlays in diesem Storyboard sind reine Trailer-Ebene und überlagern das englische UI nicht inhaltlich, sondern ergänzen es.
