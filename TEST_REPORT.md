# REP X validation report

## Automated checks

- `flutter analyze --no-pub` completed with no issues.
- `flutter test --no-pub --reporter expanded` passed all 9 tests for the workout schedule, 71-exercise catalogue, source-linked 36-skill catalogue, localized guide fields, readiness, stage data, and bundled GIF decoding.
- Android emulator integration test rendered all 36 skill detail pages and 138 stage detail pages. No Flutter exceptions were reported.
- Hindi app walkthrough passed for Home/navigation, exercise names and translated exercise detail text, Skills, and Settings.

## Release install check

- Built and installed `REP-X-Skills-release.apk` (version `1.1.0+2`) on the Pixel 9 emulator.
- Selected Hindi in the release app, force-stopped and relaunched it, and verified the Hindi tabs and Home text remained selected.
- The release APK uses the local debug key, so it is for device installation/testing rather than Play Store upload.

## Media coverage

All six bundled licensed GIFs were checked for multi-frame decoding in unit tests. The skill catalogue has 29 demonstration records; 28 point to original publisher-hosted references and need internet. The online references were not all opened during this final release smoke test.
