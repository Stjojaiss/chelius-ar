# CHELIUS — Full Canva Design Brief & Research Dossier

Everything Canva Design (or any AI design tool) needs to build the presentation without
inventing facts. Copy sections directly into prompts as needed.

---

## 1. RESEARCH DOSSIER — verified facts, use these exact claims only

### Karl Chelius (the real historical figure)

Karl Gustav Ludwig Robert Chelius, born 9 April 1857 in Langenschwalbach (today Bad
Schwalbach), died 5 January 1906 in Darmstadt. Real, documented Hessian geologist —
verified independently via German Wikipedia, LAGIS Hessen, and Kalliope-Verbund archival
records (not invented).

- Studied geology 1877–1882 in Gießen and Marburg. Doctoral dissertation: "Die Quarzite und
  Schiefer am Ostrand des rheinischen Schiefergebirgs und deren Umgebung" (Marburg, 1881/82).
- 1888: joined the Geological State Institution (Geologisches Landesamt) of the Grand Duchy
  of Hesse in Darmstadt as an assistant under Lepsius — the start of his Odenwald field work.
- 1891: appointed Landesgeologe (State Geologist) of the Grand Duchy of Hesse.
- 1894: appointed associate professor (ao. Professor) of mineralogy at TH Darmstadt (today TU
  Darmstadt).
- 1892: first scientific description of "Beerbachit" (a rock type from the Melibocus granite
  massif) — "Das Granitmassiv des Melibocus und seine Ganggesteine," Notizblatt IV. Folge,
  Heft 13.
- 1902: appointed Oberbergrat.
- 1905: published "Geologischer Führer durch den Odenwald" (Stuttgart: Hobbing & Büchle) — a
  real hiking/field guide to the same region the app covers.
- Died 1906 in Darmstadt; last work "Grundzüge der Bergbaukunde" published posthumously.
- Mapped multiple sheets of the Geologische Karte von Hessen 1:25.000 (Blatt 6117 Darmstadt
  1891, Blatt 6219 Brensbach 1897, and others), 1888–1905.
- No surviving photograph of Chelius is confirmed to exist (verified via Kalliope-Verbund
  authority record search). Do not use any photograph captioned as "Chelius" unless its
  provenance can be verified — treat any such image as unverified/likely misattributed.
- Surviving primary sources: 67 letters + 8 sheets/postcards, held at Universitätsbibliothek
  Heidelberg (63 letters + 6 postcards to petrographer Harry Rosenbusch, 1885–1905),
  Universitätsbibliothek Freiburg (2 letters to Christian Regelmann, 1897/98), and Bayerische
  Staatsbibliothek München (2 letters to crystallographer Paul von Groth, 1889/1896).

### The Felsenmeer (Lautertal, Odenwald) — geology

- A "Blockmeer" (block field) of rounded boulders on the Felsberg above Lautertal-Reichenbach,
  made of dark quartz-diorite ("Melaquarzdiorit" / hornblende-biotite diorite).
- Formation: an intrusive magma body rose and slowly crystallized roughly 340–350 million
  years ago (Lower Carboniferous), about 12–15 km below the surface.
- "Wollsackverwitterung" (spheroidal/woolsack weathering): pressure release plus chemical
  weathering under a subtropical Tertiary climate broke the rock into rounded blocks along
  joint systems while the surrounding weathered material eroded away.
- Exposure: during the last Ice Age (~12,000 years ago), periglacial freeze-thaw processes
  (solifluction) washed away the surrounding debris and let the hard blocks slide downslope
  into today's block field. The boulders were not formed in place — they were exposed and
  redistributed.
- Designated a "Nationaler Geotop" in 2006; core site of the Geo-Naturpark
  Bergstraße-Odenwald, which became a UNESCO Global Geopark in 2015.
- Roman-era quarrying: 2nd–4th century AD, roughly 300 unfinished worked pieces across ~15
  work sites, including the unfinished "Riesensäule" column (~9.3 m, ~27.5 t).

### Melaquartz diorite — mineralogy

- An intrusive (plutonic) igneous rock: slow underground cooling produced large, visible
  mineral crystals (as opposed to fast-cooling volcanic rock).
- Four minerals identifiable in the game: Feldspar (light, blocky), Quartz (glassy, hard),
  Hornblende (dark, prismatic), Biotite (dark, glossy-flaky). Note: German Wikipedia's
  Felsenmeer article lists Pyroxene instead of Biotite — this is an acknowledged, unresolved
  source discrepancy; the app follows the rock's own name ("Hornblende-Biotit-Diorit").
