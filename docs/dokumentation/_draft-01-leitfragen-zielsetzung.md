# Entwurf — Leitfragen & Zielsetzung

> **Hinweis:** Dies ist ein Recherche- und Schreib-Entwurf, der die intellektuelle Grundlinie des Projekts vor Kapitel 02 sichtbar machen soll — die Fragen, aus denen die Entscheidungen tatsächlich hervorgegangen sind, nicht nur ihr Ergebnis. Nichts an den bestehenden Kapiteln 00–08 wurde verändert. Grundlage sind `02-problemstellung-zielsetzung.md`, `01-executive-summary.md`, die Entwürfe `_draft-02-03-odenwald-chelius-kontext.md` und `_draft-04-design-thinking-expanded.md` sowie die zwölf ADRs (`docs/adr/0001`–`0012`). Johannes/Priansh prüfen und übernehmen selektiv — z. B. als neues Unterkapitel 02.0 („Leitfragen") vor der bestehenden Problemstellung.

---

## 1. Problemraum

Das Felsenmeer im Lautertal ist eines der bedeutendsten Geotope Deutschlands und Kernstück des UNESCO Global Geopark Bergstraße-Odenwald — ein Ort mit explizitem Bildungsauftrag. Trotzdem bleibt er für die meisten Besucherinnen und Besucher stumm (Kapitel 02.1). Drei strukturelle Gründe verdichten sich zu einem konkreten, greifbaren Problem:

- **Ein schwer lesbares, geschütztes Gelände.** Die geologische Bedeutung des Blockmeers erschließt sich nicht von selbst; klassische Vermittlung (Infotafeln, Broschüren) erreicht gerade die empfänglichsten Zielgruppen — Kinder, Familien — nicht. Gleichzeitig verbietet der Schutzstatus des Geoparks jede zusätzliche physische Infrastruktur (Schilder, Absperrungen, Pfade) im Gelände selbst (Kapitel 02.1; `_draft-02-03`, Abschnitt 1.4).
- **Abstrakte Geowissenschaft.** 340 (bzw. 340–380) Millionen Jahre Gesteinsgeschichte, Wollsackverwitterung, eiszeitliche Freilegung — Fachbegriffe und Zeiträume, die auf einer Tafel mit drei Sätzen abstrakt bleiben, weil kein Vermittlungsformat Zeit, Prozess und Ort erlebbar statt nur beschreibbar macht (Kapitel 02.1).
- **Ein vergessener Landesgeologe.** Karl Chelius (1857–1906), Landesgeologe des Großherzogtums Hessen und Autor des „Geologischen Führers durch den Odenwald" (1905), ist real, fachlich bedeutsam und dokumentiert — aber im öffentlichen Bewusstsein praktisch verschwunden. Genau diese Kombination aus dokumentarischer Tiefe und fehlender Bekanntheit macht ihn zu einem ungenutzten, aber tragfähigen Vermittler-Anker (`_draft-02-03`, Abschnitt 2.2; `_draft-04`, 4.0).

Das Ergebnis: Ein international bedeutsamer, aber unsichtbarer Bildungsauftrag trifft auf eine reale, aber unerzählte Geschichte — zwei ungenutzte Ressourcen, die sich gegenseitig aktivieren lassen, ohne dass der Ort selbst verändert werden muss.

---

## 2. Leitfragen / Crucial Questions

Über die gesamte Projektlaufzeit haben sich acht Leitfragen herauskristallisiert, an denen sich die zentralen Entscheidungen (dokumentiert in den ADRs) unmittelbar festmachen lassen. Sie sind kein nachträglich konstruierter Rahmen, sondern lassen sich in den Entscheidungs-Dokumenten selbst wörtlich oder sinngemäß wiederfinden.

1. **„Wie macht man ein stummes Geotop lesbar, ohne es zu berühren oder zu verändern?"**
   Die Grundspannung des gesamten Projekts (Kapitel 02.1): Vermittlung ohne physischen Eingriff in den Naturraum. Beantwortet durch die Entscheidung, die gesamte Untersuchungs-/Mining-Szene rein virtuell zu halten und die Steward-Ethik „leave no trace" explizit als vermittelten Inhalt zu lehren, nicht nur als Warnhinweis aufzuerlegen (**ADR 0010**, Abschnitt „anti-vandalism steward ethic").

