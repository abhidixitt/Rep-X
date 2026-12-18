# REP X

![REP X home screen](docs/screenshots/rep-x-home.png)

REP X is an offline exercise companion for browsing a weekly workout split and learning exercise technique. The app includes a bundled catalogue of 71 exercise entries, daily workout guidance, a calendar, exercise search, and muscle group details.

![REP X exercise guide](docs/screenshots/rep-x-exercises.png)

Version 1.1 focuses on exercise guidance. It does not include workout logging or progression tracking. The exercise catalogue and weekly schedule are stored locally, so the core app works offline.

## Run and build

With Flutter stable, Android SDK, and Java 17 configured:

```powershell
flutter pub get
flutter run
flutter build apk --release
```

The release APK is written to `build/app/outputs/flutter-apk/app-release.apk`. Local release builds use Android debug signing. Configure a private release key before distributing the app.

## Project structure

- `lib/` contains the Flutter application.
- `assets/data/` contains the exercise catalogue and workout schedule.
- `assets/branding/` contains the REP X mark and splash artwork.
- `assets/anatomy/` contains anatomy illustrations and muscle maps.
- `assets/licenses/` records media credits and licences.
- `scripts/` contains data generation, asset validation, and media acquisition tools.
- `test/` and `integration_test/` contain automated checks.

## Exercise data and media

The catalogue provides general exercise guidance. It does not claim every entry has been individually reviewed by a coach. See `assets/licenses/` for media sources and licence details. Candidate media is kept out of the runtime asset bundle until it has been visually checked and cleared for use.

See `TEST_REPORT.md`, `DEVELOPMENT_PROGRESS.md`, and `FINAL_BUILD_REPORT.md` for project checks and current status.
