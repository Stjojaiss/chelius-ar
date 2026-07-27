# CHELIUS Trailer — 68s Cut, Chelius Voice-Over + Shot Timeline

Revised for the assets you actually have: **no real Felsenmeer/location B-roll** — built
entirely from app screen recordings + third-person phone-in-hand shots. Music track
(`gregorquendel-cinematic-trailer-music-06...mp3`) is exactly 68.0s, so it sets the runtime.

## Music energy map (measured, not guessed)

Ran a per-second RMS scan on the actual file:

| Time | What's happening in the track |
|---|---|
| 0–15s | Quiet, cello arpeggio building |
| 15–25s | Rising, small swell around 25s |
| 25–48s | Sustained mid-high energy (small dip at 44s) |
| **49s** | **The climax hit — loudest single point in the whole track** |
| 50–59s | Sustained high energy after the hit |
| 60–63s | Decay |
| 64–68s | Near-silent tail |

Cut the hammer-strike to land exactly on **0:49**. That one sync point is what makes the whole
edit feel intentional — get that right and everything around it can be a little loose.

## Voice-over script (unchanged — still ~130 words, ~65–68s at a slow pace)

> The Odenwald keeps its secrets well.
> For three hundred and fifty million years, these stones have said nothing.
>
> I am Karl Chelius. I mapped this ground once — stone by stone —
> until I lost the one thing that let me see it.
>
> My hammer. My loupe. Gone, somewhere among these rocks.
> Find them for me. Help me look.
>
> There. Feel that? Something beneath the moss is waiting to be cracked open.
>
> Feldspar. Quartz. Hornblende. Biotite.
> Four minerals. One stone. Three hundred and fifty million years in the making.
>
> This is not a story I am telling you.
> It is one you are about to uncover.
>
> Discover the Odenwald — with Chelius.

## Shot timeline — screen recordings + third-person only

| Time | Music | VO | Shot | Source |
|---|---|---|---|---|
| 0:00–0:08 | quiet build | "The Odenwald keeps its secrets well." | Splash screen: Chelius avatar, "Discover with CHELIUS" title | Screen recording |
| 0:08–0:15 | still building | "For 350 million years, these stones have said nothing." | Third-person: phone in hand, screen glowing, held up | Third-person shot |
| 0:15–0:25 | rising to swell | "I am Karl Chelius. I mapped this ground once—" | Chelius meeting: avatar appears, looks up | Screen recording, `DEV_SCREEN=cheliusMeeting` |
| 0:25–0:34 | sustained high | "—until I lost the one thing that let me see it. My hammer. My loupe." | AR tool search, glow, collect moment | Screen recording, `DEV_SCREEN=arToolFinderHammer` |
| 0:34–0:44 | sustained, dip at 44 | "Gone, somewhere among these rocks. Find them for me. Help me look." | Third-person: searching motion, phone panning + Notebook/Map screen insert | Third-person + screen recording |
| 0:44–0:49 | building to the hit | "There. Feel that? Something beneath the moss is waiting to be cracked open." | Hammer swing build-up, tension rising | Screen recording, `DEV_SCREEN=hammerMinigame` |
| **0:49** | **THE HIT** | *(no VO — let the crack SFX + music hit land together)* | Hammer strikes, stone cracks | Same clip, exact strike frame |
| 0:49–0:59 | sustained high | "Feldspar. Quartz. Hornblende. Biotite. Four minerals. One stone. 350 million years in the making." | Crystal reveal zoom, then Belonging card | Screen recording, lupe/zoom phase → `DEV_SCREEN=belonging` |
| 0:59–0:64 | decay | "This is not a story I am telling you. It is one you are about to uncover." | Gallery / collection screen, calmer pace | Screen recording, `DEV_SCREEN=gallery` |
| 0:64–0:68 | near-silent tail | "Discover the Odenwald — with Chelius." | Title card, CHELIUS wordmark, held on near-silence | Graphic overlay, no footage |

**Third-person shots needed (if not already covered):** person holding phone (0:08–0:15),
searching/panning motion (0:34–0:44). Everything else is screen recording you already have
or can grab in a few minutes per the DEV_SCREEN list from before.

## CapCut notes, updated for this footage mix

- Since there's no location B-roll to grade separately, you can apply ONE consistent
  warm/desaturated-green adjustment across the whole timeline — simpler than before, and
  keeps screen recordings and third-person shots feeling like one piece.
- Third-person shots will have real ambient audio (room tone, background noise) — mute
  that track entirely and rely on music + VO + app SFX only, or the trailer will sound
  inconsistent between "clean app audio" and "noisy room" cuts.
- Line up the waveform: drop the music track first, mark 0:49 as a locked point, then
  build every other cut around it — don't place cuts by eye and hope they land near the hit.
- The screen recordings already have in-app SFX baked in (collect sound, hammer hit,
  crystal shimmer) — don't add duplicate SFX on top, just balance their volume against
  the music (duck music briefly under `collect`/`stone-crack` moments so they read clearly).

Send the rough cut once you have it — I'll check the 0:49 sync and pacing against this table.
