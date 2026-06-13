# Snap 5 Flowers 🌸 — Sprout Task 4

A Flutter app that uses the device camera for a learning activity — "Find 5 flowers around you."

## How it works

1. **Mission screen** — shows a checklist of 5 flowers to find (pink, yellow, red, white, sunflower)
2. **Camera screen** — opens the live camera. Child points at a real flower and taps the capture button
3. **Detection** — after capturing, the app shows "Flower found!" and the item is checked off
4. **Reward screen** — once all 5 are found, the child unlocks the "Flower Explorer" badge

## Implementation notes

This uses the `camera` package for live camera preview and image capture. The "detection" step currently simulates identification with a short delay — in a production version, this photo would be sent to a vision model (e.g. Google ML Kit's image labeling, or a custom lightweight model) to verify a flower is actually in frame before marking the item complete.

I chose to scope it this way given the time available, but the architecture is built so the detection step is a single function (`_capture()` in `CaptureScreen`) — swapping the simulated delay for a real ML Kit call would be a small, isolated change.

## Why this design

- **No fail state** — every photo counts as progress, keeping the activity encouraging rather than frustrating
- **Checklist visible at all times** — kids can see their progress (3/5 etc.) which motivates completion
- **Retake option** — gives the child control without punishing mistakes
- **Real-world movement** — unlike a screen-only activity, this gets kids moving around their home/garden, which fits Sprout's "big adventures" theme

## Run it

```bash
flutter pub get
flutter run
```

Requires camera permission on first launch (Android/iOS will prompt automatically).

## Built with

- Flutter, Dart
- `camera` package for live preview and capture

---

*Built by Ayushman Srivastava for Sprout — June 2026*
