# CHELIUS — Trailer-Storyboard (Midterm-Präsentation)

**Länge:** ~70 Sekunden
**Format:** 9:16 (primär, für Beamer/Social) — 16:9-Fassung optional durch Reframe (Higgsfields `reframe`)
**Ziel-Botschaft:** „Steine können erzählen — wenn dir jemand zeigt, wie man sie liest."
**Kernbotschaft für die Jury:** AR macht aus einem stummen Stein im Felsenmeer eine persönliche Begegnung mit Wissenschaftsgeschichte.

---

## Musik-Dramaturgie (Gesamtbogen)

Basierend auf dem vorhandenen Score (`score-main.m4a`, warmer D-dorischer Ambient):

| Phase | Sek. | Musik-Zustand |
|---|---|---|
| Akt 1 – Hook | 0–10s | Fast still: nur Ambient-Drone (D-dorisch), Feld-Atmo (Wind, Vögel, entfernte Stimmen). Kein Beat. |
| Wendepunkt | ~8–10s | Musik setzt mit leisem Piano-/Pad-Motiv ein, synchron zum Chelius-Erscheinen (Lichtschimmer-Sound-Cue). |
| Akt 2 – Mitte | 10–45s | D-dorischer Ambient baut sich auf, Percussion-Layer kommt bei ca. 25s dazu (Wandern/Minigame-Energie). Leichtes Tempo-Anziehen alle ~10s. |
| Klimax | ~40–45s | Hammer-Treffer (`pickaxe`-Sound, hart geschnitten) → Cut zu Kristallen: **Kristall-Schimmer-Sound-Akzent** (hell, glockig) als musikalischer Höhepunkt, Score schwillt kurz an. |
| Akt 3 – Ausklang | 45–65s | Score fällt zurück auf warmes, ruhiges Dorisch-Motiv, sparsamer, wärmer, fast andächtig (Belonging-Moment). |
| Abspann | 65–75s | Musik läuft aus in ruhigen Pad-Chord, Titel-Card still, ggf. leiser Kristall-Schimmer-Nachklang als letzter Akzent. |

Voiceover (falls genutzt) liegt über der Musik ab Sek. ~10, Musik duckt sich (-6 dB) während der Sprache.

---

## Voiceover-Skript (Deutsch, ~80 Wörter, Chelius spricht)

> „Manche Steine schweigen ihr ganzes Leben. Man geht vorbei, ohne sie zu bemerken.
> Ich bin Karl Chelius — Geologe. Vor über hundert Jahren habe ich hier, im Felsenmeer, nach ihren Geschichten gesucht.
> Heute helfe ich dir dabei: Finde meinen Hammer, meine Lupe. Schlage den Stein — und sieh, was darin verborgen liegt.
> Kristalle, die Jahrmillionen gewartet haben, endlich gesehen zu werden.
> Steine können erzählen — man muss nur wissen, wie man sie liest.
> Komm mit ins Felsenmeer."

*(~80 Wörter, Sprechzeit ca. 35–40s bei ruhigem, würdevollem Tempo — passt in Akt 2/3, ab Sek. ~12 bis ~50, mit Pausen für SFX-Momente.)*

Charakter-Hinweis für Sprecher/TTS: älterer, warmherziger Gelehrter, leicht pathetisch, keine Eile, Pausen vor „Kristalle" und „Steine können erzählen" für Wirkung.

---

## Shot-für-Shot-Storyboard

### AKT 1 — HOOK (0–10s): Der stumme Stein

**Shot 1 — 0:00–0:04 (4s)**
- **Bild:** Nahaufnahme eines grauen, moosbewachsenen Felsblocks im Felsenmeer, im Hintergrund unscharf Touristen, die vorbeigehen, ohne hinzusehen. Kühles, neutrales Tageslicht.
- **Kamera:** Langsamer, sehr ruhiger Dolly-in (Push-in) auf den Stein, leicht tiefer Winkel.
- **Higgsfields-Variante:** `generate_video` mit Prompt „static moss-covered granite boulder field in a german forest, tourists walking past blurred in background, overcast diffuse light, slow subtle push-in, documentary realism, no camera shake"
- **iPhone-Variante:** Vor Ort im Felsenmeer, Stativ oder Gimbal, Cinematic-Modus, 24fps, leichter Push-in per Hand oder Dolly-Zoom-App.
- **Ton:** Wind, entfernte Stimmen/Schritte, keine Musik.
- **Text-Overlay:** keiner.

