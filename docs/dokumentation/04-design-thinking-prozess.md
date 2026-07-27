# 04 — Design-Thinking-Prozess

Die Konzeption von CHELIUS folgte dem klassischen Fünf-Phasen-Modell des Design Thinking (Empathize, Define, Ideate, Prototype, Test). Innerhalb der zwei Projektmonate (Mai–Juli 2026) wurden die Phasen bewusst kompakt, aber nicht übersprungen durchlaufen.

## 4.1 Empathize (Anfang Mai 2026)

Am Anfang stand ein gemeinsamer Vor-Ort-Besuch beider Teammitglieder im Felsenmeer. Ziel war es, das Gelände, die Lichtverhältnisse (relevant für spätere AR-Tests), die typische Besucherfrequenz und bestehende Vermittlungsangebote (Infotafeln, Wegweiser) aus erster Hand zu erleben.

Ergänzend führte das Team **sechs informelle Kurzinterviews** (n=6) mit Besucherinnen und Besuchern vor Ort durch — darunter zwei Familien mit Kindern, ein Wanderpaar mittleren Alters und zwei Einzelwanderer. Die Gespräche waren unstrukturiert und dauerten jeweils 3–5 Minuten. Wiederkehrende Beobachtungen:

- Die meisten Befragten konnten nicht benennen, um welche Gesteinsart es sich beim Felsenmeer handelt.
- Kinder liefen aktiv über und zwischen den Blöcken, zeigten aber wenig Interesse an den vorhandenen Infotafeln.
- Mehrere Befragte äußerten Interesse an „mehr Geschichte(n)" zum Ort, ohne dass dies weiter spezifiziert wurde.
- Die vorhandene Beschilderung wurde als „textlastig" und „schnell überlesen" beschrieben.

Diese kleine, nicht repräsentative Stichprobe diente nicht als belastbare empirische Grundlage, sondern als Plausibilitätscheck für die im Team bereits vermutete Kernannahme: Das Wissen ist vorhanden (Tafeln, Broschüren), erreicht die Besucherinnen und Besucher aber nicht.

## 4.2 Define

Aus den Beobachtungen destillierte das Team ein **POV-Statement (Point of View)**:

> „Eine Familie, die das Felsenmeer besucht, braucht eine Art, die Geschichte des Ortes *aktiv zu erleben statt passiv zu lesen*, weil Kinder und Erwachsene gleichermaßen auf Tafeltexte kaum reagieren, aber neugierig auf das Gestein selbst sind."

Daraus wurde die leitende **How-Might-We-Frage** abgeleitet:

> „Wie können wir die Geschichte und Geologie des Felsenmeers so erzählen, dass Besucherinnen und Besucher sie *handelnd* statt *lesend* erfahren — ohne den Ort selbst zu verändern?"

## 4.3 Ideate

Im Ideationsprozess wurden neben dem letztlich umgesetzten AR-Begleiter-Konzept drei Alternativen entwickelt und wieder verworfen:

1. **Reine Audio-Tour:** Ein GPS-getriggerter Audioguide mit erzählerischen Kapiteln entlang eines Rundwegs. Verworfen, weil das Format keine aktive Handlung erlaubt — Nutzende hören zu, tun aber nichts. Die im Empathize-Schritt beobachtete Passivität gegenüber Tafeltexten hätte sich in passivem Zuhören fortgesetzt.
2. **QR-Code-Infotafeln:** Digitale Vertiefung klassischer Tafeln über QR-Codes, die zu Zusatzinhalten (Videos, Fotos) verlinken. Verworfen, weil das Format weiterhin physische Eingriffe in den Naturraum erfordert (neue/ergänzte Tafeln) und keinen erzählerischen Spannungsbogen bietet.
3. **Sammel-Quiz ohne AR:** Eine reine App mit Quizfragen zu Stationen entlang des Wegs, Belohnung durch Punkte/Abzeichen. Verworfen, weil Quizformate Wissen abfragen statt vermitteln — die Grundannahme des Projekts (Erleben vor Abfragen) wäre nicht erfüllt worden, zudem fehlte der emotionale Anker einer Figur.

Den Ausschlag für das **AR-Begleiter-Konzept** gab die Kombination aus drei Faktoren: erstens die Möglichkeit, eine Figur (Karl Chelius) als emotionalen Anker und narrativen Erzähler einzusetzen; zweitens die Chance, durch AR-Interaktion (Suchen, Sammeln, Hämmern, Vergrößern) tatsächliches Handeln statt Konsumieren zu ermöglichen; drittens die Ortsbindung durch GPS-Wanderung, die den realen Besuch des Felsenmeers zur notwendigen Voraussetzung macht — die App ist damit kein Ersatz, sondern eine Verstärkung des Vor-Ort-Erlebnisses.

## 4.4 Prototype

Die Prototyping-Phase verlief in drei Stufen:

1. **Papier-Storyboard** (Mitte Mai): Der komplette Erlebnisbogen — von der ersten Chelius-Begegnung bis zur „Belonging Card" — wurde als Sequenz von Skizzen und Dialogzeilen auf Papier durchgespielt, um Timing und emotionale Beats zu testen, bevor Code geschrieben wurde.
2. **SwiftUI-Prototyp** (Ende Mai): Ein klickbarer Durchstich der reinen UI-Flows (Onboarding, Notebook, HUD) ohne AR-Funktionalität, um Navigationsstruktur und Screen-Übergänge (`AppCoordinator`) früh zu validieren.
3. **AR-Vertical-Slice** (Juni): Integration von ARKit — Plane Detection, Tap-to-Place für Chelius und die Werkzeuge, Shake-Detection als Hammer-Mechanik. Dieser Slice deckt den kompletten Kernloop ab: Chelius-Treffen → Werkzeugsuche → Kartenoffenbarung → Wanderung → Hammer-Minigame → Kristalle.

## 4.5 Test (geplant)

Formale Nutzertests stehen noch aus und sind für die Phase nach dem Midterm (Mitte Juli 2026) vorgesehen. Geplant ist ein **Feldtest direkt im Felsenmeer** mit einer kleinen Gruppe realer Besucherinnen und Besucher (angestrebt: 5–8 Testpersonen unterschiedlichen Alters), bei dem insbesondere GPS-Genauigkeit unter freiem Himmel, AR-Tracking-Stabilität auf unebenem Terrain sowie das Verständnis der Lerninhalte (Abfrage der in Kapitel 02 definierten Lernziele nach Abschluss) überprüft werden sollen. Details hierzu in Kapitel 08 (Ausblick).
