# QA Report: Arrow Escape Puzzle 1.0.0 (build 1)

Date: 10 December 2026 · Flutter 3.47.0 · Dart 3.13.0 · macOS host

## 1. Static analysis

`flutter analyze`: **No issues found.**

## 2. Automated tests

`flutter test`: **62 tests, all passed.**

| Suite | File | What it covers |
|---|---|---|
| Unit | `test/unit/engine_test.dart` | Arrow cells and JSON, exit paths in all 4 directions, bounds, overlap, first blocker, an arrow never blocks itself, escape, blocked tap and life loss, input locked while an arrow moves, completion, failing at 0 lives, undo (lives not restored, multiple undos, refused during movement), restart, hint (free and most helpful), pause/resume, snapshot/restore, solver, deadlock detection, depth |
| Unit | `test/unit/levels_test.dart` | **All 1000 levels**: ids, worlds, validator, a full replay through the real engine, assets matching the deterministic generator, difficulty rising per world, the validator rejecting broken levels, daily puzzle (same date gives the same puzzle, and 366 days validated) |
| Unit | `test/unit/progress_test.dart` | Unlocking, stars (best kept), hint rewards, saving and restoring, repair of corrupted save data, reset, settings persistence, score formula, daily reward once per date and streak rules, GameController hint/complete/session |
| Widget | `test/widget/screens_test.dart` | Home (buttons, stats, 320×568 without overflow, dark theme), gameplay (HUD, board, toolbar; level 1000 on a 320×568 screen with cells ≥ 26 dp), pause, level select (locked/unlocked/stars, world switching), settings (toggles, theme, version, privacy text, reset with confirm and cancel), completion dialog, game-over dialog |
| Integration | `test/integration/app_flow_test.dart` | Full app driven by board taps: complete a level and go to the next, blocked taps → game over → retry, undo ×2 and restart, hint, navigating worlds 1→10, progress surviving an app restart with Continue resuming mid-level, daily puzzle played with **every network connection blocked** (0 attempts) |

The integration flows run headless under `flutter test`. They drive the real
widget tree, gestures, animations, engine and storage. **They were not run on
a physical device or emulator**: none was connected, and the Mac had only
2–4 GB of free disk.

## 3. Level validation

`dart run tool/generate_levels.dart` generated and validated 1000/1000
levels. Each level was checked for:

- grid coordinates in range, no out-of-bounds cells, no overlapping arrows
- valid directions and lengths, and ids 0..n-1
- a stored solution that is a full permutation and clears the board in the
  real `PuzzleEngine` without losing a life
- solvability confirmed separately by `PuzzleSolver`

## 4. Privacy audit

| Check | Result |
|---|---|
| `pubspec.yaml` dependencies | `flutter`, `shared_preferences` only |
| Transitive Dart packages | shared_preferences platform packages, path_provider (desktop only), jni, ffi, collection, meta, vector_math… None are ads, analytics or network packages. |
| Android release runtime libraries | androidx.*, Kotlin stdlib/coroutines/serialization, okio (local file I/O for DataStore), relinker, guava listenablefuture, Flutter engine. **No Firebase, Play Services, ads, analytics or crash reporting.** |
| `src/main/AndroidManifest.xml` | `tools:node="remove"` for INTERNET, ACCESS_NETWORK_STATE, AD_ID and the AdServices permissions, so no library can add them back. `allowBackup=false` and backup rules exclude all data. |
| Merged **release** manifest | The only permission is `com.yourstudio.arrowpuzzle.DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION`, an AndroidX signature-level permission private to the app. `android.permission.DUMP` appears only as the *protection* on AndroidX's ProfileInstallReceiver (only adb can call it). It is not requested. |
| Release APK (`aapt2 dump permissions`) | Same as above. **No INTERNET.** |
| AAB manifest | Same as above |
| Debug manifest | Keeps INTERNET for Flutter hot reload. Debug builds only. |
| Dart source scan | No `http`, sockets, `dart:io` networking, URL launching or remote config |
| Runtime network test | Daily-puzzle flow run with `HttpOverrides` that fail any connection: 0 attempts |
| Personal data | None requested or stored. Saved data is game progress and settings only. |

Conclusion: the privacy statement shown in the app is accurate for this build.

## 5. iOS build

| Check | Result |
|---|---|
| `flutter build ios --release --no-codesign` | **Built** `Runner.app` (18.3 MB) with Xcode 27.0 |
| Bundle contents | `PrivacyInfo.xcprivacy`, 9 sounds in `assets/sounds/*.caf`, frameworks: App, Flutter, shared_preferences_foundation only |
| `Info.plist` | Display name "Arrow Escape", iOS 15.0+, iPhone + iPad, portrait only, `UIRequiresFullScreen`, `ITSAppUsesNonExemptEncryption = false` |
| Privacy manifest | No tracking, no collected data, UserDefaults reason `CA92.1` |
| App icons | 15 sizes plus 1024 marketing icon, square with no alpha channel |
| iPad layout | UI zoom of up to 1.5× on tablets (checked in the 2064 × 2752 renders) |

Not yet checked: running on a simulator or a real iPhone/iPad (the
simulator was busy), and listening to the iOS audio bridge. Signing and
upload need the developer's own Apple team.

## 6. Android build (earlier, not used for the App Store)

| Artifact | Size | SHA-256 |
|---|---|---|
| `release/ArrowEscapePuzzle-1.0.0.apk` | 49.8 MB (universal: arm64, armv7, x86_64) | `bf962b5026b7a43242907dc5b22d5e4215b9075f126a586dc7471000f40d7a11` |
| `release/ArrowEscapePuzzle-1.0.0.aab` | 49.4 MB (Play delivers per-ABI splits, about 15–20 MB) | `937970ca7284f4f9e71fdd96952779f30d14b269fb2a9e549f81ff226d555464` |

Signed with the local upload key (`apksigner verify` OK; certificate
`CN=Arrow Escape Puzzle, O=Your Studio, C=US`). R8 minification and
resource shrinking are on.

## 7. Known limitations

- Device coverage is one phone so far. Audio playback (the
  Kotlin SoundPool/MediaPlayer bridge), haptics, splash and icons still need a
  check on a device.
- Undo history is not saved when you leave a level. Continue restores the
  board, lives and moves, but not undo.
- `com.yourstudio.arrowpuzzle` is a placeholder studio ID. Change it before
  publishing, because the ID cannot change after the first store upload.
- Tested on a Samsung Galaxy S10 (Android 12): it installs, launches and gameplay works. Sound and haptics still need a confirmation by ear and by feel.