**Shot 2 — 0:04–0:07 (3s)**
- **Bild:** Weitere Einstellung: zwei/drei Besucher laufen achtlos am Stein vorbei, reden, schauen aufs Handy — niemand sieht den Stein wirklich an.
- **Kamera:** Statisch, leicht seitlich, halbtotale Einstellung.
- **Higgsfields-Variante:** `generate_video` „wide shot, hikers walking past large boulders in a rocky forest clearing without looking at them, casual documentary style, natural light"
- **iPhone-Variante:** Statistenaufnahme mit 2 Freiwilligen im Felsenmeer, Handkamera auf Stativ, Weitwinkel.
- **Ton:** Naturambiente, Schritte, Gesprächsfetzen (unverständlich).
- **Text-Overlay:** keiner.

**Shot 3 — WENDEPUNKT — 0:07–0:10 (3s)**
- **Bild:** Kamera zoomt zurück auf den Stein aus Shot 1 — plötzlich flackert ein warmes Licht, und Karl Chelius (AR-Avatar) materialisiert sich neben dem Stein, blickt sich um („Wake Up and Look Up"-Animation).
- **Kamera:** Schneller, aber sauberer Schnitt zurück zum Stein, leichter Zoom-in bei Erscheinen, evtl. Rack-Focus vom Stein zu Chelius.
- **Higgsfields-Variante:** Ausgangsbild = App-Screenshot/Render von Chelius, dann `generate_video` mit Bild-zu-Video „ghostly translucent 19th century geologist figure materializing with warm golden light shimmer next to a rock, fades in, looks up in wonder, cinematic AR effect" — Referenzbild aus AR-Screencapture nutzen.
- **iPhone-Variante:** Echter AR-Screen-Recording aus der App (`DEV_SCREEN=cheliusMeeting`), Chelius erscheint live per ARKit — direkt in der App capturen, kein Compositing nötig.
- **Ton:** Musik setzt hier ein (Piano-/Pad-Einsatz), sanfter Lichtschimmer-SFX.
- **Text-Overlay:** groß, kurz einblenden: **„Was, wenn dieser Stein dir etwas erzählen könnte?"**

---

### AKT 2 — MITTE (10–45s): Die Experience

**Shot 4 — 0:10–0:15 (5s)**
- **Bild:** Chelius spricht in AR direkt zum Nutzer (Dialogue-Bubble sichtbar), erste Zeile über sich selbst als Geologe.
- **Kamera:** App-UI-Aufnahme, Kamera leicht schwenkend wie beim natürlichen Halten des Telefons.
- **Higgsfields-Variante:** nicht nötig — App-Original verwenden. Falls Lücke: `generate_video` Reenactment mit Chelius-Standbild + Sprechblasen-Overlay animiert.
- **iPhone-Variante:** Direktes Screen-Recording der App, `DEV_SCREEN=cheliusMeeting`, echtes AR-Erlebnis am Stein.
- **Ton:** Chelius-Voiceover-Zeile 1 (bzw. In-App-Sprachausgabe), Musik im Hintergrund leiser.
- **Text-Overlay:** „Karl Chelius, Geologe, 1852–1926" (klein, unten).

**Shot 5 — 0:15–0:20 (5s)**
- **Bild:** Nutzerhände schwenken das Telefon suchend über den Waldboden, AR-Overlay zeigt Hammer/Lupe-Fund-Indikator, kurzer Freuden-Moment beim Aufheben (Sammel-Animation + Sound).
- **Kamera:** POV/Über-Schulter-Aufnahme der Hände mit Telefon.
- **Higgsfields-Variante:** `generate_video` „first person view of hands holding a smartphone scanning a forest floor with rocks, AR overlay glow indicating a hidden object, discovery moment" — nur als B-Roll-Ergänzung, primär App-Footage nutzen.
- **iPhone-Variante:** Screen-Recording + Over-Shoulder-Handyaufnahme kombiniert (Splitscreen oder schneller Schnitt), `DEV_SCREEN=arToolFinderHammer`.
- **Ton:** `"collect"`-Sound beim Aufheben, Musik zieht leicht an.
- **Text-Overlay:** „Finde seine verlorenen Werkzeuge" (kurz einblenden).

**Shot 6 — 0:20–0:26 (6s)**
- **Bild:** Notebook öffnet sich (Journey-Timeline/Collection sichtbar), Nutzer swiped kurz durch — zeigt gesammelte Tools & Fortschritt.
- **Kamera:** Direkte UI-Aufnahme, evtl. leichtes Zoom auf Notebook-Icon im HUD zuerst.
- **Higgsfields-Variante:** nicht nötig, reines UI-Element.
- **iPhone-Variante:** Screen-Recording, `DEV_SCREEN=notebook`.
- **Ton:** Seiten-Blätter-SFX (falls vorhanden) oder Musik-Continuo.
- **Text-Overlay:** „Jede Entdeckung wird festgehalten."

**Shot 7 — 0:26–0:31 (5s)**
- **Bild:** MapReveal-Screen — illustrierte Karte zeigt den Weg zum Stein, Chelius kommentiert kurz.
- **Kamera:** UI-Screen, sanfter Pan über die Kartenillustration.
- **Higgsfields-Variante:** nicht nötig.
- **iPhone-Variante:** Screen-Recording, `DEV_SCREEN=mapReveal`.
- **Ton:** Musik-Motiv wird etwas dichter (Percussion-Layer beginnt hier ~25s).
- **Text-Overlay:** „Folge der Karte zum Melaquarzdiorit."

**Shot 8 — 0:31–0:36 (5s)**
- **Bild:** Nutzer läuft tatsächlich durchs Felsenmeer, Handy in der Hand mit GPS-Navigations-Overlay sichtbar (WalkingToStone), reale Umgebung: Felsblöcke, Wald, Sonnenflecken.
- **Kamera:** Tracking-Shot von der Seite oder von vorne rückwärts gehend (Steadicam/Gimbal), zeigt Person + Landschaft + Telefon-Screen im Vordergrund verschwommen.
- **Higgsfields-Variante:** `generate_video` „person walking through a mossy boulder forest holding a smartphone with a navigation AR overlay, tracking shot, golden hour light, adventurous mood" — als Ergänzung zu echtem Footage.
- **iPhone-Variante:** Vor Ort gedreht, zweite Person filmt mit Gimbal, `DEV_SCREEN=walkingToStone` parallel als Screen-Recording für Splitscreen-Insert.
- **Ton:** Schritte auf Fels, Wald-Atmo, Musik weiter im Aufbau.
- **Text-Overlay:** keiner (Bild trägt die Szene).

**Shot 9 — 0:36–0:41 (5s)**
- **Bild:** HammerMinigame — Nutzer schwingt das Handy wie einen Hammer, AR zeigt den Stein, erste Risse erscheinen, Spannung baut sich auf.
- **Kamera:** Kombination aus Screen-Recording (AR-View) und Over-Shoulder-Realaufnahme der Schwungbewegung.
- **Higgsfields-Variante:** `generate_video` „close-up of a hand swinging a smartphone like a hammer toward a large rock in AR, dynamic motion blur, anticipation" nur als B-Roll-Cutaway.
- **iPhone-Variante:** Screen-Recording `DEV_SCREEN=hammerMinigame` + reale Aufnahme der Armbewegung vor Ort/im Studio.
- **Ton:** `"pickaxe"`-Treffer-Sound, Musik-Spannungsaufbau, kurze Pause vor dem Schnitt.
- **Text-Overlay:** keiner.

**Shot 10 — KLIMAX — 0:41–0:45 (4s)**
- **Bild:** Der Stein bricht auf (Break-Effekt), gefolgt sofort von der Lupe-Phase: Kristalle glitzern im Inneren, Kamera fährt nah heran.
- **Kamera:** Schneller Schnitt Hammer-Treffer → Zoom/Push-in auf die Kristalle, evtl. kurzer Slow-Motion-Frame beim Aufleuchten.
- **Higgsfields-Variante:** `generate_video` „macro shot of a cracked rock revealing sparkling crystal inclusions, light catching the facets, magical realism, slow motion accent" als Ergänzung, wenn In-App-Rendering nicht fotogen genug ist.
- **iPhone-Variante:** Screen-Recording `DEV_SCREEN=hammerMinigame` (Lupe-Phase), ggf. zusätzlich echte Steinprobe mit Kristallen als Macro-Cutaway (iPhone Makro-Modus).
- **Ton:** **Kristall-Schimmer-Sound-Akzent** (Klimax-Moment, hell/glockig), Musik schwillt kurz an und trifft den Peak.
- **Text-Overlay:** groß, kurz: **„Was Jahrmillionen verborgen war."**

---

### AKT 3 — ENDE (45–75s): Takeaway & Titel

**Shot 11 — 0:45–0:52 (7s)**
- **Bild:** BelongingCard-Screen — emotionaler Abschluss, Nutzer hält sein „Zertifikat"/seine Karte in der Hand (Screen + reale Hand mit Telefon kombiniert).
- **Kamera:** UI-Screen-Aufnahme, sanft, dann Cutaway auf lächelnde Person, die das Telefon betrachtet (falls Testperson verfügbar).
- **Higgsfields-Variante:** nicht nötig für UI; für Cutaway ggf. `generate_video` „person smiling softly while looking at their phone outdoors in a forest, warm satisfied expression" falls kein echter Testnutzer gefilmt werden kann.
- **iPhone-Variante:** Screen-Recording `DEV_SCREEN=belonging` + echte Reaktionsaufnahme einer Testperson vor Ort.
- **Ton:** Musik fällt zurück auf ruhiges, warmes Dorisch-Motiv.
- **Text-Overlay:** „Du gehörst jetzt zu seiner Geschichte."

**Shot 12 — 0:52–0:58 (6s)**
- **Bild:** Weiter Panoramablick über das echte Felsenmeer bei goldenem Licht — der Stein von Shot 1 liegt still da, aber jetzt weiß der Betrachter, was in ihm steckt.
- **Kamera:** Langsamer Drohnen- oder Handheld-Weitwinkel-Pan über die Steinlandschaft.
- **Higgsfields-Variante:** `generate_video` „aerial drone shot slowly panning over a mystical boulder field forest at golden hour, cinematic, serene" falls keine Drohne vor Ort verfügbar.
- **iPhone-Variante:** Vor Ort, iPhone-Weitwinkel-Objektiv, Gimbal-Pan, goldene Stunde einplanen.
- **Ton:** Score ruhig, andächtig, Naturambiente wieder hörbar.
- **Text-Overlay:** keiner (Bild wirkt allein).

**Shot 13 — 0:58–1:05 (7s)**
- **Bild:** OutroView/Gallery-Screen kurz angeteasert (Sammlung der Entdeckungen), dann Übergang zu schwarzem Hintergrund für Titel-Card.
- **Kamera:** UI-Screen-Aufnahme, dann harter/weicher Schnitt zu Schwarzbild.
- **Higgsfields-Variante:** nicht nötig.
- **iPhone-Variante:** Screen-Recording `DEV_SCREEN=outro` bzw. `DEV_SCREEN=gallery`.
- **Ton:** Musik läuft in den letzten Akkord.
- **Text-Overlay:** Übergangs-Fade.

**Shot 14 — TITEL-CARD — 1:05–1:12 (7s)**
- **Bild:** Schwarzer/dunkler Hintergrund (oder unscharfes Felsenmeer-Standbild), App-Logo/Titel „CHELIUS" erscheint zentriert, sanft eingeblendet.
- **Kamera:** Statisch.
- **Higgsfields-Variante:** Titel-Card als reines Grafik-Overlay (kein Video-Gen nötig), ggf. Hintergrund per `generate_image` „dark blurred forest boulder background, cinematic bokeh" wenn kein echtes Standbild passt.
- **iPhone-Variante:** Standbild aus Felsenmeer-Dreh als Hintergrund verwenden, Titel in Post hinzufügen.
- **Ton:** Letzter Musik-Akkord, evtl. leiser Kristall-Schimmer-Nachklang.
- **Text-Overlay:** **„CHELIUS"** (groß) darunter **„Steine können erzählen."**

**Shot 15 — ABSPANN — 1:12–1:15 (3s)**
- **Bild:** Reiner Text auf dunklem/neutralem Hintergrund.
- **Kamera:** Statisch.
- **Higgsfields-Variante:** Grafik-Overlay, kein Video-Gen nötig.
- **iPhone-Variante:** identisch, Standbild/Farbfläche als Hintergrund.
- **Ton:** Ausklang, dann Stille.
- **Text-Overlay:** **„Ein P4-Projekt im UNESCO Geopark Bergstraße-Odenwald"**

---

## Shot-Übersicht (Kurzreferenz)

| # | Zeit | Akt | Quelle primär |
|---|---|---|---|
| 1 | 0:00–0:04 | 1 | Felsenmeer-Dreh |
| 2 | 0:04–0:07 | 1 | Felsenmeer-Dreh |
| 3 | 0:07–0:10 | 1→2 | App-Screencapture (cheliusMeeting) |
| 4 | 0:10–0:15 | 2 | App-Screencapture (cheliusMeeting) |
| 5 | 0:15–0:20 | 2 | App-Screencapture (arToolFinderHammer) + Over-Shoulder-Dreh |
| 6 | 0:20–0:26 | 2 | App-Screencapture (notebook) |
| 7 | 0:26–0:31 | 2 | App-Screencapture (mapReveal) |
| 8 | 0:31–0:36 | 2 | Felsenmeer-Dreh + App-Screencapture (walkingToStone) |
| 9 | 0:36–0:41 | 2 | App-Screencapture (hammerMinigame) + Dreh |
| 10 | 0:41–0:45 | 2 (Klimax) | App-Screencapture (hammerMinigame, Lupe-Phase) + KI-Macro |
| 11 | 0:45–0:52 | 3 | App-Screencapture (belonging) + Reaktions-Dreh |
| 12 | 0:52–0:58 | 3 | Felsenmeer-Dreh (Drohne/Weitwinkel) |
| 13 | 0:58–1:05 | 3 | App-Screencapture (outro/gallery) |
| 14 | 1:05–1:12 | 3 | Titel-Grafik |
| 15 | 1:12–1:15 | 3 | Abspann-Grafik |

**Gesamt: 15 Shots, ~75 Sekunden.**

---

## Produktionsplan

### 1. App-Screencaptures (direkt aus der App, via DEV_SCREEN-Codes)

Start-Kommando-Muster (siehe `AppCoordinator.swift`):
```
SIMCTL_CHILD_DEV_SCREEN=<code> xcrun simctl launch booted ai.zebra.chelius
```

| DEV_SCREEN-Code | Verwendet in Shot(s) | Aufnahme-Hinweis |
|---|---|---|
| `cheliusMeeting` | 3, 4 | Live auf echtem Gerät im Felsenmeer aufnehmen (ARKit braucht reale Umgebung), nicht im Simulator — Screen-Recording via iPhone-Bordmittel (Systemsteuerung → Aufnahme) |
| `arToolFinderHammer` | 5 | Vor Ort, Hammer im echten Waldboden platzieren lassen (Requisite) |
| `notebook` | 6 | Kann auch im Studio/Innenraum aufgenommen werden (kein AR nötig) |
| `mapReveal` | 7 | Studio/Innenraum ausreichend |
| `walkingToStone` | 8 | Vor Ort, GPS-Funktion erfordert echten Standort im Geopark |
| `hammerMinigame` | 9, 10 | Vor Ort am tatsächlichen Melaquarzdiorit-Stein |
| `belonging` | 11 | Studio oder vor Ort |
| `outro` / `gallery` | 13 | Studio ausreichend |

**Wichtig:** AR-Screens (`cheliusMeeting`, `arToolFinderHammer`, `walkingToStone`, `hammerMinigame`) benötigen ein echtes Gerät vor Ort — ARKit läuft nicht im Simulator. Bildschirmaufnahme über iOS-Bordmittel (Control Center → Screen Recording), am besten mit einem zweiten Gerät oder Stativ-Halterung für stabile Kamera+Screen-Kombination.

### 2. Vor-Ort-Dreh im Felsenmeer (reale Kameraaufnahmen, kein Screen)

- Shot 1, 2: Stein + vorbeilaufende Besucher (Statisten/Kommilitonen einplanen)
- Shot 8: Tracking-Shot Person läuft mit Handy durchs Felsenmeer
- Shot 9: Over-Shoulder-Schwungbewegung am echten Stein
- Shot 11 (Cutaway): Reaktionsaufnahme Testperson
- Shot 12: Weitwinkel-/Drohnenpanorama über das Felsenmeer

**Logistik:** Ein Dreh-Termin im Felsenmeer reicht, wenn App-Screencaptures direkt vor Ort mit-erledigt werden (Kombi-Termin, ca. 2–3 Stunden inkl. Wartezeiten für Licht/Ruhe). 2 Personen empfohlen: 1 Kamera/Regie, 1 Darsteller (Nutzer-Perspektive).

### 3. KI-generierte Shots (Higgsfields, nur wo nötig/ergänzend)

- Shot 3 (optional, falls Compositing des Chelius-Erscheinens in echtem AR-Footage nicht überzeugend genug wirkt)
- Shot 5, 9 (B-Roll-Cutaways zur Auflockerung, nicht zwingend)
- Shot 10 (Macro-Kristall-Ergänzung, falls In-App-Rendering zu klein/unscharf für Kinoformat)
- Shot 12 (Drohnen-Ersatz, falls keine Drohne verfügbar)
- Shot 14 (Hintergrundbild für Titel-Card, falls kein passendes Standbild vorhanden)

### 4. Aufwandsschätzung je Variante

| Variante | Aufwand | Bewertung |
|---|---|---|
| **Nur KI-generiert** | Gering (~4–6h: Prompting, Iterationen, Review) | Schnell, aber riskant: AR-UI-Screens (Notebook, HUD, Dialogsystem) lassen sich kaum überzeugend nachbilden; wirkt generisch, verliert Beweis, dass die App real funktioniert — für eine Midterm-Präsentation, die Funktionsfähigkeit zeigen soll, ungeeignet als Alleinlösung. |
| **Nur iPhone-Dreh vor Ort** | Hoch (~1 Tag Dreh im Felsenmeer + Schnitt, Wetterabhängigkeit, ARKit-Stabilität vor Ort ungewiss) | Authentisch und glaubwürdig, aber zeitintensiv, wetterabhängig, und einzelne "Wow"-Momente (Kristall-Klimax, Titel-Hintergrund) lassen sich schwer perfekt einfangen. |
| **Hybrid (empfohlen)** | Mittel (~halber Tag Dreh + App-Screencaptures vor Ort, ~2–3h KI-Ergänzung für 2–4 Lückenshots) | **Empfehlung.** App-Screencaptures beweisen reale Funktionalität (wichtig für Jury-Glaubwürdigkeit), echter Felsenmeer-Dreh liefert emotionale Authentizität und Ortsbezug (UNESCO Geopark), KI schließt gezielt Lücken (Makro-Kristalle, Drohnenersatz, Titel-Hintergrund) ohne den ganzen Trailer künstlich wirken zu lassen. Bester Aufwand-Wirkung-Kompromiss für eine Uni-Midterm-Präsentation. |

**Empfehlung: Hybrid.** Ein kombinierter Vor-Ort-Termin (App-Screencaptures + reale Kameraaufnahmen im Felsenmeer) deckt ca. 80% der Shots ab; die restlichen 20% (Macro-Kristall-Akzent, ggf. Drohnenpanorama, Titel-Hintergrund) werden mit Higgsfields ergänzt, um Produktionszeit zu sparen, ohne die Glaubwürdigkeit der Kernbotschaft zu gefährden.

---

## Offene Abhängigkeiten (aus CLAUDE.md TODOs relevant für den Trailer)

- Chelius-Dialogzeilen müssen für den Dreh auf Deutsch vorliegen (aktuell TODO #1) — vor Trailer-Dreh erledigen, sonst zeigt Screencapture noch englischen Text.
- Fehlende Sounds `chelius-appear.m4a`, `crystal-shimmer.m4a`, `stone-crack.m4a` sind für die im Storyboard genannten Klimax- und Erscheinungs-Momente wichtig — vor Vertonung des Trailers priorisieren oder Trailer-eigene Musik-/SFX-Schicht separat vom App-Sound-Design produzieren.
- BelongingCardView- und OutroView-Inhalte sind laut CLAUDE.md noch Platzhalter — für Shot 11/13 ggf. vorab mit finalen Texten befüllen, damit die Screencaptures nicht "unfertig" wirken.