- Why the minerals appear together: as magma cools, minerals crystallize in a sequence
  governed by melting point (Bowen's reaction series) — mafic minerals like hornblende form
  relatively early, quartz crystallizes last, filling remaining space. The minerals are
  interlocked products of one cooling history — cracking the rock open exposes crystals that
  grew together over millions of years, not deposited or layered separately.

### Design-process decisions (real, from the team's own ADR history — do not invent alternatives)

- Narrative frame evolved in three real stages: (1) Chelius fully invisible, followed via a
  six-piece breadcrumb trail (parchment-fold hint, compass needle, pencil-sketch pin,
  footprint decal, audio fragment, carved stone mark); (2) Chelius as a 3D failsafe appearing
  only after 60 seconds of not finding an object; (3) Chelius present as a full 3D companion
  from the start. Each stage was deliberately built, tested, and replaced — not skipped.
  Reason for the final pivot: the breadcrumb version read as "a silent scavenger hunt, not a
  character-led AR experience" in an internal review ahead of a live demo.
- Input mechanic: tap-rhythm was the original primary hammer input (chosen for reliability in
  bright outdoor light and to look less like "playing a game" on a public square); a physical
  motion-swing (via CMMotionManager) was added as an optional toggle, then promoted to primary
  input once the narrative pivot made an embodied, game-like interaction the goal.
  Tap-rhythm remains as an accessibility fallback.
  ​
- Concepts explicitly considered and rejected: pure audio tour (too passive — listening, not
  doing); QR-code info boards (physical intervention in a protected nature reserve, no story
  arc); quiz without AR (tests knowledge instead of transmitting it, no emotional anchor via a
  character).
- Non-negotiable constraint throughout: no physical intervention in the protected Felsenmeer
  geotope — every "mining"/inspection mechanic is virtual only, real stones are never touched
  or moved.

---

## 2. DESIGN SYSTEM BRIEF — modern, dark, editorial (NOT antique/vintage)

Full brief already drafted for Claude/Canva design generation — paste this whole block when
asking an AI design tool to generate the visual system:

```
Design a dark, modern, editorial/tech presentation deck for a university AR app project
(CHELIUS — an iOS AR experience about a real historical geologist and a real geological
site). Explicitly avoid any vintage, antique, parchment, sepia, "old paper," or 19th-century
decorative motif — this is a deliberate pivot away from that look. Think dark-mode
product-launch deck: confident, current, minimal ornamentation, image-first.

Deliver:
1. Color palette: dark background base + 1-2 accent colors, exact hex values, brief rationale
2. Type system: EXACTLY 2 typefaces total, no exceptions (display headline + body/UI),
   size/weight scale. Room is large — back row must read every slide. Minimum sizes:
   headline 60pt+, subhead 36pt+, body 28pt+, caption 20pt+. No text below 20pt anywhere.
3. 4-6 reusable slide templates: full-bleed image + short claim; two-column image/text;
   process/diagram; pull-quote; comparison grid; section divider
4. Real assets only — screenshots, 3D renders, and photos already exist and must be used
   as-is; do not invent placeholder imagery or describe assets that aren't provided
5. Bullets: 3 max per slide, under 8 words each — this is a spoken 12-minute talk, slides
   support the speaker, they don't carry the content
6. No em dashes anywhere in any slide text. Use periods, commas, or a colon instead.
7. No unexplained jargon (e.g. "iOS API Traps", "Narrative Pivot") — every term on a slide
   must be plain-language or explained in 3 words on the same slide.
```

---

## 3. STRUCTURED SLIDE OUTLINE (target: ~13-14 live slides + backup)

1. Cover — CHELIUS title, one-line hook quote, SDG icons, team names
2. What is CHELIUS? — 4-6 short value phrases around an app screenshot/mockup
3. Why CHELIUS? — pure title-card divider, no bullets, spoken transition. Core hook: stones
   look boring but hold real stories, most people walk past them and learn nothing. CHELIUS
   makes that hidden knowledge interactive and fun to discover. Second thread: homage to
   Karl Chelius himself — a real geologist's cartography and field work, brought back as a
   guide so his knowledge (and a "lost mentor" feeling) lives again for the player.
4. Research — what came out of it (Chelius bio facts + Felsenmeer facts, concrete, no filler)
5. Ideation — what we chose and cut. Use exact facts, not invented ones:
   - Rejected: QR markers (physical intervention in the reserve, no story arc) — NOT "info
     boards", none existed
   - Cut generally, because the project required building a real AR app: audio tour (passive,
     no visual/AR component), passive-only formats, anything non-interactive
   - Chosen: AR-first, character-led, interactive discovery
6. Early Prototypes — real early-build screenshots, minimal/no text
7. The Assets — real USDZ renders (avatar, stone, crystals, hammer, loupe), short captions
8. Interactions — 4 real screen-recording clips side by side, one-word label each
9. UI — real screenshots, minimal text
10. Value for the Geopark — concrete client payoff, not abstract: visitors learn real geology
    they'd otherwise skip, in an interactive/fun/self-paced way instead of a static sign or
    leaflet. Frame as what the client actually gains, not just "it's cool AR."
11. Midterm checkpoint — say explicitly: presentation up to this point = development shown at
    the actual midterm review; everything after this slide happened after the midterm, up to
    today's final presentation. Don't call this stage "Narrative Pivot" — rename to something
    plain, e.g. "Chelius becomes visible" or "The story changed" — describe the change in
    plain words, not internal jargon.
12. Technical Progress — show more, be concrete: built with Claude Code end-to-end, explain
    the agent/CLAUDE.md setup and agent-loop workflow that drove development, how builds went
    to physical iPhones via Xcode on Mac. More real screenshots of what changed over time here
    than currently.
13. Visual/UI Progress — more before/after screenshots, keep current UI slide content (it's fine).
14. AI for Speed, Hand for Taste — keep concept, but: bigger text (see size minimums above),
    lean on images/flowcharts over paragraphs, this slide gets little live time so density per
    second of speech matters more than density of text.
15. User Tests — findings table, keep as is.
16. Beyond the Vertical Slice (Outlook) — apply the same big-text rule; drop unexplained
    jargon like "iOS API Traps" / "Costas-Time" unless spelled out in plain words on the slide.
17. Learnings — make sure every slide from here reads as directly tied to the actual app, not
    generic team-project takeaways; ground each point in something the app/build actually did.
18. Johannes' work — real screenshots/evidence of his dev/AR work
19. Priansh's work — real screenshots/evidence of his research/content/testing work
20. Thank You
Backup (not presented live): Sources, team Gantt/task table, appendix mockups

### Cross-cutting fixes (apply to every slide, not just the ones listed above)
- Font sizes across the whole deck are currently too small for the room — enforce the size
  minimums in section 2 everywhere, no exceptions.
- Too many different fonts in use — hard cap at 2 typefaces for the entire deck.
- No em dashes anywhere in slide text.
- Whole deck currently reads too flat/shallow/disconnected from the actual app — every claim
  slide should point at a real screenshot, render, or specific in-app moment, not describe the
  project in the abstract.

---

## 4. ASSET INVENTORY (already extracted, real, ready to upload)

Folder: `~/Desktop/CHELIUS-Assets-For-Presentation/`
- `renders/` — chelius-avatar.png, stone-clean.png, stone-broken.png, crystals.png,
  hammer.png, lupe.png (all transparent-background cutouts, real USDZ renders)
- `photos/` — felsenmeer-10.jpg, felsenmeer-blockstrom.jpg, felsenmeer-forest.jpg (real,
  Wikimedia Commons, credited), app-artsculture.jpg, app-geocaching.jpg, app-actionbound.jpg
  (real official App Store screenshots of comparable apps)
- `screenshots/` — 01-splash.png through 08-outro.png (real device/simulator screenshots of
  the CHELIUS app)
- `logos/` — geopark-logo.png, hda-logo.png, sdg-04/11/15.png (real institutional/partner logos)

## 5. PLACEHOLDER POLICY

- Trailer video: in production separately (CapCut) — reserve one clearly marked video slot;
  swap in the final export when ready, don't build a fake trailer preview.
- Missing real assets (physical brainstorm-board photo, first-person AR screen recording,
  persona mood board): use only if the real material actually exists; otherwise omit the
  slide/element rather than generating a stand-in.
- No photograph should ever be labeled "Karl Chelius" unless its source can be verified —
  default to the real 3D avatar render instead, captioned as a reconstruction.
