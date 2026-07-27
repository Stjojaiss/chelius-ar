# 07 — Projektmanagement

## 7.1 Meilensteine

Das Projekt ist in fünf aufeinanderfolgende Phasen gegliedert, die sich über den Zeitraum von Anfang Mai bis in den Juli 2026 erstrecken:

| Zeitraum | Phase | Kerninhalt |
|---|---|---|
| 5.–16. Mai 2026 | **Konzept** | Geopark-Besuch, Kurzinterviews, POV/HMW-Statement, Ideation, Konzeptentscheidung für AR-Begleiter |
| 19. Mai – 13. Juni 2026 | **Prototyp** | Papier-Storyboard, klickbarer SwiftUI-Prototyp, erste Architekturentscheidungen (`AppCoordinator`, `ProgressStore`) |
| 16.–30. Juni 2026 | **Vertical Slice** | Vollständiger AR-Kernloop spielbar: Chelius-Begegnung, Werkzeugsuche, GPS-Wanderung, Hammer-Minigame, Lupen-Phase |
| 1.–4. Juli 2026 | **Polish & Lokalisierung** | Deutsche Übersetzung aller Dialoge, Feinschliff HUD/Notebook, Bug-Fixing |
| Mitte Juli 2026 | **Midterm** | Zwischenpräsentation des Standes gegenüber Betreuung/Kurs |
| danach | **Feldtest & Finale** | Test im Felsenmeer, RealityKit-Migration, finale Abgabe |

Diese Meilensteinplanung ist bewusst iterativ angelegt: Die Vertical-Slice-Phase folgte unmittelbar auf den Prototyp, sodass architektonische Fehlentscheidungen aus der Prototyp-Phase (z. B. Navigationsstruktur) frühzeitig sichtbar wurden und korrigiert werden konnten, bevor AR-spezifischer Code darauf aufbaute.

## 7.2 Rollenverteilung

Das zweiköpfige Team teilte die Verantwortlichkeiten entlang der Stärken der beiden Mitglieder auf, mit bewusster Überlappung an den inhaltlichen Schnittstellen:

**Johannes Jaissle** — Entwicklung, AR, technische Assets
- Gesamte SwiftUI-/ARKit-/SceneKit-Implementierung
- Architektur (`AppCoordinator`, Services-Schicht, Persistenz)
- Integration und Anpassung der 3D-Assets (USDZ-Einbindung, Animationssteuerung, Tool-Idle-Spin-Pattern)
- Bug-Fixing und Performance (u. a. `ToolSceneView`-Optimierung für mehrere gleichzeitige SCNViews)

**Priansh Jangley** — Recherche, Content, Testing
- Geologische und historische Recherche (Felsenmeer, Karl Chelius)
- Dialogtexte und Content-Struktur (Field Notes, Zitate, Notebook-Inhalte)
- Nutzerinterviews in der Empathize-Phase
- Manuelles Testing der App-Flows und Sammlung von Bug-Reports

Diese Aufteilung ist als Arbeitsschwerpunkt, nicht als starre Grenze zu verstehen — inhaltliche Entscheidungen (etwa zur Dramaturgie der Chelius-Dialoge) wurden im Team gemeinsam getroffen.

## 7.3 Tooling

| Tool | Einsatzzweck |
|---|---|
| **Xcode 16** | Primäre Entwicklungsumgebung, Build & Simulator-Testing |
| **Claude Code** | KI-Pair-Programmer für Implementierung, Refactoring und schnelle Typ-Checks während der Entwicklung |
| **Meshy AI** | Generierung des Chelius-3D-Avatars inkl. Animationsclips |
| **Blender** | Nachbearbeitung, Retexturierung und Optimierung der USDZ-Assets |
| **GitHub** | Versionsverwaltung, Zusammenarbeit zwischen den beiden Teammitgliedern |

Der Einsatz von Claude Code als KI-Pair-Programmer erlaubte es dem Team, trotz begrenzter Kapazität (zwei Personen, zwei Monate) sowohl an der AR-Implementierung als auch an Content und Polish parallel zu arbeiten, indem repetitive Implementierungsaufgaben (z. B. HUD-Anpassungen, Sound-Integration, Datenmodell-Erweiterungen) beschleunigt wurden.
