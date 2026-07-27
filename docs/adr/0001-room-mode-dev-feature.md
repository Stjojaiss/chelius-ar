# ADR 0001 — Room Mode Developer Feature

**Status:** Accepted  
**Date:** 2026-05-08  
**Authors:** Johannes Jaißle

---

## Context

The CHELIUS demo experience spans four spawn locations distributed across the open plaza in front of the Mensa at Hochschule Darmstadt. Real-device testing therefore requires physical presence at the site — an obstacle during indoor development cycles, when AR rendering, UI flow, haptic timing, and the catch sequence need to be iterated rapidly without travelling to the venue.

## Decision

A debug-only toggle named *Room Mode* is surfaced in Settings → Debug. When activated, the app captures the user's current `CLLocation` and uses it as an anchor point from which four virtual spawn coordinates are derived. These offsets reproduce the relative spatial arrangement of the four artifact sites at reduced distances that fit within a typical indoor room.

Room Mode is implemented in `ios/CHELIUS/Services/RoomMode.swift` and is gated behind the `Settings → Debug` section so it is never visible to the general user.

## Offset Mathematics

Geospatial offsets from the anchor coordinate are computed using the flat-earth approximation, which is accurate to well under 1 cm at distances below 10 m.

```
1 degree latitude  ≈ 111,320 m
1 degree longitude at latitude φ ≈ 111,320 × cos(φ) m
```

For a displacement of `d` metres along compass bearing `β` (degrees clockwise from north):

```
Δlat = d × cos(β) / 111,320
Δlon = d × sin(β) / (111,320 × cos(φ))
```

The four offsets applied from the anchor are:

| Spot | Artifact | Bearing | Distance |
|------|----------|---------|----------|
| 1 | Buntsandstein Slab | 0° (north) | 4 m |
| 2 | Granite–Quartz Core | 90° (east) | 5 m |
| 3 | Fern Fossil Imprint | 180° (south) | 4 m |
| 4 | Field Hammer (master) | — | 0 m (at anchor) |

## Consequences

- **Positive:** AR trigger radii, haptic Geiger patterns, distance HUD, and the full catch sequence can be tested without visiting the plaza.
- **Positive:** The setting persists across launches via `@AppStorage`, so the anchor does not need to be re-captured each session.
- **Negative:** Indoor GPS accuracy is typically ±3–15 m, so the Room Mode coordinates are approximate. This is acceptable because the AR trigger radius is set to 3 m and the approach radius to 15 m; indoor GPS noise is within that tolerance.
- **Constraint:** Room Mode must never reach a production build path. It is shown only within the Debug section of Settings, which should be hidden or removed before a public release.

## Alternatives Considered

- **Hardcoded coordinates near a known indoor reference** — rejected because developers work at different locations; an anchor-relative approach is portable.
- **Mock `CLLocation` injection** — rejected because it would require additional abstraction around `CLLocationManager`, increasing complexity without meaningful gain over the anchor approach.
