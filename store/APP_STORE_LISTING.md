# App Store listing: Arrow Escape

Copy these fields into App Store Connect. The character limits are Apple's.

## App information

| Field | Value |
|---|---|
| Name (max 30) | **Arrow Escape: Sunset Puzzle** |
| Subtitle (max 30) | **1000 Offline Brain Teasers** |
| Bundle ID | `com.libaasmahal.arrowescape` (Libaas Mahal team `B365NP3ZV8`, Apple ID 6846705443) |
| SKU | `arrowescape-ios-001` |
| Primary category | Games → Puzzle |
| Secondary category | Games → Board |
| Age rating | 4+ (answer **None** to every question in the age-rating form) |
| Price | Free |
| Availability | 174 countries, **not China mainland** |
| In-app purchases | None |
| Devices | iPhone and iPad (iOS 15.0 or later), portrait |
| Copyright | 2026 LIBAAS MAHAL TRADERS SMC-PRIVATE LIMITED |

## Promotional text (max 170)

```
Tap an arrow, watch it slide away. Plan the right order to clear the board. 1000 levels, a daily puzzle and zero ads.
```

## Description (max 4000)

```
Can you set every arrow free?

Arrow Escape is a calm, clever puzzle game. Every board is packed with arrows. Tap one and it slides straight off the board, but only if nothing is in its way. Bump into another arrow and you lose a life. Find the right order and clear them all.

EASY TO LEARN, HARD TO PUT DOWN
• One tap to play. No timers, no pressure.
• Each arrow only moves the way it points.
• Three lives per level. Lose them all and try again.
• Finish with all lives left to earn 3 stars.

1000 LEVELS IN 10 WORLDS
From Beginner to Ultimate, boards grow bigger and the chains of blocking arrows get longer. Every single level has been checked to be solvable.

A NEW PUZZLE EVERY DAY
A fresh daily puzzle is made right on your device each day. Solve it to grow your streak and earn bonus hints.

HELPFUL, NOT PUSHY
• Smart hints show you one safe move.
• Undo a step or restart any time.
• Pause whenever you like. Your level is saved.

MADE FOR iPHONE AND iPAD
• Big, crisp boards on every screen size.
• Light, dark and system themes.
• Relaxing music, satisfying sounds and gentle haptics, all optional.

100% OFFLINE. NO ADS. NO TRACKING.
No account, no sign-in, no ads and no data collection. The game never connects to the internet. Your progress stays on your device.

Tap. Slide. Escape!
```

## Keywords (max 100, comma separated, no spaces)

```
arrow,puzzle,logic,brain,offline,maze,escape,tap,unblock,daily,relax,mind,strategy,iq,board
```

## What's New (version 1.0.0)

```
First release: 1000 levels, a daily puzzle, hints, undo, dark mode and full offline play.
```

## URLs

| Field | URL |
|---|---|
| Privacy Policy URL | https://sameer348.github.io/ARROW-ESCAPE-PUZZLE-GAME/privacy.html |
| Support URL | https://github.com/Sameer348/ARROW-ESCAPE-PUZZLE-GAME/issues |
| Marketing URL (optional) | https://github.com/Sameer348/ARROW-ESCAPE-PUZZLE-GAME |

## App Privacy ("nutrition label")

- **Data collection:** choose **"No, we do not collect data from this app."**
- Tracking: **No**. The app never shows the App Tracking Transparency prompt.
- The privacy manifest (`ios/Runner/PrivacyInfo.xcprivacy`) declares no
  tracking, no collected data and one required-reason API: UserDefaults
  (`CA92.1`, the app's own settings and progress).

## Export compliance

`ITSAppUsesNonExemptEncryption` is `false` in `Info.plist`, so App Store
Connect will not ask the encryption question for each build.

## App Review notes

```
Arrow Escape is a fully offline puzzle game. No login, no network access, no in-app purchases and no ads. Tap an arrow to slide it off the board; tap a blocked arrow and you lose one of three lives. Use the Hint button (lightbulb) to see a safe move.
```

## Graphics

| Asset | Size | File |
|---|---|---|
| App icon | 1024 × 1024, no transparency | [`app_store_icon_1024.png`](app_store_icon_1024.png) (also in the Xcode asset catalog) |
| iPhone 6.9" screenshots | 1320 × 2868 | [`app_store/iphone_6.9/`](app_store/iphone_6.9/) (7 images) |
| iPad 13" screenshots | 2064 × 2752 | [`app_store/ipad_13/`](app_store/ipad_13/) (7 images) |
| Feature / promo image | 1920 × 1080 | [`feature_image.png`](feature_image.png) for the website, social posts or an App Store "In-App Event"/featuring nomination |

Upload the screenshots in this order:

1. Tap. Slide. Escape!
2. 1000 Levels
3. Stuck? Get a Smart Hint
4. A New Puzzle Every Day
5. Earn All 3 Stars
6. Gorgeous Dark Mode
7. 100% Offline, No Ads

Apple scales the 6.9" and 13" sets down for smaller devices, so these two
sets are all App Store Connect needs.

## Before you submit

1. In Xcode, open `ios/Runner.xcworkspace`, select the **Runner** target →
   *Signing & Capabilities*, choose your team and set your own bundle ID.
2. `flutter build ipa --release`
3. Upload `build/ios/ipa/*.ipa` with **Transporter** or Xcode's Organizer.
