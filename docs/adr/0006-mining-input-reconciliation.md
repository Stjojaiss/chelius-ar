# ADR 0006 — Mining Input Reconciliation

**Status** Accepted
**Date** 2026-05-09
**Refines** ADR 0002 §2 (Interaction Grammar) by introducing a fifth interaction primitive — *mining-extraction* — and binding it to a deterministic input method.

## Context

The v2 redesign elevates specimen-extraction from a single tap on a fully-revealed object (the v1 catch sequence) to a measured mining-and-brushing primitive that mirrors the *Aufnahmemethode* of a Lepsius-school Hessian state geologist of the 1890s — observed approach, test stroke, three-to-five measured strikes, brush, label. The period-correct sequence is documented in `research/chelius-deep/06-extraction-technique-1880s.md`. Two design proposals reached the synthesizer with conflicting recommendations on the input layer.

The storyline-v2 draft proposed a primary motion-tap input via `CMMotionManager.userAcceleration`, with tap-rhythm as automatic fallback. The body-completes-the-gesture argument was that motion-tap reads as *I am working this stone* and that bright outdoor light degrades target acquisition for a screen-tap.

The interaction-design-v2 draft proposed a primary tap-rhythm input on a defined strike-zone, on three engineering grounds: low spectacle (a phone-swinging walker reads as a player, not a reader), low friction in plaza-public settings, and millisecond-clean stroke onsets. The same draft observed that ARKit-without-Vision-Pro gaze input adds no real precision and doubles the failure surface.

The two proposals are not philosophically incompatible. They disagree on *which* input is default and *which* is opt-in. The decision is forced because the haptic pattern, the audio sync, the failure-mode handling, and the demo-day rehearsal protocol all key off the default.

## Decision

Tap-rhythm on a defined strike-zone is the **primary** mining input. Motion-tap is preserved as an optional alternative behind a Settings toggle labelled *Realistischer Hammerschlag* (German default; English equivalent *Realistic hammer-stroke*). The toggle is off by default. When on, motion-tap replaces tap-rhythm for the session; the strike-zone disappears and the tool model anchors as before but takes its strokes from acceleration peaks rather than from screen taps. CoreHaptics, audio, particle VFX, and the per-spot stroke-count tables are bound to the abstract *stroke-detected* event, not to the input method, so the entire downstream pipeline runs identically under either input.

The strike-zone is a 40 mm-diameter glass surface anchored at the bottom-third strike-position, brass-edged at 1 pt, sediment-tinted. Inter-tap rhythm tolerance is 320–1100 ms; outside this band the stroke is logged as *mistimed* per the failure-mode table in `.ai/scratch/2026-05-08-interaction-design-v2.md` §1.5. Motion-tap, when enabled, uses a 0.6 g acceleration-peak threshold along the device's forward axis with a 250 ms refractory window between detected peaks, calibrated against the same period field-cadence (one strike every 1.5–2 seconds).

## Consequences

### Haptics

`HapticPatterns.swift` exposes five mining-specific patterns — `extractionStrokeSoft`, `extractionStrokeMedium`, `extractionStrokeHard`, `extractionBrushClean`, `extractionSpecimenFree` — keyed by `(spotID, strokeIndex)` rather than by input method. The CoreHaptics AHAP files in `ios/CHELIUS/Resources/HapticPatterns/` are unchanged regardless of input choice. The abstract event boundary is `MiningController.didDetectStroke(intensity: Float)` where `intensity` is mapped from either tap-pressure (where `UITouch.force` is available) or acceleration-peak magnitude.

### Code layer

`MiningController` owns the state machine `idle → striking → brushing → lifting`. Two input adapters — `TapRhythmInputAdapter` and `MotionTapInputAdapter` — implement a common `MiningInputProvider` protocol with one published event: `didDetectStroke(at: TimeInterval, intensity: Float)`. The adapter is selected at session start from `@AppStorage("mining.realistic-hammer-stroke")`. Switching mid-session is forbidden — the toggle takes effect on next session.

### Failure modes

- **Tap-rhythm primary.** A walker who taps too softly to register a stroke retries immediately; the strike-zone briefly highlights brass-edge to confirm the next tap. A walker who walks away mid-mining returns to a state-persistent extraction (per `@AppStorage` keys `extraction.spot.<id>.strokesDone`).
- **Motion-tap (toggle on).** A walker who cannot produce a detectable peak within 4 seconds of entering the mining state triggers an automatic in-session fallback: a small `RibbonUnfurl` surfaces the strike-zone and the session reverts to tap-rhythm without losing progress. This single in-session fallback is permitted because a stuck mining beat halts the trail; the Settings toggle, by contrast, is session-scoped.
- **Reduce Motion.** When `UIAccessibility.isReduceMotionEnabled` is true at session start, the *Realistischer Hammerschlag* toggle is force-disabled and the strike-zone-only path is used. The setting is greyed out in Settings with a one-line explanatory caption.
- **Bright-light degradation.** Tap-rhythm is robust to screen washout because the strike-zone target is large (40 mm), high-contrast (sediment-on-glass with brass edge), and anchored at thumb-natural position. Motion-tap is also robust to washout because it is screen-input-free, which is the design point of the optional path.

### Demo-day implications

Plaza rehearsal under M5.5 verifies tap-rhythm performance with three external testers. Motion-tap is verified separately as a single rehearsal pass — one tester, one full run with the toggle on, in indoor and outdoor light. The demo-day default presented to the AVRD-P4 jury is tap-rhythm. The toggle is mentioned in the technical report's interaction-design chapter but not in the live demonstration unless a juror asks about alternative inputs.

## Alternatives considered

**Motion-tap primary.** Rejected. The plaza-public spectacle is real — a phone-swinging walker reads as a player, not a tracker. The discipline of the *follow him* frame is undermined by gaming-style input. Tap-rhythm preserves the *reader* register established in `docs/05-brand-guidelines.md` §Voice and §Materiality.

**Gaze-and-tap.** Rejected. ARKit on iPhone (without Vision Pro) is camera-frustum-pose, not foveation. The "look where you strike" claim fails on a non-Vision-Pro device. The added gesture surface doubles the failure modes for no precision gain.

**Tap-only, no motion alternative.** Rejected. The motion-tap path captures real testing value — testers who *do* want a more physical reading should be able to opt in without a code branch. The Settings toggle costs negligible LoC and prevents the redesign from foreclosing the body-completes-the-gesture reading that storyline-v2 raised.
