# 01 — Executive Summary

## Die Idee

Das Felsenmeer im Lautertal (UNESCO Global Geopark Bergstraße-Odenwald) ist eines der eindrucksvollsten Geotope Deutschlands: ein tausendjähriges Blockmeer aus Melaquarzdiorit, entstanden aus einem 340 Millionen Jahre alten Magmakörper der variszischen Gebirgsbildung. Für die meisten Besucherinnen und Besucher bleibt dieser geologische Reichtum jedoch unsichtbar — Steine sind Steine, solange niemand ihre Geschichte erzählt.

**CHELIUS** ist eine iOS-Augmented-Reality-App, die genau hier ansetzt. Sie lässt den historischen Landesgeologen **Karl Chelius** (1857–1906) in AR wieder auferstehen — künstlerisch versetzt in das Jahr 1888, in dem er tatsächlich im Odenwald kartierte. Chelius begegnet den Nutzenden direkt am Felsenmeer, erzählt in drei kurzen Dialogzeilen von seiner Forschung und bittet um Hilfe: Sein Hammer und seine Lupe sind zwischen den Felsen verloren gegangen. Die Nutzenden suchen beide Werkzeuge in AR, erhalten ein digitales Feldbuch, wandern per GPS-Führung zu einem realen Melaquarzdiorit-Block, schlagen ihn im AR-Minigame auf und untersuchen die freigelegten Kristalle unter einer virtuellen Lupe.

## Ziel

> „Menschen sollen aus Stein wieder Geschichte lesen können."

Konkret bedeutet das: Nach der rund 20–30-minütigen Erfahrung soll eine Besucherin oder ein Besucher Melaquarzdiorit im Gelände wiedererkennen, benennen können, warum das Felsenmeer entstanden ist (Gebirgsbildung, Wollsackverwitterung, eiszeitliches Blockmeer), und welche Minerale — Feldspat, Quarz, Hornblende, Biotit — das Gestein zusammensetzen. Als Bonus-Erkenntnis vermittelt die App einen Bezug zu den römischen Werkplätzen und der Riesensäule, die im Felsenmeer bis heute liegen.

## Umsetzung

Technisch basiert CHELIUS auf **SwiftUI** für die Interface-Schicht, **ARKit** für Plane Detection und Objektplatzierung (eine Migration zu **RealityKit** mit People Occlusion und Grounding Shadows ist in Arbeit) sowie **SceneKit** für 3D-Rendering von Werkzeugen und Chelius-Avatar. Der Avatar und seine Animationsclips wurden mit Meshy AI generiert und als USDZ-Dateien eingebunden. Der App-Flow führt linear von Splash über Onboarding, die erste Chelius-Begegnung, die Werkzeugsuche, die Kartenoffenbarung, die GPS-Wanderung, das Hammer-Minigame bis zur „Belonging Card" als emotionalem Abschluss — flankiert von einem jederzeit zugänglichen Notizbuch als zentralem Hub.

## Stand & Team

Das Projekt wird von **Johannes Jaissle** (Entwicklung, AR, technische Assets) und **Priansh Jangley** (Recherche, Inhalte, Testing) seit Anfang Mai 2026 entwickelt. Nach zwei Monaten liegt ein funktionsfähiger Vertical Slice vor: Der komplette Kernloop von der Chelius-Begegnung bis zu den Kristallen ist spielbar. Offen sind vor allem die vollständige deutsche Lokalisierung, automatisch befüllte Field Notes, eine Abschluss-Szene nach dem Kristallfund sowie der geplante Feldtest direkt im Felsenmeer. Das Projekt läuft bis zum Finale weiter, mit einem Zwischenstand (Midterm) Mitte Juli 2026.

## Warum es zählt

CHELIUS verbindet außerschulisches, ortsgebundenes Lernen mit einer non-invasiven Vermittlungsform: Kein Stein wird bewegt, keine Infotafel installiert — das Wissen entsteht digital, am authentischen Ort, und bleibt der Natur- und Kulturlandschaft des Geoparks vollständig erhalten. Damit positioniert sich das Projekt an der Schnittstelle von Bildungstechnologie, Denkmal- und Naturschutz und regionaler Identität.
