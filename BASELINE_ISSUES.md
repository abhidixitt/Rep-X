# REP X v1 emulator baseline

- **Device:** Pixel_9 AVD, Android SDK emulator 36.6.11, 1080×2424.
- **Baseline build:** `flutter build apk --release` succeeded before the V2 changes.
- **Checked on-device:** Home and daily schedule, Calendar month, Exercises explorer, Chest exercise library, Flat Barbell Bench Press detail, and Settings.
- **Result:** All checked screens opened and rendered. No crash was observed.

## Pre-existing polish issues

- The exercise library count label literally renders `MOVEMENTS ? TECHNIQUE GUIDE`; the source contains a question mark at this location.
- The detail-page REST stat wraps `60–120 seconds` over two lines on the Pixel_9 viewport. It remains readable but is visually taller than the other stat cards.

Baseline screenshots are in `screenshots/rep-x-v1-*.png`. This file records v1 issues separately from any V2 findings.
