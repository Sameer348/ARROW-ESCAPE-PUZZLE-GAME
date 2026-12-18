# Arrow Escape: Sunset Puzzle

![Arrow Escape](store/feature_image.png)

<p align="center">
  <img src="store/app_store/iphone_6.9/1_tap_slide_escape.png" width="13.5%" alt="Tap, slide, escape" />
  <img src="store/app_store/iphone_6.9/2_1000_levels.png" width="13.5%" alt="1000 levels" />
  <img src="store/app_store/iphone_6.9/3_smart_hints.png" width="13.5%" alt="Smart hints" />
  <img src="store/app_store/iphone_6.9/4_daily_puzzle.png" width="13.5%" alt="Daily puzzle" />
  <img src="store/app_store/iphone_6.9/5_three_stars.png" width="13.5%" alt="Three stars" />
  <img src="store/app_store/iphone_6.9/6_dark_mode.png" width="13.5%" alt="Dark mode" />
  <img src="store/app_store/iphone_6.9/7_offline_no_ads.png" width="13.5%" alt="Offline, no ads" />
</p>

<p align="center">
  <img src="store/app_store/ipad_13/1_tap_slide_escape.png" width="24%" alt="iPad gameplay" />
  <img src="store/app_store/ipad_13/2_1000_levels.png" width="24%" alt="iPad level select" />
  <img src="store/app_store/ipad_13/5_three_stars.png" width="24%" alt="iPad level complete" />
  <img src="store/app_store/ipad_13/6_dark_mode.png" width="24%" alt="iPad dark mode" />
</p>

An offline arrow-escape puzzle game for **iPhone and iPad**, built with Flutter.

Tap an arrow to slide it off the board. It only escapes if nothing is in its
path. A blocked tap costs one of your three lives. Clear every arrow to win.

- **1000 levels** in 10 worlds (Beginner → Ultimate). Every level is
  checked by the same engine the game uses.
- **Daily puzzle**: one puzzle per date, built on the device, with a streak.
- **Hints, undo, restart, pause**, with 3 lives per level.
- **Light, dark and system themes**, sound effects, music and haptics.
- **iPad ready**: the whole UI scales up on tablets for big, crisp boards.
- **Fully offline.** No ads, no tracking, no accounts, no network calls.

| Bundle ID | Version | Minimum iOS | Devices |
|---|---|---|---|
| `com.libaasmahal.arrowescape` | 1.0.0 (1) | 15.0 | iPhone, iPad (portrait) |

## App Store

Everything for App Store Connect is in [store/APP_STORE_LISTING.md](store/APP_STORE_LISTING.md):
name, subtitle, description, keywords, privacy answers, review notes, and the
graphics.

| Asset | Size |
|---|---|
| [App icon](store/app_store_icon_1024.png) | 1024 × 1024 |
| [iPhone 6.9" screenshots](store/app_store/iphone_6.9/) | 1320 × 2868 × 7 |
| [iPad 13" screenshots](store/app_store/ipad_13/) | 2064 × 2752 × 7 |
| [Feature image](store/feature_image.png) | 1920 × 1080 |

<p align="center"><img src="store/icon_preview.png" width="128" alt="App icon" /></p>

## Google Play

Everything for Play Console is in [store/google_play/](store/google_play/):
[listing, Data Safety and content rating answers](store/google_play/PLAY_STORE_LISTING.md),
[privacy policy PDF](store/google_play/Arrow_Escape_Privacy_Policy.pdf), 512 px icon,
1024 × 500 feature graphic, and captioned screenshots for phone, 7" and 10" tablets.

Package name: `com.arrowpuzzle.arrowtricks.arrowgame`. Build with
`flutter build appbundle --release` (needs the git-ignored `android/key.properties`
and `android/keystore/upload-keystore.jks`).

## Build for iOS

Requirements: macOS with Xcode 16 or later, Flutter 3.47+ (Dart 3.13), and an
Apple Developer account for signing.

```bash
flutter pub get
flutter analyze
flutter test
flutter build ios --release
flutter build ipa --release
```

1. Open `ios/Runner.xcworkspace` in Xcode → **Runner** target →
   *Signing & Capabilities*. Pick your team and set your own bundle ID.
2. `flutter build ipa --release` creates `build/ios/ipa/*.ipa`.
3. Upload it with **Transporter** or Xcode → *Window → Organizer*.

To try it on a simulator: `open -a Simulator` then `flutter run`.

## Regenerating assets

All assets are made by scripts in `tool/`. Nothing is downloaded.

| Command | Output |
|---|---|
| `dart run tool/generate_levels.dart` | `assets/levels/world_01..10.json`. Generates and validates all 1000 levels. The output is deterministic. |
| `python3 tool/generate_sounds.py` | Synthesised sound effects and music (WAV). Convert to CAF for iOS with `afconvert -f caff -d LEI16@22050 in.wav assets/sounds/out.caf`. |
| `flutter test tool/render_icons_test.dart` | iOS app icons, launch image, `store/app_store_icon_1024.png` |
| `FLUTTER_ROOT=<flutter sdk> flutter test tool/store_assets_test.dart --update-goldens` | App Store screenshots (iPhone + iPad) and the feature image |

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
ios/Runner/
  AudioBridge.swift              AVAudioPlayer audio channel (ambient session)
  PrivacyInfo.xcprivacy          privacy manifest: no tracking, no data collected
assets/sounds/                   generated sounds (CAF)
assets/levels/                   1000 levels as JSON
test/unit, test/widget, test/integration
tool/                            generators and renderers
```

The engine, models and generators are plain Dart with no Flutter imports.
The UI only calls the engine and plays animations.

## Documents

- [Privacy policy](PRIVACY_POLICY.md)
- [App Store listing](store/APP_STORE_LISTING.md)
- [QA report](QA_REPORT.md)

## About the developer

Made by **Sameer** ([@Sameer348](https://github.com/Sameer348)), an indie
mobile game and app developer who builds Flutter games for iPhone and iPad.

Arrow Escape is free, offline and ad-free. Bugs and ideas are welcome on
the [issue tracker](https://github.com/Sameer348/ARROW-ESCAPE-PUZZLE-GAME/issues).
