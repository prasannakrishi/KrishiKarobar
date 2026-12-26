<!-- Migrated and adapted for KrishiKarobar Stage 1 planning. Source authority: approved planning baseline. -->
# Development Guide

> **Verification status:** the code was written without access to the Flutter SDK, pub.dev or the Android SDK. Nothing here has been compiled, analyzed or run. The first person to run the steps below is also the first to verify the code; please report or fix whatever fails.

## Prerequisites (Windows)

- Flutter SDK (stable) with Dart 3.5 or newer, on `PATH`. Check with `flutter doctor`.
- Android Studio with the Flutter and Dart plugins and an Android SDK. Create an emulator in Device Manager, or enable USB debugging on a phone.
- Chrome (for the Web target).
- Git.

## First-time setup

The repository does not contain the generated Android and Web platform folders or the generated Drift code. Generate them once:

```powershell
git clone https://github.com/prasannakrishi/krishikarobar.git
cd krishikarobar
git checkout implementation-stage-1

# 1. Generate android/ and web/ (existing lib/ and pubspec.yaml are kept).
#    com.prasannakrishi.krishikarobar is a placeholder organisation prefix; confirm the final application ID before release.
flutter create --platforms=android,web --org com.prasannakrishi.krishikarobar --project-name krishikarobar .

# 2. Remove the default counter test that flutter create adds.
Remove-Item test\widget_test.dart -ErrorAction SilentlyContinue

# 3. Resolve dependencies and generate Drift code (creates lib/database/app_database.g.dart).
flutter pub get
dart run build_runner build --delete-conflicting-outputs
```

If `flutter create` reports that it changed `lib/main.dart` or `pubspec.yaml`, restore them with `git checkout -- lib/main.dart pubspec.yaml`.

### Web database assets

Drift on the Web needs two files in `web/`: `sqlite3.wasm` and `drift_worker.js`. Download versions that match the packages in `pubspec.lock` following the official instructions at <https://drift.simonbinder.eu/platforms/web/>. Without them the Web build starts, the splash screen shows a database error, and **Retry** will not succeed. Android does not need them.

## Run

```powershell
flutter run -d chrome          # Web
flutter devices                # list emulators/devices
flutter run -d <device-id>     # Android emulator or phone
```

Production-style environment: add `--dart-define=KRISHIKAROBAR_ENV=prod`.

## Quality checks

```powershell
dart format .
flutter analyze
flutter test
```

Tests that use a real SQLite database (`test/database`, `test/data`) need a native SQLite library on the host. If they fail with a message like "Failed to load dynamic library 'sqlite3.dll'", put a 64-bit `sqlite3.dll` from <https://www.sqlite.org/download.html> on your `PATH` (or next to the Dart/Flutter executable) and rerun.

## Builds

```powershell
flutter build web --release
flutter build apk --debug      # needs the Android SDK; output: build\app\outputs\flutter-apk\app-debug.apk
```

## Test on your Windows PC with Android Studio

1. Complete **First-time setup** above.
2. Open the `krishikarobar` folder in Android Studio (File ▸ Open). Let it finish indexing and run *Pub get* if prompted.
3. Start an emulator (Device Manager) or connect a phone with USB debugging. Select it in the device drop-down.
4. Press **Run** (green triangle) on `lib/main.dart`.
5. Verify the Definition of Done:
   1. The app opens with no login and without internet (turn on airplane mode on the emulator to be sure).
   2. The dashboard shows the empty state. Open **Farms** ▸ **Add farm**, save a farm.
   3. Open it, edit it, check the dashboard count.
   4. Fully close the app (swipe it away or stop it in Android Studio) and reopen it. The farm must still be there.
   5. Delete a farm and confirm the confirmation dialog appears and the farm disappears.
   6. **About** ▸ shows schema version 1, plan "Free" and "Not included in the Free edition" for cloud backup and sync.

## Project structure

```text
lib/
  main.dart                  entry point
  app/                       app widget, routes, theme, translations, DI bindings, startup (LocalBootstrap)
  config/                    AppConfig (environment, no cloud settings)
  core/                      errors, UUID/clock utilities
  database/                  Drift tables, AppDatabase, connection factory (*.g.dart is generated)
  domain/                    entities and repository contracts (no Flutter/Drift/Supabase imports)
  data/repositories/         Drift implementations of the contracts
  features/                  startup, dashboard (shell), farms, about
  shared/widgets/            reusable UI (empty state, error view, width constraint)
test/                        unit, database, repository, restart-persistence and widget tests
docs/                        product, architecture, database, decisions
```

Dependency direction: `features → domain ← data → database`; `app` wires everything. `domain` must not import Flutter, Drift, Supabase or Firebase.

## Dependencies

| Package | Why |
|---|---|
| `get` | Routing, dependency injection, state, translations (already approved in README/ADR). |
| `drift` | Typed access to SQLite; the approved local database (ADR-011). |
| `drift_flutter` | Opens the right SQLite backend per platform (native on Android, WASM on Web). |
| `drift_dev`, `build_runner` (dev) | Generate Drift code. |
| `flutter_lints` (dev) | Static-analysis baseline. |

No Supabase, Firebase, HTTP or other networking packages are present yet. Add dependencies only with a documented reason.

## Implemented versus pending

| Feature | State |
|---|---|
| Offline startup, local workspace, dashboard | Implemented in code, unverified |
| Farm create / list / detail / edit / delete (confirmation) | Implemented in code, unverified |
| Responsive navigation (bar < 840 px wide, rail ≥ 840 px) | Implemented in code, unverified |
| Startup/database error screen with retry | Implemented in code, unverified |
| Tests (unit, database, repository, restart, widget) | Written, not run |
| Migration *upgrade* test | Not possible until schema v2 exists |
| Land and plot screens/repositories | Not implemented (part of Basic) |
| Logo | Not integrated: approved assets are not in the repository |
| Nepali translations, Bikram Sambat dates, unit conversion | Not implemented |
| Supabase, Google sign-in, sync, subscriptions, FCM | Not implemented (later stages) |

## Known limitations

- The Web target needs the Drift assets described above.
- Domain validation messages are English strings and are not yet translated.
- Local database encryption is not implemented.
- If the database cannot be opened, the app shows the error and offers retry; it does not attempt automatic repair.

## Git workflow

Work happens on feature branches; `implementation-stage-1` is not merged into `main` until the checks above pass.
