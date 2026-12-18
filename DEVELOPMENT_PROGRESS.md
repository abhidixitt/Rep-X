# REP X development progress

## Delivered

- Updated the interface to a light neutral palette with sage accents.
- Added a Home-screen language selector for English, Hindi, and Hinglish. The language selection is saved on the device and applied across the app’s core navigation, workout/calendar labels, exercise listings and guides, Skill Academy, and Settings.
- Added individually named primary and supporting muscle targets to exercise cards and retained full exercise descriptions under main headings.
- Added 36 numbered calisthenics pathways and 138 progressive stages covering the requested foundation, intermediate, advanced, and elite variations.
- Added local athlete GIFs with verified reuse rights, plus attributed links to original publisher-hosted demonstrations where redistribution rights are unavailable.

## Verification

- Flutter analysis: clean.
- Unit/widget tests: 9 passed.
- Android emulator: all 36 skill pages and 138 stage pages rendered; Hindi Home, exercise detail, Skills, and Settings flow passed.
- Release APK built and launched on the Pixel 9 emulator. Hindi selection persisted after the release app was restarted.

## Current build

- Root APK: `REP-X-Skills-release.apk`
- Version: `1.1.0+2`
- The APK uses a local debug signing key for installation/testing. Use a production key before store distribution.

## Media and language notes

- The bundled movement clips work offline; publisher-hosted source references need internet. See `assets/data/skill_demos.json` and `assets/data/media_credits.json` for exact media provenance and licensing.
- Calisthenics technique and muscle names are rendered in natural exercise terminology. In Hindi, several established exercise names and equipment terms remain transliterated; attribution titles and publisher names remain in their original form.
