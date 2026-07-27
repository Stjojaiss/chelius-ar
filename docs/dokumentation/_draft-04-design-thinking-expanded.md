# 04 — Design-Thinking-Prozess (erweiterter Entwurf)

> **Hinweis:** Dies ist ein Recherche- und Schreib-Entwurf zur Erweiterung des bestehenden Kapitels 04. Nichts an `04-design-thinking-prozess.md` wurde verändert. Johannes/Priansh prüfen und übernehmen selektiv — z. B. als zusätzliche Unterkapitel 4.6–4.11, oder als Ersatz für 4.3/4.4. Alle Aussagen unten sind aus der Git-Historie, den ADRs (`docs/adr/`, historisch in Commits `2a942f8`, `ec00e9d`, `21788b3` — die Dateien liegen aktuell nicht im Arbeitsverzeichnis, weil das Repository am 3. Juli 2026 nach einer .git-Korruption neu initialisiert und die Vor-Juli-Historie erst später per Merge (`1acb1a0`) wieder angehängt wurde) sowie aus `ios/CLAUDE.md`, `docs/device-test-r4-backlog.md` und `docs/praesentation/gantt.html` belegt. Nichts wurde erfunden.

---

## 4.0 Warum der Odenwald und Karl Chelius

Die Themenwahl war keine austauschbare Kulisse für eine AR-Übung, sondern ergab sich aus einer doppelten Passung: einem Ort mit ungenutztem Bildungsauftrag und einer Figur mit ungenutzter Geschichte.

**Der Ort.** Das Felsenmeer im Lautertal ist Kernstück des UNESCO Global Geopark Bergstraße-Odenwald — ein Geotop von internationalem Rang, das dennoch, wie die Kurzinterviews im Empathize-Schritt zeigten, den meisten Besucherinnen und Besuchern nichts über sich selbst erzählt (Kapitel 02.1, „Stumme Geotope"). Ein UNESCO-Geopark bringt einen expliziten Bildungsauftrag mit (Umwelt- und Geo-Bildung, siehe Kapitel 05), aber die vorhandene Vermittlung — Infotafeln, Broschüren — erreicht laut den eigenen Beobachtungen genau die Zielgruppen nicht, die am empfänglichsten wären: Kinder und Familien.

**Die Figur.** Karl Chelius (1857–1906), Landesgeologe des Großherzogtums Hessen und Autor des „Geologischer Führer durch den Odenwald" (1905), ist eine reale, dokumentierte, aber im öffentlichen Bewusstsein praktisch verschwundene Person — kein Alexander von Humboldt, kein bekannter Name, sondern ein Landesbeamter, dessen Kartenwerke bis heute Referenz sind, den aber niemand kennt. Genau diese Kombination — real, fachlich bedeutsam, aber vergessen — war für das Team reizvoller als eine rein fiktive Kunstfigur: Sie verleiht der App dokumentarische Tiefe (die Recherche in Kapitel 03 ist an echte Quellen rückgebunden, nicht erfunden), ohne dass die Geschichte durch bekannte biografische Fakten eingeschränkt wäre, die dem Erlebnis widersprechen könnten. Das Team hat diese Spannung zwischen historischer Verankerung und künstlerischer Freiheit über den gesamten Prozess hinweg aktiv verhandelt und dokumentiert (siehe 4.3 „Diverge & Converge" und ADR 0003/0005 unten) — nicht stillschweigend geglättet.

Zugleich ist Chelius kein Zufallsfund: Der App-Name *CHELIUS* stand von Anfang an fest, und die reale Biografie liefert einen Anker, der über das Nachweisbare hinaus nichts behauptet. Wo die Recherche unsicher war (z. B. exaktes Expeditionsjahr, Ko-Autorschaft mit Gustav Klemm), wurde das transparent gehalten statt verschwiegen — dokumentiert in ADR 0003, ADR 0005 und im Faktencheck-Dossier `_overnight-research.md`.

