# Shotlist — Screenshots + Trailer, 22 July

Condensed from `trailer-storyboard-v2.md` (full plan) + presentation placeholder gaps.
Build/install to device first. All AR screens need the real device — simulator has no camera passthrough.

## Launch commands (device, `DEV_SCREEN` jump)

```
SIMCTL_CHILD_DEV_SCREEN=<screen> xcrun simctl launch booted ai.zebra.chelius
```
Swap `simctl launch booted` for your real-device install command if not using the simulator.

| DEV_SCREEN value | Screen | Needs real device (AR)? |
|---|---|---|
| `cheliusMeeting` | Chelius appears, dialogue | yes |
| `arToolFinderHammer` | AR hammer search | yes |
| `notebook` | Journey/Collection hub | no |
| `mapReveal` | Illustrated map reveal | AR nice-to-have, works in studio |
| `walkingToStone` | GPS walk overlay | yes (or fake it indoors) |
| `hammerMinigame` | Hammer strike → crystals (lupe phase is inline here) | yes |
| `belonging` | Belonging card | no |
| `gallery` | Collection/trophy view | no |
| `outro` | Outro screen | no |
| `fieldStudy` | Chelius's study table, stone + pins | yes |
| `settings` | Settings | no |

**Known gap:** there's no `arToolFinderLupe` case in `AppCoordinator.devStartScreen` — only `arToolFinderHammer` is wired. For the lupe-find shot, either add that case first (one line in `AppCoordinator.swift`) or just play through manually after the hammer.

## A. Screenshots to replace presentation placeholders

| Slide | What to shoot | Source |
|---|---|---|
| First Person / Third Person | Short screen recording, `cheliusMeeting` or `hammerMinigame`, pull one clean frame | device, AR |
| Development by Midterm | Any current build screen (notebook or gallery) — this placeholder can't show the actual midterm-era build retroactively, use current build and say so in speech | device |
| Feature Board Brainstorming | Photo of the actual whiteboard/Miro board, if it still exists (physical photo or Miro screenshot) | you |
| New Personas and Features (persona board) | Skip if no board exists — don't fabricate one | — |
| Technical Progress (architecture diagram) | I'll build this one, no shoot needed | — |

## B. Trailer shots (from `trailer-storyboard-v2.md`, full detail there)

Priority order if time is short — do these first:

1. **Shot 4 — Chelius appears, confused** — `DEV_SCREEN=cheliusMeeting`, phone held naturally, cut on the head-look-up beat
2. **Shot 5 — Find the hammer** — `DEV_SCREEN=arToolFinderHammer`, over-shoulder + screen
3. **Shot 10 — The hammer strike** — `DEV_SCREEN=hammerMinigame`, real swing motion + screen capture
4. **Shot 11 — Stone cracks, crystals** — same screen, lupe/zoom phase, this is the climax beat
5. **Shot 3 / 14 — Real Felsenmeer** — wide shot of an actual boulder, and a slow pan/walk — no app needed, just the location
6. **Shot 9 — The hike** — `DEV_SCREEN=walkingToStone` + a real tracking shot of someone walking through the boulder field
7. **Shot 7 — Notebook glance** — `DEV_SCREEN=notebook`, indoor is fine
8. **Shot 12/13 — Belonging + Gallery** — `DEV_SCREEN=belonging` then `gallery` — **check these have real text filled in first, not placeholder copy**, per `ios/CLAUDE.md` TODO #4

Skip for today unless there's time: Shot 1 (3D Chelius fog render), Shot 2/15/16 (pure graphic cards, no filming needed, can be done in post any time).

## Before you shoot

- Confirm `BelongingCardView` and `Gallery`/`Outro` have final copy, not placeholder text (flagged as open TODO in `ios/CLAUDE.md`) — a placeholder-text screen in the trailer reads as unfinished.
- Charge phone, bring a way to record screen (built-in iOS screen recording is fine) + a second phone/camera for the over-shoulder shots.
- Golden hour if possible for shots 3/9/14 (outdoor Felsenmeer shots) — the storyboard calls for warm, low light.
