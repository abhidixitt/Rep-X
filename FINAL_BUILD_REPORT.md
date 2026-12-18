# REP X release build report

## Release APK

- Workspace root: `REP-X-Skills-release.apk` (65,961,715 bytes)
- Flutter output: `build/app/outputs/flutter-apk/app-release.apk`
- Package: `com.repx.personal`, version `1.1.0+2`
- SHA-256: `0173BC3E486D80B8EE6C9751061CA45C1034A6A7AE28A4D9FF4835059B24857C`
- Installed and launched on the Pixel 9 emulator. Selected Hindi, force-stopped and relaunched the release app, then confirmed Hindi remained selected.

The APK uses the project’s local debug signing key. It is suitable for local installation and testing; Play Store publishing requires a production signing key.

## Included changes

- Added 36 calisthenics skill paths with 138 progressive stages, localized guide content, stage goals, cues, readiness checks, and progression criteria.
- Added an app language selector on Home. Hindi selection applies to navigation, Home, calendar, exercise listings and guide descriptions, Skills, and Settings, and is saved on device.
- Added muscle-target labels to the exercise listings and kept detailed exercise pages organized under clear section headings.
- Kept the light off-white/white and sage palette.

## Demonstration media

The catalogue references 29 demonstration entries. Six licensed athlete GIFs are bundled for offline playback. Twenty-eight entries link to publisher-hosted anatomy or coaching references, which open online. These are original-source links; the corresponding publishers do not grant REP X a redistributable asset license. The app does not represent those online references as offline media. See `assets/data/skill_demos.json` and `assets/data/media_credits.json` for attribution and rights notes.

## Verification

- `flutter analyze --no-pub`: no issues.
- `flutter test --no-pub --reporter expanded`: all 9 unit/widget tests passed.
- Android emulator walkthrough rendered all 36 guide pages and 138 stage pages without Flutter exceptions.
- Hindi emulator walkthrough checked app tabs, exercise listings and Hindi guide text, Skills, and Settings.
- Final release APK installed and launched on the emulator; Hindi selection remained after a release-app restart.

Emulator screenshot: `screenshots/repx-release-hindi.png`.