---

## 4.1 Leitfragen — was das Team wirklich umgetrieben hat

Über die gesamte Projektlaufzeit kristallisierten sich fünf wiederkehrende Leitfragen heraus, an denen sich fast jede größere Entscheidung festmachen lässt:

1. **„Wird das Wissen erlebt oder nur konsumiert?"** — die Ausgangsfrage aus Empathize/Define (Kapitel 02, 04.2), die jede Ideate-Option und jedes spätere Feature gegen den Maßstab „Handeln statt Lesen" prüfte.
2. **„Ist das historisch vertretbar, oder erfinden wir Chelius neu?"** — die Frage, die zur Serie von Datums- und Fakten-ADRs führte (0003, 0005) und bis zuletzt im Faktencheck-Dossier weiterlief (Mineralbestand, Dissertationsthema).
3. **„Wo hört Vermittlung auf und fängt Spielerei an?"** — die Frage, die das Sammel-Quiz verwarf (4.3) und die den Anti-Gamification-Katalog in ADR 0002 hervorbrachte (keine „Level Up"-Sprache, keine Achievement-Badges).
4. **„Was macht dieses Erlebnis konkret unmöglich zu tun, ohne den Ort selbst zu verändern?"** — die Naturschutz-Frage, die von Anfang an mitgedacht wurde und in der In-App-Regel „Lass alle Steine an ihrem Platz" (Kapitel 05.2) mündete.
5. **„Trägt das Feature bis zur Abgabe am 22. Juli 2026?"** — die Realitäts-Frage, die insbesondere in der Schlussphase (Device-Tests, ADR 0011 „graceful degradation") jede Ambition gegen die verbleibende Zeit abwog.

