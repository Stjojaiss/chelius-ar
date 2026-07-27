# Device-Test Runde 4 — Beobachtungen & Backlog

Erhoben am iPhone (Johannes), 5. Juli 2026. Priorisiert nach Note-Impact × Risiko.
Ziel: Prof-Handover 22. Juli. Quelle-der-Wahrheit für die nächsten Fixes.

## P0 — Grade-Killer (zuerst)

### 1. Chelius-Avatar Spawn kaputt (AR) 🔴
Beim Platzieren des Karl-Chelius-Avatars:
- **teleportiert** manchmal an andere Stelle
- **Animationen laufen nicht smooth hintereinander** (Reihenfolge/Crossfade)
- **Größe schwankt** (mal zu groß, mal zu klein)
- **Position schwankt** (links/rechts/schwebt statt geankert am Boden)
→ Muss sauber am Boden geankert sein, feste Größe, Animationsclips in sinnvoller Reihenfolge.
Code: `Services/ARSceneController.swift` (`spawnCheliusCompanion`, `makeContentEntity`, `transitionCheliusAnimation`, `faceCamera`), `Views/CheliusMeetingView.swift`.

### 2. Map / Area-View Lautertal (SEHR wichtig) 🔴
Karte vom Lautertal/Odenwald, die **heatmap-artig** zeigt, wo die Steine überall
vorkommen — „ah, da sind sie, da kommen die vor". Aktuell zu schwach.
Code: `Views/MapRevealView.swift`, `Views/WalkingView.swift`.

## P1 — Kern-Qualität

### 3. Learning / Bedeutung unklar
User kapiert nicht genug: **Was bedeutet dieser Stein? Was hat er kulturell bedeutet?
Wie „lese" ich ihn? Warum lerne ich das? Warum ist das überhaupt wichtig?**
→ Emotionaler Payoff + edukativer Rahmen fehlen. Betrifft Content + UI.

### 4. Notebook-UI fühlt sich „off" an
Das Ausblättern/Anschauen des Notizbuchs passt nicht gut rein, wirkt fremd.
Code: `Views/NotebookView.swift`.

## P2 — Polish / Wins

### 5. Logos zu klein
HdA-, Odenwald-(Geopark)- und SDG-Logos (04/11/15) alle **größer** machen.
Code: `Views/SplashView.swift` (Zeilen ~100–111).

### 6. Buttons & Design ausgetüftelter
Feiner, mehr **handgezeichnete** Design-Elemente.

### 7. Notebook-Übergabe-Animation
Chelius soll das Notizbuch mit einer **Animation überreichen** (statt Pop).

---

## Runde 4b — nach Cover-Redesign + Anchor-Fix (5. Juli)

### 8. Chelius Wake-up-Reihenfolge war Chaos 🔴 → GEFIXT (Test offen)
Clips liefen auf `.repeat()` → Einmal-Übergänge (Aufstehen/Aufwachen) loopten zurück
in die Startpose → liegt/steht/liegt-Chaos. Fix: `loop`-Param, Übergänge spielen
einmal, Kette dauer-getrieben (`transitionCheliusAnimation` gibt Clip-Länge zurück).
Dateien: `CheliusEntityBuilder.buildClipEntity(loop:)`, `ARSceneController`,
`CheliusMeetingView.playWakeChain`. **Am Gerät gegentesten.**

### 9. Gear/Ausrüstungs-Sounds für Chelius
Bei jeder Bewegung Leder-/Gürtel-/Ausrüstungs-Geräusche → wirkt wie echter Typ
mit Equipment. Braucht Audio-Assets + Wiring an die Wake-Kette + Dialog-Clips.

### 10. Soundtrack / Hintergrundmusik
Echter Background-Score (die vorhandenen `score-main.m4a` etc. sind stumme 4-KB-
Platzhalter). Braucht echtes Musik-Asset.

### 11. Titlescreen: mehr Nebel 🟡 → erste Version drin
Fog-Veil vor den 3D-Helden gelegt (`CoverFog`). Feintuning am Gerät.

### 12. Studio-Logo-Reveal (Intro nach Start)
Nach „Begin the Expedition" die Partner-Logos **einzeln durchklicken** — „developed
together with" wie bei einem großen Studio-Vorspann. Neue kleine Sequenz-View.

### 14. Doppelte Voicelines beim Replay 🔴 → GEFIXT
Replay/erneutes Abspielen ließ vorherige Voiceline weiterlaufen → Überlappung.
Fix: `SoundEngine.playVoice()` stoppt vorherige Line; alle `voice-*`-Calls (Meeting,
Map, Hammer) laufen jetzt darüber; Replay-Button stoppt + startet sauber neu.

