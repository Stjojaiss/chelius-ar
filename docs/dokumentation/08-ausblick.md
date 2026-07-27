# 08 — Ausblick

Nach Abschluss des Vertical Slice und der laufenden Polish- und Lokalisierungsphase stehen für CHELIUS vier größere Entwicklungslinien an, die über den Midterm-Termin Mitte Juli 2026 hinaus bis zum Finale bearbeitet werden.

## 8.1 Feldtest im Felsenmeer

Der wichtigste nächste Schritt ist die Validierung der App unter realen Bedingungen direkt am Felsenmeer — bislang wurde primär im Simulator und in kontrollierten Testumgebungen entwickelt. Der geplante Feldtest soll insbesondere folgende Fragen beantworten:

- **GPS-Genauigkeit:** Funktioniert die Navigation zum Melaquarzdiorit-Block unter dem teilweise dichten Baumbestand des Odenwalds zuverlässig, oder treten Signalverluste auf, die eine Fallback-Lösung (z. B. visuelle Landmarken) erfordern?
- **AR-Tracking auf unebenem Terrain:** Bleibt die Plane Detection auf dem unregelmäßigen, teils moosbewachsenen Blockmeer-Untergrund stabil, oder „springen" platzierte Objekte?
- **Lerneffekt:** Können Testpersonen nach Abschluss der Erfahrung die in Kapitel 02 definierten Lernziele (Gesteinserkennung, Prozessverständnis, Mineralbestimmung) tatsächlich wiedergeben?
- **Nutzungsdauer im Freien:** Wie verhält sich Akkulaufzeit und Gerätetemperatur bei durchgehender AR-/GPS-Nutzung über 20–30 Minuten im Sommer?

## 8.2 RealityKit-Finalisierung

Die begonnene Migration von ARKit/SceneKit zu **RealityKit** soll abgeschlossen werden, mit besonderem Fokus auf **People Occlusion** (damit reale Personen virtuelle Objekte wie Chelius korrekt verdecken können) und **Grounding Shadows** (physikalisch plausible Schattenwürfe virtueller Objekte auf dem realen Boden). Beide Features adressieren direkt die visuelle Kohärenz zwischen Chelius/Werkzeugen und dem realen Felsenmeer und dürften den wahrgenommenen Realismus der App spürbar erhöhen.

## 8.3 Mehrsprachigkeit

Aktuell liegt der Fokus auf der vollständigen deutschen Lokalisierung (siehe offene TODOs: Chelius-Dialoge, ARToolFinder-Zitate, MapReveal-Texte). Für die Zeit nach dem Finale ist eine **englische Übersetzung** angedacht, um die App auch internationalen Gästen des Geoparks Bergstraße-Odenwald zugänglich zu machen — ein relevanter Aspekt angesichts der touristischen Bedeutung der Region.

## 8.4 Skalierung auf weitere Geotope

Die Grundarchitektur von CHELIUS (Begleitfigur, Werkzeugsuche, GPS-Wanderung zu einem Zielobjekt, AR-Untersuchung, Notizbuch als Fortschritts-Hub) ist bewusst so gebaut, dass sie sich prinzipiell auf **weitere Geotope im UNESCO Global Geopark Bergstraße-Odenwald** übertragen ließe — etwa andere Aufschlüsse, Steinbrüche oder erdgeschichtlich bedeutsame Orte der Region. Eine solche Erweiterung würde aus der App ein Format statt eines Einzelprodukts machen: ein wiederverwendbares Vermittlungsmuster für „stumme" Orte, die eine Geschichte zu erzählen haben. Diese Skalierungsperspektive ist derzeit nicht Teil des Kernprojekts, wird aber als naheliegende Weiterentwicklung mitgedacht.
