# 06 — Technische Umsetzung

## 6.1 Architektur

CHELIUS ist als natives iOS-Projekt in **SwiftUI** umgesetzt (Xcode 16, Deployment Target iOS 17+), ergänzt um **ARKit** für die AR-Session und **SceneKit** für das 3D-Rendering der Werkzeuge und der Chelius-Figur. Das Xcode-Projekt liegt unter `CHELIUS/CHELIUS.xcodeproj`.

Die Architektur folgt einem klaren Trennungsprinzip aus Koordination, Diensten (Services) und Views:

| Ebene | Datei | Verantwortung |
|---|---|---|
| Koordination | `App/AppCoordinator.swift` | Zentraler Navigationszustand, `resumeFromProgress()`, sämtliche Screen-Übergänge |
| Routing | `App/RootView.swift` | Screen-Router als `switch` über `coord.screen` |
| AR-Dienst | `Services/ARSceneController.swift` | `@MainActor`-Klasse, verwaltet ARKit-Session, Chelius-Spawn sowie Stein-/Werkzeugplatzierung |
| Persistenz | `Services/ProgressStore.swift` | Speichert `GameProgress` als JSON im Documents-Verzeichnis |
| Audio | `Services/SoundEngine.swift` | Zentrales Sound-Playback über semantische Keys (`SoundEngine.shared.play("key")`) |
| Sensorik | `Services/DeviceMotionService.swift` | Shake-Erkennung für die Hammer-Treffer-Mechanik |

Der **Experience-Flow** ist linear und in `AppCoordinator` als Zustandsmaschine abgebildet: Splash → Onboarding → Permissions → GeoparkAgreement → IntroCutscene → CheliusMeeting (AR) → optional Notebook → ARToolFinder (Hammer) → ARToolFinder (Lupe) → MapReveal → WalkingToStone (GPS) → HammerMinigame (AR) → BelongingCard → Outro/Gallery. Das **Notizbuch** (`Views/NotebookView.swift`) ist davon losgelöst jederzeit über das rechtsseitige `ToolkitHUDView` erreichbar und fungiert als zentrales Menü und Fortschrittsübersicht (Journey-Timeline, Werkzeug-Sammlung, Field Notes).

## 6.2 AR-Features

**Plane Detection & Tap-to-Place:** Beim Betreten der AR-Phasen (Chelius-Begegnung, Werkzeugsuche, Hammer-Minigame) erkennt ARKit horizontale Ebenen (Boden), auf denen Chelius, Werkzeuge und der Melaquarzdiorit-Stein per Tap platziert werden. Für den Chelius-Avatar wird die Position über einen `SCNTransformConstraint.positionConstraint(inWorldSpace: true)` fixiert, um ein unbeabsichtigtes „Teleportieren" der Figur bei Tracking-Korrekturen zu verhindern — ein während der Entwicklung identifizierter und behobener Bug.

**Shake-Detection als Hammer-Mechanik:** Statt eines virtuellen Buttons wird der Hammerschlag im `HammerMinigameView` über `DeviceMotionService` durch tatsächliches Schütteln des Geräts ausgelöst — eine bewusste Entscheidung, die physische Handlung (nicht nur Antippen) mit der virtuellen Aktion koppelt und die Immersion erhöht.

**Digitalzoom-Lupe:** Die Lupen-Phase (nach dem Hammerschlag, inline im selben AR-Session-Kontext wie das Minigame) simuliert eine 10-fache Vergrößerung, um die im Gestein enthaltenen Minerale (Feldspat, Quarz, Hornblende, Biotit) sichtbar und benennbar zu machen.

**Tool-Idle-Animation (Pattern):** Für die schwebenden 3D-Icons im HUD und in AR wird konsequent ein Container/Spinner-Pattern verwendet — ein äußerer `SCNNode` („Spinner") trägt die `CABasicAnimation` für die Y-Achsen-Rotation, ein innerer Kind-Node trägt die `eulerAngles`-Ausrichtung des USDZ-Modells. Diese Trennung wurde nötig, weil `CABasicAnimation` bei direkter Anwendung auf denselben Node die `eulerAngles`-Werte überschreibt.

**Geplante RealityKit-Migration:** Der aktuelle ARKit/SceneKit-Stack soll perspektivisch durch **RealityKit** ersetzt werden, primär um **People Occlusion** (realistische Verdeckung virtueller Objekte durch reale Personen) und **Grounding Shadows** (physikalisch plausible Schattenwürfe der virtuellen Objekte auf dem realen Boden) zu erreichen — beides Features, die die visuelle Kohärenz zwischen realem Felsenmeer und virtuellen Elementen deutlich erhöhen würden.

## 6.3 Asset-Pipeline

**Chelius-Avatar:** Der 3D-Avatar wurde mit **Meshy AI** generiert und anschließend retexturiert, um ein für 1888 plausibles, aber leicht stilisiertes Erscheinungsbild zu erzielen. Der Avatar liegt als USDZ-Datei mit einer Reihe eigenständiger Animationsclips vor (u. a. `Meshy_AI_Animation_Wake_Up_and_Look_Up`, `Stand_and_Chat`, `Shrug`, `Talk_with_Left_Hand_on_Hip`, `Formal_Bow`, `Walking`, `Discuss_While_Moving`), die situativ passend zu den jeweiligen Dialogzeilen und Handlungsmomenten abgespielt werden.

**Werkzeug- und Umgebungs-Assets:** Hammer (`Hammer.usdz`), Lupe (`lupe.usdz`) und Notizbuch (`Notebook chelius.usdz`) liegen als eigenständige USDZ-Modelle vor und werden sowohl in AR (größere Skalierung, z. B. 0.08 für den Hammer) als auch im HUD (kleinere Skalierung, z. B. 0.10) mit jeweils angepassten `eulerAngles` verwendet. Der Stein im Hammer-Minigame (`melaquarzdiorite.usdz`) wird über einen dedizierten `StoneGeometryBuilder` in die Szene eingebracht.

**Audio-Pipeline:** Vorhandene Sounds (`creatorshome-pickaxe-blow-333695.mp3` für Hammerschläge, `collect sound.mp3` für Sammel-Events, sowie `score-main.m4a`/`outro.m4a` als Hintergrundmusik) werden über den `SoundEngine`-Dienst mit semantischen Schlüsseln (`"pickaxe"`, `"collect"`) abgespielt. Eine Reihe weiterer, noch zu synthetisierender oder zu beschaffender Sounds (Platzierungs-Sound, Tool-Highlight, Steinbruch, Kristall-Schimmern, Chelius' erstes Erscheinen) ist als offener Punkt dokumentiert und für die Polish-Phase vorgesehen.

## 6.4 Persistenz

Der Spielfortschritt wird in `GameProgress` (siehe `Models/GameProgress.swift`) modelliert — u. a. mit einer `ExperiencePhase`-Enumeration für die aktuelle Flow-Position und einem `Set<String>` (`collectedToolIDs`) für bereits gefundene Werkzeuge. `ProgressStore.shared` persistiert diesen Zustand als JSON-Datei im Documents-Verzeichnis des Geräts und erlaubt darüber die Wiederaufnahme einer unterbrochenen Session über `AppCoordinator.resumeFromProgress()` — relevant etwa, wenn eine GPS-Wanderung zum Stein über mehrere Minuten unterbrochen und später fortgesetzt wird.