Diese fünf Fragen sind kein nachträglich konstruierter Rahmen — sie lassen sich in den ADRs und Commit-Botschaften wörtlich oder sinngemäß wiederfinden (z. B. ADR 0012: „the app should read as if it had a ~€500k production budget — a high-fidelity, character-led AR experience, not a poetic scavenger hunt").

---

## 4.2 Diverge & Converge — die großen Gabelungen

Design Thinking bei CHELIUS verlief nicht als einmaliger linearer Durchlauf der fünf Phasen, sondern als **mehrfaches Divergieren und Konvergieren an einzelnen Achsen**, dokumentiert über eine Kette von Architecture Decision Records. Die wichtigsten Gabelungen:

### a) Erzählrahmen: „Ihm folgen" vs. „ihm helfen" (ADR 0002 → 0008 → 0011 → 0012)

Die erste Konvergenz (ADR 0002, Mai) legte den Rahmen *„In Chelius' Fußstapfen"* fest: Der Nutzer verfolgt einen **unsichtbaren, immer eine Wegbiegung vorausgehenden** Geologen — ein poetischer, aber distanzierter Rahmen mit Hint-Trail-Vokabular aus sechs period-korrekten Fährten-Elementen (ADR 0007: Pergamentfalt-Hinweis, Messing-Kompassnadel, Fußspuren-Decals etc.).

Mitte Juni zeigte die interne Review, dass dieser Rahmen für eine **live vorgeführte** AR-Erfahrung dramaturgisch zu schwach war: kein Tutorial-Sprecher, kein emotionaler Anker, „liest sich wie ein stiller Schnitzeljagd-Loop, nicht wie eine charaktergeführte AR-Erfahrung" (ADR 0012). Der Weg dorthin verlief in Zwischenschritten — nicht als Sprung:

- **ADR 0008** (16.6.): Chelius nur als 2D-Tuschezeichnung an den Bookends (Intro/Outro) — ein voll animierter 3D-Avatar wurde hier noch explizit verworfen („cost, uncanny-valley risk, material-register conflict").
- **ADR 0011** (18.6.): Chelius als 3D-Failsafe — erscheint nur, wenn der Nutzer 60 Sekunden lang ein Fundobjekt nicht findet (stilisierte, silhouettenhafte Nicht-Photoreal-Figur, „the ghost of a field geologist, not a tour guide").
- **ADR 0012** (18.6., am selben Tag): der eigentliche Bruch — Chelius wird zur **durchgehend präsenten 3D-Begleitfigur**, die der Nutzer zu Beginn trifft und der er hilft, verlorene Werkzeuge wiederzufinden. Dies kehrte auch die Eingabe-Priorität um (ADR 0009: Bewegungs-Hammer wird primär statt Tap-Rhythmus) und machte das Notizbuch zum zentralen, jederzeit erreichbaren 2D-Hub — mit dem expliziten Grundsatz „~90 % der Erfahrung findet in AR statt".

Diese drei ADRs innerhalb von zwei Tagen zeigen keine Planlosigkeit, sondern eine bewusste, in Etappen vollzogene Konvergenz: Von „unsichtbar" über „meist unsichtbar, im Notfall sichtbar" zu „durchgehend sichtbar" — jede Stufe wurde begründet verworfen, bevor die nächste beschlossen wurde.

### b) AR-Stack: SceneKit vs. RealityKit

Der Vertical Slice (Juni) war vollständig auf **ARKit + SceneKit** gebaut. Anfang Juli (Commit `c0e4249`, 4.7.) migrierte das Team den kompletten AR-Layer auf **RealityKit**: `ARSceneController` läuft seither auf `ARView`, Chelius-Animationen crossfaden als `AnimationResource` auf einer einzigen Entity statt über einen Node-Swap-Hack, und People-Occlusion (A12+) sowie LiDAR-Scene-Mesh-Occlusion lassen Chelius hinter echten Steinen und Personen verschwinden. Die SceneKit-Builder wurden nicht komplett verworfen, sondern bewusst für die nicht-AR Icon-Views (`ToolSceneView`, `StoneSceneView`) beibehalten — eine gezielte Koexistenz statt einer kompletten Neuschreibung. Die Migration brachte eigene, dokumentierte iOS-17-Fallen mit sich (`ios/CLAUDE.md`): `generateCylinder/Cone/Torus`, `GroundingShadowComponent` und `OpacityComponent` sind erst iOS 18+ verfügbar und mussten durch Workarounds ersetzt werden (Scheiben via `generatePlane(cornerRadius:)`, Fades via Scale-Pop statt Opacity).

### c) Expeditionsjahr und Route: von 1872 über 1888 zu 1895 (ADR 0003 → 0005)

Eine rein inhaltliche, aber lehrreiche Gabelung: Die ursprüngliche Konzeptsperre (M1) verankerte die App-Handlung in einer *„Juli-1872-Odenwald-Expedition"*. Die Recherche zu Beginn von M5 (ADR 0003) stellte fest, dass Chelius 1872 vierzehn Jahre alt und Schüler war — eine Expedition dieses Jahres ist historisch unmöglich. Das Team korrigierte auf **1888** (Chelius' erste Feldsaison als Assistent unter Lepsius) — bewusst gewählt, weil ein „erstes Semester" dramaturgisch zum eigenen Status als Vertical Slice passte, aber ausdrücklich als „defensible-but-not-verbatim" markiert.

Nur einen Tag später (ADR 0005, 9.5.) fand die vertiefte Recherche eine **wörtlich belegte** Quelle: Wahnschaffes „Abhandlungen der Großherzoglich Hessischen Geologischen Landesanstalt" (1899) benennt eine konkrete, mit Chelius gemeinsam begangene Route im Sommer 1895 (Bergstraße — Zwingenberg — Heppenheim — Felsberg — Knodener-Kopf — Neunkirchen — Lindenfels). Das Team verwarf die eigene, erst am Vortag getroffene 1888-Entscheidung zugunsten der archivarisch belegten 1895-Route — ein Beispiel dafür, dass das Team eine bereits konvergierte Entscheidung revidierte, sobald bessere Evidenz vorlag, statt an der bequemeren Version festzuhalten. Diese Iterationskette (1872 → 1888 → 1895) bleibt in `docs/historical/02-concept-v1.md` und den ADRs 0003/0005 nachvollziehbar dokumentiert — bewusst nicht überschrieben, sondern als Lernpfad stehen gelassen.

### d) App-Sprache: Deutsch ↔ Englisch (zweimal gewendet)

Commit `a4610b2` (frühe Juli-Phase) führte eine vollständige deutsche Lokalisierung durch (~120 Strings: Dialoge, Zitate, Marker-Namen, `belongings.json`). Nach **Geräte-Testrunde 1** am 4. Juli 2026 (Commit `c44e846`) entschied das Team, dies zurückzunehmen: Die Kurssprache des Electives P4 ist Englisch, daher wurde die App-Zielsprache konsequent auf Englisch zurückgestellt — dokumentiert in `ios/CLAUDE.md` unter „Erledigt … superseded". Wichtig: **Nur die App-Strings** wurden zurückgedreht: IDs, Keys, Animationsclip-Namen und Sound-Keys blieben unverändert, und die komplette Doku (dieses Dokument eingeschlossen) blieb bewusst Deutsch — ein bewusster Split zwischen Abgabesprache der Doku und Zielsprache der App, keine Inkonsistenz.

### e) Eingabemodus fürs Hämmern: Tap-Rhythmus vs. Bewegungssensor (ADR 0006 → 0009)

ADR 0006 (9.5.) legte **Tap-Rhythmus** als primären Eingabemodus für das Mining/Hämmern fest — mit der Begründung, dass ein herumschwenkendes Telefon auf einem öffentlichen Campus-Platz (Mensa-Vorplatz) wie ein Spieler statt wie ein Beobachter wirkt, und dass Tap unter hellem Außenlicht robuster ist. Der physische Bewegungs-Hammer (`CMMotionManager`) blieb als optionaler Toggle erhalten. ADR 0009 (16.6.) differenzierte das kontextabhängig: Für die finale Felsenmeer-Version sollte der physische Schwung zum Signatur-Mechanismus werden („you become the geologist"), während Tap-Rhythmus die stille Barrierefreiheits-Rückfalloption bleibt. Mit dem Erzählrahmen-Pivot (ADR 0012) wurde der Bewegungs-Hammer dann auch für die Demo zur **primären** Eingabe erhoben — nicht mehr nur für die (noch offene) finale Felsenmeer-Version.

---

## 4.3 Was wir verworfen haben

Verwerfen war im CHELIUS-Prozess keine Ausnahme, sondern Routine — auf Konzeptebene wie auf Code-Ebene.

**Auf Konzeptebene (Ideate, Kapitel 04.3 im bestehenden Kapitel):**
- **Reine Audio-Tour** — verworfen wegen Passivität (Zuhören statt Handeln).
- **QR-Code-Infotafeln** — verworfen wegen physischem Eingriff in den Naturraum und fehlendem Spannungsbogen.
- **Sammel-Quiz ohne AR** — verworfen, weil Abfragen statt Vermitteln dem Grundprinzip widersprach und der emotionale Anker (eine Figur) fehlte.

**Auf Erzähl-/Interaktionsebene (ADRs):**
- **Vollständig unsichtbarer Chelius mit sechsteiligem Breadcrumb-Vokabular** (Pergamentfalt-Hinweis, Messing-Kompassnadel, Bleistiftskizzen-Pin, Fußspuren-Decal, dreistufiges Audio-Fragment, eingeritzte Steinmarkierung — ADR 0007) — vollständig verworfen mit ADR 0012. Die Begründung: poetisch, aber ohne Tutorial-Stimme und ohne emotionalen Anker für eine live vorgeführte Demo.
- **Zweischichtige Belonging→Specimen-Enthüllung mit vier Fundstellen plus Meisterfund** (ADR 0002) — im Zuge von ADR 0012 auf **drei gefundene Werkzeuge (Notizbuch, Hammer, Lupe) plus einen einzigen Meisterstein** reduziert. Die Mining-Extraktion an vier verteilten Fundorten wurde zugunsten einer einzigen, dafür tiefer ausgearbeiteten Stein-Untersuchungsszene aufgegeben.
- **Geocache-artige Mini-Map durchgehend** (v1) — ab Beat 2 durch die Breadcrumb-Anker-Inventory ersetzt (ADR 0007), dann mit ADR 0012 komplett durch das Notizbuch als zentralen Hub abgelöst.
- **Room-Mode als Produktionsfeature** (ADR 0001) — bewusst als reines Debug-Feature gebaut und *nie* für einen Produktions-Build vorgesehen; die ADR hält ausdrücklich fest: „must never reach a production build path."

**Auf reiner Code-Ebene** (Commit `e1a00eb`, 4.7., „remove 18 dead files"): Nach dem Erzähl-Pivot (ADR 0012) waren zahlreiche Screens aus der Vor-Pivot-Architektur funktional tot. Entfernt wurden u. a. `SearchingView`, `ARFinderView`, `CheliusARIntroView`, `ExcavatingView` + `ExcavatingSceneView` (538 Zeilen), `InvestigationView`, `InventoryView`, `DiaryArchiveView` + `DiaryOverlayView`, `MasterUnlockView`, `MapFullscreenView`, `BelongingInteractions`, die eigenständige `LupeMinigameView` (in `HammerMinigameView` integriert) sowie die Modelle `DiaryEntry`, `ExperienceState` und der nicht mehr benötigte `DataLoader`. Das ist kein Bug-Fix, sondern der sichtbare Code-Abdruck der Konzept-Konvergenz: 18 Dateien, die konkrete, einmal verfolgte Ideen materialisierten, wurden entfernt, nachdem die Ideen selbst verworfen waren. Build und Testsuite wurden dabei grün gehalten — das Aufräumen war kontrolliert, kein Nebenprodukt einer Panik-Session.

Offen, aber bewusst *nicht* verworfen: `DataLoader` und die zugehörigen shared JSONs sind laut `ios/CLAUDE.md` weiterhin unangebunden (nur von Tests genutzt) — eine Entscheidung, ob sie noch integriert oder ebenfalls entfernt werden, steht zum Zeitpunkt dieses Entwurfs noch aus.

---

## 4.4 Was wir angepasst haben — die Feedbackschleife des Geräte-Testens

Anders als der ursprüngliche Fünf-Phasen-Prozess (Kapitel 04.1–04.5) suggeriert, endete „Test" nicht als letzte, einmalige Phase. Ab dem 4. Juli 2026 lief eine dichte Folge von **vier Geräte-Testrunden am echten iPhone**, jede mit eigenem committen Fix-Batch — ein zusätzlicher, empirisch getriebener Iterationszyklus, der im ursprünglichen Kapitel 04 noch nicht abgebildet ist:

- **Runde 1** (`c44e846`): Sprachrückstellung auf Englisch (s. o.), ein „Demo-Modus" (GPS-Laufsegment übersprungen, Stein erscheint am Startort — für Präsentationen in einem einzigen Raum), und ein grundlegender Fix der Lupen-Mechanik: statt eines pauschalen Blau-Tönungs-Effekts auf das gesamte Modell wurde ein prozeduraler Kristallcluster im Stein sichtbar, der sich ab ca. 30 % Zoom ins Bild „einblüht".
- **Runde 2** (`03f0d7e`): Echtzeit-Sonnenschatten (Richtlicht nach Tageszeit + unsichtbarer Occlusion-Schattenfänger, da Chelius zuvor schattenlos schwebte); Ersatz der Blender-konvertierten Avatar-Clips durch Meshy-native USDZ-Exporte, nachdem sich herausstellte, dass die Blender-Konvertierung Animationen stillschweigend verlor (Chelius stand 12 Sekunden lang stumm); ein Tool-Finder-Bug, bei dem die Lupe fälschlich den „gefunden"-Status des Hammers erbte; ein Notebook-Flow-Bug, der beim erneuten Öffnen die Begegnungsszene wiederholte statt zum Hammer-Schritt fortzuschreiten.
- **Runde 3** (`55f6bc4`): Ersatz eines gemalten Schattenkreises durch RealityKits echtes `GroundingShadowComponent`; exaktes Boden-Andocken von Chelius und Stein über `visualBounds` (USDZ-Pivots variierten je nach Export und ließen Objekte zuvor schweben); Umbau der Tool-Collection- und Notizbuch-Übergabe-Screens von Vollbild-Splashes zu AR-erhaltenden Bottom-Cards — ein explizites „AR-first"-Prinzip, das reale Werkzeuge und Chelius durchgehend sichtbar hält.
- **Runde 4** (`docs/device-test-r4-backlog.md`, 5.7., priorisiert nach Noten-Impact × Risiko): Kernbefunde waren ein weiterhin fehlerhaftes Chelius-Spawnverhalten (Teleportation, unrunde Animationsübergänge, schwankende Größe/Position — P0), eine als zu schwach empfundene Lautertal-Übersichtskarte (P0), unklarer Lern-/Bedeutungstransfer beim Nutzer trotz vorhandenem Lernrahmen (P1) sowie ein als „fremd" empfundenes Notebook-UI (P1). Ein Nachfolge-Batch („Runde 4b") behob u. a. eine chaotische Chelius-Aufwach-Animationskette (Clips liefen fälschlich in Dauerschleife statt einmalig durchzulaufen) und doppelte, überlappende Voice-Lines bei wiederholtem Abspielen.

Zusätzlich zur reinen Bug-Iteration lief eine **fachliche Korrekturschleife**: Die Geologie-Inhalte wurden präzisiert (Quarzdiorit/Melaquarzdiorit statt „Granit", ~340 Mio. Jahre statt einer vageren Angabe, Wollsackverwitterung als expliziter Prozessbegriff — `ios/CLAUDE.md`, „Erledigt"-Liste). Diese fachliche Sorgfalt wurde in der Nacht vor dieser Doku-Erweiterung durch ein eigenständiges Faktencheck-Dossier (`_overnight-research.md`) fortgesetzt, das zwei noch offene Diskrepanzen benennt und *bewusst nicht autonom korrigiert*, weil sie eine fachliche Entscheidung des Teams erfordern:

1. **Mineralbestand-Diskrepanz:** Die App/Doku nennt Feldspat, Quarz, Hornblende, **Biotit** als vier Hauptminerale; die deutsche Wikipedia-Quelle zum Felsenmeer nennt stattdessen Feldspat, **Pyroxen**, Hornblende, Quarz (ohne Biotit). Da die Mineralbestimmung unter der Lupe der didaktische Kern der App ist (Lernziel 3, Kapitel 02.3), ist dies als höchste Priorität im Backlog vermerkt und noch ungeklärt.
2. **Dissertationsthema:** Die Doku nennt „Gesteine am Ostrand des Hessischen Schiefergebirges"; Wikipedia nennt „Rheinisches Schiefergebirge" — eine kleine, aber zu prüfende Korrektur.

Ein weiterer, größerer angepasster Bereich war der **Avatar-Rig-Kampf** selbst: Von der ersten Meshy-generierten Figur über eine erste Retexturierung (`db64b0b`, „Meshy-Retextur für Chelius-Avatar über alle 10 Animations-USDZs") bis zu einem vollständig neu aufgesetzten, einheitlichen Rig für eine kinoreife Aufwach-Sequenz (`9b8ba3c`, „avatar v2 — cinematic wake-up sequence on a fresh unified rig") und schließlich sichtbaren Entity-Swap-Fixes (`6a4a827`, „fix: visible avatar clips (entity swap), why-driven intros, branded splash“) zog sich die Avatar-Qualität als wiederkehrendes, nie in einem Schritt gelöstes Problem durch fast die gesamte Projektlaufzeit — jede Iteration behob eine sichtbare Symptomklasse (fehlende Animationen, falsche Übergänge, inkonsistentes Rig), ohne dass das Grundproblem „glaubwürdiger, nicht gruseliger 3D-Charakter in Echtzeit-AR" je vollständig als „erledigt" markiert wurde.

Schließlich wurde auch das **Onboarding/Cover-Design** mehrfach überarbeitet: von einer einfachen Splash-Screen-Lösung zu einem „cinematic cover + studio intro" (`6a2583a`), inklusive eines eigens gebauten Nebel-Effekts vor dem 3D-Helden (`CoverFog`, Backlog-Punkt 11) und einer Angleichung des Onboardings an den dunkel-kinematischen Stil (Gradient-Hintergrund, Entfernung einer redundanten Logo-Leiste, da die große Studio-Intro-Sequenz die Partner-Logos bereits prominent zeigt).

---

## 4.5 Was uns wichtig war

Über alle Iterationen hinweg lassen sich vier stabile Werte identifizieren, die *nicht* zur Disposition standen, während fast alles andere (Erzählrahmen, Eingabemodus, Sprache, Expeditionsjahr) verhandelbar war:

**Authentizität statt Behauptung.** Jede historische oder geologische Aussage sollte auf eine Quelle rückführbar sein — sichtbar an der ADR-Kette zum Expeditionsjahr (0003, 0005), am Faktencheck-Dossier (`_overnight-research.md`) und an der expliziten Regel in ADR 0002/0007, unsichere Behauptungen mit einem Provenienz-Hinweis zu kennzeichnen statt sie stillschweigend als Fakt zu präsentieren.

**Lesbarkeit/Klarheit vor Spektakel.** Der über mehrere ADRs (0006, 0009) verhandelte Streit zwischen Tap-Eingabe und physischem Bewegungs-Hammer war im Kern ein Streit zwischen „liest sich zuverlässig auch bei hellem Außenlicht und auf einem öffentlichen Platz" und „fühlt sich körperlich echt an" — gelöst durch eine kontextabhängige, nie erzwungene Priorisierung, nicht durch ein Dogma.

**In-World-AR statt 2D-Menüs.** Der wiederkehrende Grundsatz „so viel wie möglich in AR" (Backlog-Punkt 18, ADR 0012: „~90 % der Erfahrung in AR") zieht sich von der RealityKit-Migration über die AR-first-Umstellung der Collection-Screens (Runde 3) bis zur offenen Frage, ob auch das Notebook eines Tages eine AR-Variante bekommt (Backlog-Punkt 19).

**Naturschutz/Geopark-Regel als erzähltes Prinzip, nicht als Fußnote.** „Lass alle Steine an ihrem Platz" (Kapitel 05.2) ist keine nachträgliche Ethik-Klausel, sondern von Anfang an ins Produktdesign eingebaut: Die gesamte Mining-/Untersuchungsszene ist rein virtuell, es gibt keinen physischen Eingriff ins Geotop, und diese Enthaltsamkeit wird dem Nutzer als Teil der Geschichte vermittelt, nicht als Warnhinweis aufgezwungen.

---

## 4.6 Zeit & Planung

Der Design-Thinking-Prozess fand nicht im luftleeren Raum statt, sondern innerhalb eines von Anfang an geplanten, phasenweisen Zeitplans (siehe `docs/praesentation/gantt.html`, Zeitraum Mai–August 2026, sowie Kapitel 07.1):

| Phase (Gantt-Zeile) | Verantwortlich | Inhalt |
|---|---|---|
| Research & Empathize | gemeinsam | Geopark-Besuch, Kurzinterviews |
| Konzept & Storyboard | gemeinsam | POV/HMW, Ideation, Papier-Storyboard |
| SwiftUI-Prototyp | Johannes | Klickbarer UI-Durchstich |
| AR Vertical Slice | Johannes | ARKit-Kernloop |
| Assets & Sound | Priansh | 3D-Assets, Audio |
| Lokalisierung & Polish | Johannes | Sprache, Feinschliff |
| **Midterm-Präsentation** | gemeinsam | Meilenstein |
| RealityKit-Finalisierung | Johannes | AR-Stack-Migration |
| Feldtest Felsenmeer | gemeinsam | Validierung vor Ort |
| Doku & Trailer | Priansh | Abschlussdokumentation |
| **Finale** | gemeinsam | Abgabe |

Diese Planung wurde nicht einmal aufgestellt und dann stillschweigend ignoriert: Der Gantt wurde im Projektverlauf mindestens einmal explizit erweitert (Commit `f874035`, „extend gantt to 22 july final phase") — ein sichtbares Eingeständnis, dass die ursprüngliche Zeitschätzung angepasst werden musste, sobald die Vertical-Slice- und Migrations-Arbeit realistischer eingeschätzt werden konnte. Die Rollen (Johannes: Entwicklung/AR/technische Assets; Priansh: Recherche/Content/Testing, Kapitel 07.2) sind im Gantt konsequent den einzelnen Zeilen zugeordnet, mit einer bewussten Überlappung bei den gemeinsamen Phasen (Empathize, Midterm, Feldtest, Finale) — Stellen, an denen Entscheidungen laut Kapitel 07.2 immer im Team getroffen wurden, nicht arbeitsteilig delegiert.

Die zwölf Architecture Decision Records (0001–0012, Zeitraum 8. Mai – 18. Juni 2026) bilden dabei eine durchgehende, datierte Entscheidungsspur, die sich mit dem Gantt-Zeitplan deckt: die frühen ADRs (0001–0003) fallen in die Konzeptphase, die mittleren (0005–0007) in den Übergang zum Prototyp/Vertical-Slice, die späten (0008–0012) in den unmittelbaren Vorlauf zum Vertical-Slice-Abschluss und die anschließende Polish-Phase. Die vier Geräte-Testrunden (Kapitel 4.4) schließlich fallen exakt in die im Gantt vorgesehene „Lokalisierung & Polish"- bzw. „RealityKit-Finalisierung"-Phase (1.–5. Juli 2026) — der Zeitplan hat gehalten, auch wenn einzelne Inhalte (Sprache, Erzählrahmen) sich innerhalb der geplanten Fenster mehrfach änderten.

---

## Offene Punkte für die Übernahme ins Hauptkapitel

- Entscheiden, ob 4.0–4.6 als eigenständige neue Unterkapitel ergänzt werden oder Teile von 4.3/4.4 im bestehenden Kapitel ersetzen.
- Die zwei offenen Faktencheck-Punkte (Mineralbestand, Dissertationsthema) sollten vor der endgültigen Abgabe geklärt sein — sie tauchen in diesem Entwurf bewusst als *offene* Punkte auf, nicht als bereits korrigierte Fakten.
- Prüfen, ob die historischen ADR-Dateien (aktuell nur in der Vor-Juli-Git-Historie unter den Commits `2a942f8`/`ec00e9d`/`21788b3` vorhanden, nicht im aktuellen Arbeitsverzeichnis unter `docs/adr/`) wieder ins Arbeitsverzeichnis zurückgeholt werden sollen, damit sie als Anhang zitierfähig sind.