2. **„Wie vermittelt man geologische Tiefenzeit erfahrbar, statt sie nur zu beschreiben?"**
   Die Übersetzungsfrage zwischen Fachwissen und Alltagserfahrung (Kapitel 02.1). Beantwortet durch einen expliziten, wiederholbaren Lernrahmen, der jedem Fundstück dieselbe Struktur gibt — Earth (Entstehung/Zeit), People (menschliche Nutzung), Family (Gesteinsklassifikation) —, statt Wissen als disparate Fakten zu präsentieren (**ADR 0010**).

3. **„Wie wird eine reale historische Figur zum Vermittler, ohne durch bekannte Fakten eingeschränkt oder durch Erfindung unglaubwürdig zu werden?"**
   Die Spannung zwischen historischer Verankerung und künstlerischer Freiheit, die das Team über den gesamten Prozess aktiv verhandelt statt stillschweigend geglättet hat. Sichtbar an der zweistufigen Korrektur des Expeditionsjahres — von der historisch unmöglichen Prämisse 1872 über die defensible, aber nicht verbatim belegte Wahl 1888 zur archivarisch belegten Route Sommer 1895 (**ADR 0003**, **ADR 0005**) — und an der Regel, unsichere Angaben mit einem Provenienz-Hinweis zu kennzeichnen statt sie als Fakt auszugeben (**ADR 0002**, **ADR 0007**; Faktencheck-Dossier `_overnight-research.md`).

4. **„Wird das Wissen erlebt oder nur konsumiert — wo hört Vermittlung auf und wo fängt bloße Spielerei an?"**
   Die Ausgangsfrage aus Empathize/Define, die jede Idee gegen den Maßstab „Handeln statt Lesen" prüfte. Sie führte zur Verwerfung einer reinen Audio-Tour und eines Sammel-Quiz ohne AR (`_draft-04`, 4.3) sowie zu einem expliziten Anti-Gamification-Katalog, der Level-Up-Sprache, Achievement-Badges und Spring-Bounce-Belohnungsanimationen verbietet (**ADR 0002**, Abschnitt „anti-generic patterns").

5. **„Wie präsent darf die Begleitfigur sein, ohne die Illusion oder das gestalterische Register zu brechen?"**
   Die am längsten verhandelte Frage des Projekts, durchlaufen in vier aufeinanderfolgenden Konvergenzstufen: vollständig unsichtbar mit sechsteiligem Breadcrumb-Vokabular (**ADR 0002**, **ADR 0007**) → nur als 2D-Illustration an Intro/Outro (**ADR 0008**) → 3D-Figur nur als Failsafe nach 60 Sekunden Stillstand (**ADR 0011**) → durchgehend präsente 3D-Begleitfigur, die von Anfang an trifft und führt (**ADR 0012**). Jede Stufe wurde begründet verworfen, bevor die nächste beschlossen wurde — keine Planlosigkeit, sondern eine in Etappen vollzogene Antwort auf dieselbe Frage.

6. **„Welche Eingabeform macht die Untersuchung des Steins körperlich glaubwürdig, ohne in der Öffentlichkeit unangemessen zu wirken?"**
   Der verhandelte Streit zwischen „liest sich zuverlässig auch bei hellem Außenlicht und auf einem öffentlichen Platz" (Tap-Rhythmus) und „fühlt sich körperlich echt an" (Bewegungs-Hammer). Zunächst kontextabhängig gelöst — Tap primär auf dem Mensa-Vorplatz, Bewegung primär am finalen Felsenmeer-Standort (**ADR 0006**, **ADR 0009**) —, dann mit dem Erzählpivot zugunsten der körperlichen Geste für beide Kontexte entschieden, mit Tap-Rhythmus als stiller Barrierefreiheits-Rückfalloption (**ADR 0012**).