### 15. Instruktive Voicelines (erklären was zu tun ist)
Chelius soll Aktionen erklären, z. B. Hammern: „Use your futuristic device and move
it like a hammer." Braucht bessere Skripte + TTS/Audio. On-Screen-Text kann ich sofort.

### 16. Field Collection = Trophäenwand im Notebook 🟡 (teils gebaut)
Geklärt: Collection-Page im Notebook. Gefundene Steine = Trophäenwand; Stein
antippen → auf Geologen-Tisch in AR (`FieldStudyView`) mit Werkzeugen + lesbarem
Eintrag. Plus **???-Teaser-Steine** (verhüllt) als Zukunfts-Ausblick.
- ✅ Trophäenwand-Grid + ???-Teaser gebaut (`stoneSectionContent`).
- ⬜ AR-Tisch-Laufzeit: Johannes sagt „geht nicht" — Symptom noch unklar
  (Tisch erscheint nicht? Pins nicht tippbar?). Braucht Device-Beschreibung.
- ⬜ Steckbrief-Eintrag pro Stein lesbar machen.

### 18. So viel wie möglich in AR
Collection-Splashes / 2D-Vollbild-Overlays wo möglich AR-erhaltend umbauen
(z. B. Tool-Collection-Splash, Notebook evtl. in AR). Genereller Nord-Stern.

### 19. ✅ Notebook-Seiten-Stil — gealtertes Papier (erste Runde)
Flaches Parchment → warmer Verlauf + Vignette (`agedParchment`), Seiten transparent.
Wirkt wie echtes 1888-Papier statt Light-Mode-Screen. Ggf. später Textur/AR-Variante.

### 20. ⚠️ Faktencheck Mineralbestand (App + Doku) — Johannes verifizieren
Recherche (`docs/dokumentation/_overnight-research.md`): Wikipedia nennt für das
Felsenmeer-Gestein Feldspat/Pyroxen/Hornblende/Quarz. App (`FieldStudyView`
annotationTexts) + Doku nutzen Hornblende **+ Biotit**. Vor Abgabe klären —
betrifft die Lupen-Mineral-Karten UND Kapitel 03/06. Nicht autonom geändert
(fachliche Entscheidung). Auch: Chelius-Dissertation „Rheinisches" statt
„Hessisches Schiefergebirge" prüfen.

### 21. ✅ Onboarding an dark-cinematic-Stil angeglichen
Gradient-BG, redundante kleine Logo-Leiste entfernt (Studio-Intro zeigt sie groß).

### 22. ✅ Sim-Screen-Sweep — visuell konsistent
Am Simulator verifiziert (gut & konsistent im dark-cinematic-Stil): Splash, Studio,
Permissions, Geopark, Onboarding, Notebook (gealtert), Belonging (3D-Stein), Outro
(3D-Notizbuch). **Nur am Gerät prüfbar:** Map/Walking (GPS), AR-Meeting/Tools,
Avatar-Rig. Weitere UI-Politur an diesen Screens = Churn — erst Gerät-Feedback.

### Content über Nacht vorbereitet (Drafts, gepusht)
- `docs/dokumentation/_overnight-research.md` — Faktencheck + Quellen Kap. 01–08
- `docs/praesentation/final-deck-draft.html` — 11-Slide-Deck (brand-styled)
- `docs/praesentation/trailer-storyboard-v2.md` — 16 Shots, ~83 s
- `docs/dokumentation/_draft-04-design-thinking-expanded.md` — Prozess (Diverge/Converge, Cuts, Anpassungen), ADR-belegt
- `docs/dokumentation/_draft-02-03-odenwald-chelius-kontext.md` — Odenwald/Felsenmeer + Carl Chelius, Quellen
- `docs/adr/` — 12 ADRs aus der Historie zurückgeholt (waren beim git-Reinit verloren)

### 17. Avatar nach Tool-Fund nochmal zeigen
Nach Sammeln von Hammer/Lupe Chelius nochmal spawnen (`spawnCheliusCompanion` gibt's).

### 13. Meeting als echte EXPERIENCE (Jack-Sparrow-Beat)
Verwirrtes Erwachen → merkt Tools weg → charmant-chaotisch → bittet um Hilfe →
beiläufig etwas über Chelius lernen. Choreografie aus Timing + Sound + Mimik.
Fundament (Reihenfolge-Fix #8) steht; darauf aufbauen.
