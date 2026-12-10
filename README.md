# Arrow Escape Puzzle

![Arrow Escape Puzzle](store/feature_graphic.png)

<p align="center">
  <img src="store/screenshots/1_home.png" width="19%" alt="Home screen" />
  <img src="store/screenshots/2_gameplay.png" width="19%" alt="Gameplay with a hint" />
  <img src="store/screenshots/3_levels.png" width="19%" alt="Level select" />
  <img src="store/screenshots/5_level_complete.png" width="19%" alt="Level complete" />
  <img src="store/screenshots/6_dark_mode.png" width="19%" alt="Dark mode" />
</p>

**Download:** get the latest APK from the
[Releases page](https://github.com/Sameer348/ARROW-ESCAPE-PUZZLE-GAME/releases/latest).

An offline arrow-escape puzzle game for Android, built with Flutter.

Tap an arrow to slide it off the board. It only escapes if nothing is in its
path. A blocked tap costs one of your three lives. Clear every arrow to win.

- **1000 levels** in 10 worlds (Beginner → Ultimate). Every level is
  checked by the same engine the game uses.
- **Daily puzzle**: one puzzle per date, built on the device, with a streak.
- **Hints, undo, restart, pause**, with 3 lives per level.
- **Light, dark and system themes**, sound effects, music and haptics.
- **Fully offline.** No ads, no tracking, no accounts and no INTERNET
  permission in the release build.

| Application ID | Version | Min / target SDK |
|---|---|---|
| `com.yourstudio.arrowpuzzle` | 1.0.0 (1) | Flutter default / 36 |

## Install the APK

1. Download `ArrowEscapePuzzle-1.0.0.apk` from
   [Releases](https://github.com/Sameer348/ARROW-ESCAPE-PUZZLE-GAME/releases/latest)
   on the phone, or run `adb install ArrowEscapePuzzle-1.0.0.apk`.
2. On the phone, allow "Install unknown apps" for your file manager when asked.
3. Open the APK and tap **Install**.

## Build

Requirements: Flutter 3.47+ (Dart 3.13), Android SDK 36, and JDK 17 (Android
Studio's bundled JBR works).

```bash
flutter clean
flutter pub get
flutter analyze
flutter test
flutter build apk --release
flutter build appbundle --release
```

Outputs:
- `build/app/outputs/flutter-apk/app-release.apk`
- `build/app/outputs/bundle/release/app-release.aab`

### Release signing

Release builds are signed with the key described in `android/key.properties`:

```
storePassword=...
keyPassword=...
keyAlias=upload
storeFile=../keystore/upload-keystore.jks
```

`key.properties` and `android/keystore/` are git-ignored and must never be
committed. **Back up the keystore and its password somewhere safe.** Google
Play needs the same upload key for every update. If `key.properties` is
missing, release builds fall back to the debug key so `flutter run --release`
still works.

## Regenerating assets

All assets are made by scripts in `tool/`. Nothing is downloaded.

| Command | Output |
|---|---|
| `dart run tool/generate_levels.dart` | `assets/levels/world_01..10.json`. Generates and validates all 1000 levels. The output is deterministic. |
| `python3 tool/generate_sounds.py` | `android/app/src/main/res/raw/*.wav`. Synthesised sound effects and the music loop. |
| `flutter test tool/render_icons_test.dart` | Launcher icons, splash images and `store/icon_512.png` |
| `FLUTTER_ROOT=<flutter sdk> flutter test tool/screenshots_test.dart --update-goldens` | Preview screenshots in `tool/screens/` |

## How the puzzle works

- An arrow is a straight piece `length` cells long. Its head points in one
  of four directions.
- **Escape rule:** the arrow escapes if every cell from its head to the board
  edge is empty. Otherwise it bumps into the first arrow in the way and you
  lose a life.
- **Solver** (`lib/game/engine/puzzle_solver.dart`): removing an arrow only
  ever frees cells. So repeatedly removing *any* free arrow solves the
  puzzle whenever a solution exists. This greedy solver is exact, and it
  powers hints and validation.
- **Generator** (`lib/game/levels/level_generator.dart`): reverse
  construction. Arrows are added in the reverse of their removal order, and
  each new arrow must have a clear exit path at the moment it is added. That
  makes every level solvable by construction. Placement favours spots that
  block existing arrows, which creates longer dependency chains in later
  worlds.

| World | Avg arrows | Avg dependency depth |
|---|---|---|
| 1 Beginner | 5.2 | 4.3 |
| 2 Easy | 8.5 | 5.5 |
| 3 Normal | 12.4 | 6.5 |
| 4 Intermediate | 16.1 | 7.5 |
| 5 Advanced | 19.4 | 6.1 |
| 6 Expert | 22.5 | 6.3 |
| 7 Master | 24.9 | 6.3 |
| 8 Challenge | 27.6 | 6.6 |
| 9 Extreme | 29.5 | 7.0 |
| 10 Ultimate | 32.6 | 7.7 |

## Rules summary

- 3 lives per level. Restarting restores them. Undo never gives lives back.
- Stars = lives left at the end (3 / 2 / 1).
- Score = arrows × 100 + lives × 250 − hints × 150 − undos × 50.
- You start with 5 hints. You earn +1 hint for every 5 new levels completed
  and +2 for each day's daily puzzle (once per date).
- Only level 1 is unlocked at first. Completing a level unlocks the next.

## Project structure

```
lib/
  main.dart                      entry point (portrait lock, storage, app)
  app/                           app widget, routes, AppController (progress/settings)
  core/                          constants, theme, utils (seeded RNG), shared widgets, logo
  models/                        arrow, level, world, game state (pure Dart)
  game/
    engine/                      puzzle_engine, collision_detector, move_validator, puzzle_solver
    levels/                      level_generator, level_validator, daily_generator, level_manager
    rendering/                   puzzle_board, arrow_painter, board_animations
    input/                       arrow_input_handler (tap → arrow, forgiving near-misses)
  features/                      home, gameplay, levels, daily_puzzle, settings, completion
  services/                      storage (SharedPreferences), audio (platform channel), haptics
android/app/src/main/
  kotlin/.../MainActivity.kt     SoundPool + MediaPlayer audio channel
  res/raw/                       generated sounds
assets/levels/                   1000 levels as JSON
test/unit, test/widget, test/integration
tool/                            generators and renderers
```

The engine, models and generators are plain Dart with no Flutter imports.
The UI only calls the engine and plays animations.

## Store listing

The Play Store text, data-safety answers and graphics are in
[store/STORE_LISTING.md](store/STORE_LISTING.md).

## Documents

- [Privacy policy](PRIVACY_POLICY.md)
- [QA report](QA_REPORT.md)

## About the developer

Made by **Sameer** ([@Sameer348](https://github.com/Sameer348)), a mobile game
and app developer who builds Flutter apps.

Arrow Escape Puzzle is free, offline and ad-free. Bugs and ideas are welcome on
the [issue tracker](https://github.com/Sameer348/ARROW-ESCAPE-PUZZLE-GAME/issues).