7. **„Wie hält man Naturschutz und Interaktion zusammen, statt sie gegeneinander auszuspielen?"**
   Die Frage, ob eine App, die zum Handeln auffordert, den geschützten Ort dabei unbeabsichtigt zu einem Abenteuerspielplatz macht. Beantwortet durch zwei getrennte, aber zusammenhängende Entscheidungen: Alle Testfunktionen, die eine physische Anwesenheit am Standort simulieren (Room Mode), bleiben strikt auf den Debug-Modus beschränkt und dürfen nie in einen Produktions-Build gelangen (**ADR 0001**, „must never reach a production build path"); und die In-App-Regel, dass am realen Felsenmeer das Telefon weggelegt wird und nur beobachtet wird, ist selbst gelehrter Inhalt, kein Disclaimer (**ADR 0010**).

8. **„Trägt jedes Feature bis zur Abgabe — und was passiert, wenn nicht?"**
   Die Realitätsfrage, die insbesondere in der Schlussphase (Geräte-Tests, Backlog) jede Ambition gegen die verbleibende Zeit eines Zwei-Personen-Teams abwog. Beantwortet durch ein wiederkehrendes Prinzip der **kontrollierten Rückfallstufe** statt Blockade: Ist der Chelius-3D-Rig nicht rechtzeitig fertig, degradiert die Eröffnungsszene geräuschlos zu 2D-Kunst mit Voice-over statt den Code neu zu schreiben (**ADR 0012**, Risiko-Abschnitt); ist der Failsafe-Avatar nicht rechtzeitig fertig, fällt die 60-Sekunden-Stufe auf die bereits vorhandene 90-Sekunden-Ribbon-Lösung zurück, ohne Codeänderung (**ADR 0011**, „graceful degradation — no code change needed").

---

## 3. Zielsetzung

### 3.1 Lernziele (deckungsgleich mit Kapitel 02.3)

Nach Abschluss der Erfahrung sollen Nutzende in der Lage sein:

1. **Gesteinserkennung** — Melaquarzdiorit im Gelände visuell wiederzuerkennen.
2. **Prozessverständnis** — zu erklären, warum das Felsenmeer existiert (variszische Gebirgsbildung, Wollsackverwitterung, eiszeitliche Freilegung).
3. **Mineralbestimmung** — die Hauptminerale des Gesteins unter der virtuellen Lupe zu benennen (Feldspat, Quarz, Hornblende, Biotit — vorbehaltlich der noch offenen Prüfung Biotit/Pyroxen, siehe `_draft-02-03`, Abschnitt 1.2/2.3).
4. **Kulturhistorischer Bonus** — einen Bezug zwischen dem Felsenmeer, den römischen Werkplätzen und der Riesensäule herzustellen.

Strukturell gerahmt sind diese vier Lernziele durch das Earth/People/Family-Schema aus **ADR 0010** — jedes Lernziel lässt sich einer der drei Fragen zuordnen (Earth: 1–2; Family: 3; People: 4).

### 3.2 Erlebnisziele

- **Handeln statt Lesen.** Wissen wird erarbeitet (suchen, wandern, aufschlagen, untersuchen), nicht konsumiert (Leitfrage 4).
- **Curiosity Transfer als Erfolgskriterium.** Das ursprünglich für das „Follow him"-Framing formulierte Erfolgskriterium — die Erfahrung ist erfolgreich, wenn Nutzende danach von sich aus „Karl Chelius" oder „Felsenmeer Lautertal" nachschlagen (**ADR 0002**) — bleibt auch nach dem Pivot zur präsenten Begleitfigur (ADR 0012) der intellektuelle Maßstab für den Abschluss der Erfahrung.
- **Emotionale Verankerung durch eine Figur, nicht durch Punkte.** Der Anti-Gamification-Katalog (**ADR 0002**) und die Ablehnung eines reinen Sammel-Quiz (`_draft-04`, 4.3) stellen sicher, dass die Motivation aus der Beziehung zu Chelius kommt, nicht aus Belohnungsmechanik.
- **Zugänglichkeit ohne Vorwissen.** Zielgruppen sind Familien mit Kindern, Wanderer ohne geologisches Vorwissen und Schulklassen — bewusst nicht das Fachpublikum (Kapitel 02.4).

### 3.3 Technische Ziele

- Ein AR-Erlebnis, das „wie ein Produkt mit ~500.000 € Produktionsbudget" wirkt — hochwertig, charaktergeführt, nicht wie eine poetische Schnitzeljagd (**ADR 0012**, Qualitätsmaßstab).
- Ein robuster AR-Stack (RealityKit, People- und LiDAR-Scene-Mesh-Occlusion), der eine reale, live vorgeführte Demo unter Außenlichtbedingungen und auf einem öffentlichen Platz zuverlässig trägt (`_draft-04`, 4.2b; `ios/CLAUDE.md`).
- Eine Eingabelösung (Bewegungs-Hammer/Tap-Rhythmus), die unter beiden Einsatzkontexten — Mensa-Demo und Felsenmeer-Feldeinsatz — funktioniert, ohne Codeverzweigung auf Eingabemethode-Ebene (**ADR 0006**, **ADR 0009**).
- Ein Notizbuch als zentraler, jederzeit erreichbarer 2D-Hub, während ~90 % der Erfahrung in AR stattfindet (**ADR 0012**).

### 3.4 Erfolgskriterien

- Nutzende können nach der Erfahrung die vier Lernziele (3.1) korrekt wiedergeben.
- Nutzende zeigen nach dem Outro Anzeichen von Curiosity Transfer (eigenständiges Nachschlagen).
- Die Demo läuft auf einem realen iPhone unter realen Lichtbedingungen stabil durch — verifiziert über vier dokumentierte Geräte-Testrunden (`_draft-04`, 4.4).
- Kein Feature verletzt die Naturschutz-/Steward-Regel (Leitfrage 7, ADR 0001, ADR 0010).

---

## 4. Abgrenzung / Scope

CHELIUS ist bewusst **kein**:

- **Ersatz für eine geführte Wanderung oder eine wissenschaftliche Publikation** (Kapitel 02.4) — Vollständigkeit wird der emotionalen Zugänglichkeit und Merkfähigkeit untergeordnet.
- **Angebot für Fachpublikum** — die App ist niedrigschwellig für Familien, Wanderer ohne Vorwissen und Schulklassen konzipiert, nicht für geologische Expert:innen (Kapitel 02.4).
- **Reine Audio-Tour oder Infotafel-Ersatz mit QR-Codes** — beide wurden im Ideate-Schritt verworfen: die Audio-Tour wegen Passivität, die QR-Infotafeln wegen physischem Eingriff in den Naturraum (`_draft-04`, 4.3).
- **Sammel-/Quiz-Mechanik ohne emotionalen Anker** — verworfen, weil Abfragen statt Vermitteln dem Grundprinzip „Handeln statt Lesen" widersprach (`_draft-04`, 4.3).
- **Ein mehrstufiges Vier-Fundort-Sammelsystem** — die ursprüngliche Belonging→Specimen-Architektur mit vier Fundstellen plus Meisterfund (ADR 0002) wurde mit dem Erzählpivot auf drei gefundene Werkzeuge plus einen einzigen, dafür tiefer ausgearbeiteten Meisterstein reduziert (**ADR 0012**).
- **Ein physischer Eingriff in den Geotop** — die gesamte Mining-/Untersuchungsszene ist rein virtuell; es gibt keine reale Veränderung am Felsenmeer selbst (**ADR 0010**).
- **Eine Produktionsfunktion mit Standort-Simulation** — Room Mode (virtuelle Fundort-Koordinaten für Indoor-Tests) ist ausdrücklich ein reines Debug-Feature und darf nie in einen öffentlichen Build gelangen (**ADR 0001**).
- **Eine biografisch vollständige Chelius-Erzählung** — offene Faktenfragen (Mineralbestand Biotit/Pyroxen, exaktes Dissertationsthema, Ko-Autorschaft mit Gustav Klemm) werden transparent als ungeklärt markiert statt stillschweigend geglättet oder erfunden (`_draft-02-03`, Abschnitt 2.3; Faktencheck-Dossier `_overnight-research.md`).
- **Ein fertiges, an den Endstandort ausgeliefertes Produkt** — die vorliegende Fassung ist ein Mensa-Plaza-Demonstrator; die finale Felsenmeer-Bindung (reale GPS-Koordinaten, Feldtest vor Ort) ist als offener, geplanter Schritt markiert, nicht als abgeschlossen (Kapitel 07; `_draft-04`, 4.6).

---

## Offene Punkte für Johannes/Priansh

1. Prüfen, ob dieser Entwurf als neues Unterkapitel 02.0 („Leitfragen") vor die bestehende Problemstellung gesetzt wird, oder als eigenständiges Vorwort-Kapitel dient.
2. Die acht Leitfragen sind bewusst aus den ADRs abgeleitet — bei einer Kürzung auf 5–6 Fragen für die Endfassung sollten Leitfrage 5 (Präsenz der Figur) und Leitfrage 3 (historische Verankerung) auf jeden Fall erhalten bleiben, da sie die am dichtesten dokumentierten Entscheidungsketten tragen.
3. Die unter 3.1 wiederholte Mineralbestand-Unsicherheit (Biotit vs. Pyroxen) sollte vor der Abgabe geklärt sein — sie erscheint hier bewusst weiterhin als offen, nicht als bereits korrigiert.
