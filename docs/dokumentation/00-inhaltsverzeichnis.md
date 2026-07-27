# CHELIUS — Projektdokumentation

**Ein AR-Erlebnis im Felsenmeer (Lautertal, UNESCO Global Geopark Bergstraße-Odenwald)**

Elective-Projekt „P4"
Team: Johannes Jaissle & Priansh Jangley
Projektzeitraum: Mai 2026 – laufend (Stand: Juli 2026)

---

## Inhaltsverzeichnis

| Kapitel | Titel | Kurzbeschreibung |
|---|---|---|
| 01 | [Executive Summary](01-executive-summary.md) | Kompakter Überblick über Idee, Ziel, Umsetzung und Stand des Projekts |
| 02 | [Problemstellung & Zielsetzung](02-problemstellung-zielsetzung.md) | Warum Geotope für Laien „stumm" bleiben, und wie CHELIUS das ändert |
| 03 | [Recherche](03-recherche.md) | Geologie des Felsenmeers, Karl Chelius als historische Figur, Zielgruppen, verwandte Arbeiten |
| 04 | [Design-Thinking-Prozess](04-design-thinking-prozess.md) | Empathize–Define–Ideate–Prototype–Test, gemappt auf die Projektlaufzeit |
| 05 | [Sustainable Development Goals](05-sustainable-development-goals.md) | Begründung von SDG 4, SDG 11.4 und SDG 15 mit konkretem App-Bezug |
| 06 | [Technische Umsetzung](06-technische-umsetzung.md) | Architektur, AR-Features, Asset-Pipeline, Persistenz |
| 07 | [Projektmanagement](07-projektmanagement.md) | Meilensteine, Rollenverteilung, eingesetztes Tooling |
| 08 | [Ausblick](08-ausblick.md) | Feldtest, RealityKit-Migration, Mehrsprachigkeit, Skalierung auf weitere Geotope |

---

## Kurzprofil des Projekts

CHELIUS ist eine iOS-Augmented-Reality-Anwendung, die Besucherinnen und Besucher des Felsenmeers im Lautertal (Odenwald) auf eine geführte Entdeckungsreise mitnimmt. Im Zentrum steht der historische Geologe **Karl Chelius** (1857–1906), der in der App künstlerisch in das Jahr 1888 versetzt wird und den Nutzenden in AR begegnet. Gemeinsam mit ihm werden Werkzeuge gesucht, ein Melaquarzdiorit-Block per GPS-Wanderung aufgesucht, im Minigame „erforscht" (Hammerschlag) und unter der virtuellen Lupe im Detail untersucht.

**Leitsatz des Projekts:**

> „Menschen sollen aus Stein wieder Geschichte lesen können."

Nach Abschluss der Erfahrung soll ein Nutzer oder eine Nutzerin Melaquarzdiorit im Gelände wiedererkennen und erklären können, warum das Felsenmeer existiert — von der variszischen Gebirgsbildung vor rund 340 Millionen Jahren über die Wollsackverwitterung bis zum eiszeitlichen Blockmeer, inklusive der unter der 10-fach-Lupe sichtbaren Minerale Feldspat, Quarz, Hornblende und Biotit. Als Bonus-Wissen vermittelt die App einen Bezug zu den römischen Werkplätzen und der Riesensäule im Felsenmeer.

**Technologie-Stack:** SwiftUI, ARKit (Migration zu RealityKit in Arbeit), SceneKit, USDZ-3D-Assets, Meshy AI für Avatar-Generierung.

---

*Diese Dokumentation entstand im Rahmen des Elective-Moduls „P4" und wird mit fortschreitendem Projektstand aktualisiert.*
