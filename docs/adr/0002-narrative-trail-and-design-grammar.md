# ADR 0002 — Narrative Trail and Design Grammar

> ⚠️ **PARTIALLY SUPERSEDED by ADR 0012 (2026-06-18).** The "follow him / unseen" frame and
> the two-stage belonging→specimen reveal are NO LONGER CURRENT. Carl is now a present 3D
> guide; tool-spots are find-only (no specimen mining); only the master stone is examined.
> The **design grammar / 4-material rule / interaction primitives** below remain valid.
> Current flow → `AGENTS.md §4` + ADR 0012.

**Status** Accepted (narrative parts superseded by 0012; grammar intact)
**Date** 2026-05-08
**Supersedes parts of** ADR 0001 (room-mode unaffected); refines `docs/02-concept.md` §Mechanics and `docs/05-brand-guidelines.md` §Materiality and §Motion.

## Context

After the Wave-2 polish on the M4 vertical slice, an internal review surfaced a structural concern. The five-minute experience reads, mechanically, as a four-spot collection followed by a master find. The mechanics are tight; the emotional through-line is thin. A walker completes the loop with a collection of objects but no clear sense of *whose footsteps* they have just retraced. The experience risks being read as a polished geocache rather than as a heritage piece.

A second concern, raised in the same review, concerns the visual identity. The brand guidelines define materials and tokens but leave the *interaction grammar* — how period materials behave under touch, focus, and transition — implicit. Without that grammar locked, the work is at risk of drifting toward generic glass-on-glass mobile UI as additional surfaces are introduced in M5.

This decision addresses both concerns together because they reinforce one another: the narrative requires the interaction grammar to deliver it, and the grammar requires the narrative to justify its discipline.

## Decision

### 1. Reframe the experience as a biographical trail

The frame is no longer *recover four artifacts*. The frame is *walk in Carl Chelius' footsteps*. Each spawn point is reframed as a **two-layer reveal**:

1. **Belonging layer** — a personal object Chelius carried or made: a diary page, a hand-tinted sketch, a brass sample tag, an ink bottle. Surfaced first. Establishes presence.
2. **Specimen layer** — the geological find at that spot, accompanied by the diary excerpt explaining why Chelius picked it up. Surfaced second.

The master find shifts. The field hammer, formerly the master artifact, becomes a companion object on the master beat. The master artifact is now **the stone Chelius described in his diary as his most prized find of the 1872 expedition** — a single Odenwald specimen that closes the trail. The voice-over reads his final entry; the outro replaces the share-card-first ending with a soft prompt: *Want to read what Chelius wrote about this stone?* On accept, the user is taken to the scanned diary page and a single-paragraph Odenwald geology context.

The end-state success criterion becomes explicit. The experience succeeds when the walker, after the outro, opens a search engine and types the geologist's name. It fails when the walker only posts the share card.

### 2. Lock the interaction grammar

Four materials have always been declared in the brand guidelines: parchment, glass, brass, sediment. This decision binds them to specific interaction behaviours, so that no future surface can be introduced without selecting a material and inheriting its grammar.

**Parchment** is the content layer. Diary pages, sketches, the trail map, all handwriting. Warm-white, micro-fibred. Never carries modern controls. Never floats on glass.

**Glass** is the modern overlay. Sediment-tinted at sixty per cent opacity, twenty-four-pixel backdrop blur, a one-pixel brass inner edge, and a four-per-cent parchment-noise layer to prevent the surface from reading as default iOS vibrancy. Glass never sits on glass; glass sits on parchment or on sediment.

**Brass** is restricted to edges, ribbons, dividers, and button frames. Brass is never a fill. Where brass is animated, it gleams in a single one-thousand-two-hundred-millisecond sweep on the hero curve `cubic-bezier(0.16, 1, 0.3, 1)`, never as a loop.

**Sediment** is the ground. The AR backdrop, the night surface, the colour into which everything dissolves at scene transitions.

Three interaction primitives are now canonical.

- **Ribbon unfurl** — taps that surface a label or tag. Pinyon Script if the label is handwritten in source.
- **Page unfold** — finds that surface a Chelius belonging or specimen. The page casts a slow shadow on the AR backdrop while it lands. Paper-creak foley.
- **Brass gleam-sweep** — focus and hover indication on interactive glass elements. One pass, no loop.

The Magma colour token retains its prior single-use rule: at most one element on screen, reserved for the master beat.

### 3. Constrain the design to anti-generic patterns

To prevent drift, the following are now explicitly forbidden across all CHELIUS surfaces.

- Purple-to-blue gradients in any form.
- Glow or bloom effects on body text.
- Floating cards stacked on floating cards.
- Emoji used as icons. SVG only, brass-stroked where present.
- Spring-bounce animations on entry, exit, or interaction.
- Gamification microcopy: *Awesome*, *Level Up*, *Achievement Unlocked*, *Tap to Continue*.
- Two or more Magma elements on screen simultaneously.
- Glass surfaces stacked on glass surfaces.
- iOS default modal sheets without parchment styling.

## Consequences

### Asset pipeline impact (M3 carry-over)

The two-layer reveal requires a second set of belonging-layer assets per spot. For the four spots, that adds: one diary-page render, one hand-tinted quartz-vein sketch, one brass sample-tag with handwritten label, and one ink-bottle USDZ. The master beat now requires the prized-stone USDZ in addition to the existing field-hammer model. None of these assets requires a new tool in the production chain; the existing Blender, Recraft, and scan-grading pipelines cover all four.

### Concept document update

`docs/02-concept.md` is updated to describe the two-layer reveal and the new master beat. The asset catalogue gains a *belonging* column. Phase-1 scope is unchanged.

### Brand guidelines update

`docs/05-brand-guidelines.md` gains an *Interaction Grammar* section binding the four materials to the three interaction primitives, and gains an explicit anti-pattern list at the end.

### Data model

`shared/artifacts.json` adds a `belonging` field per artifact, referencing the new asset and a diary excerpt for that belonging. The schema change is additive; existing iOS code paths continue to function until the Story Engine surfaces the new field.

### M5 implications

The on-site rehearsal in M5 must verify the two-layer reveal pacing. Initial estimate: belonging-reveal twelve seconds, specimen-reveal eighteen seconds, diary excerpt overlay eight seconds. Total per spot remains under sixty seconds, preserving the five-minute envelope.

### M6 risk

If the master-beat diary recording is not at performance quality by M5, fall back to typeset on-screen text without voice-over. The narrative arc holds either way.

## Alternatives considered

**Keep the existing four-rock collection and tighten copy.** Rejected. Copy alone cannot lift a mechanical loop into a biographical one. The two-layer structure does the work that prose cannot.

**Replace artifacts entirely with belongings.** Rejected. The geological specimens are the reason the Geopark exists. Replacing them would resolve the narrative concern at the cost of the brief.

**Make the trail non-linear and let the user choose order.** Rejected for this submission. Non-linear ordering breaks the diary chronology and complicates voice-over scripting. Reconsider for the Phase 3 deployment.
