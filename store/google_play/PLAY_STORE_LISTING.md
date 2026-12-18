# Google Play Console: Arrow Escape

Copy these answers into Play Console. Play's character limits are in brackets.

| | |
|---|---|
| Package name | `com.arrowpuzzle.arrowtricks.arrowgame` |
| Version | 1.0.0 (version code 1) |
| Upload file | `arrow_escape_puzzle/release/ArrowEscape-1.0.0.aab` (not in git) |
| App or game | Game |
| Free or paid | Free |
| Default language | English (United States) – en-US |

---

## 1. Main store listing

### App name [30]
```
Arrow Escape: Sunset Puzzle
```

### Short description [80]
```
Tap arrows to slide them off the board. 1000 offline logic puzzles, no ads.
```

### Full description [4000]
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

MADE FOR PHONES AND TABLETS
• Big, crisp boards on every screen size.
• Light, dark and system themes.
• Relaxing music, satisfying sounds and gentle vibration, all optional.

100% OFFLINE. NO ADS. NO TRACKING.
No account, no sign-in, no ads and no data collection. The game does not even ask for internet permission. Your progress stays on your phone.

Tap. Slide. Escape!
```

### Graphics

| Play Console field | File | Size |
|---|---|---|
| App icon | `icon_512.png` | 512 × 512 PNG |
| Feature graphic | `feature_graphic_1024x500.png` | 1024 × 500 PNG |
| Phone screenshots (2–8) | `screenshots/phone/1…7` | 1080 × 1920 |
| 7-inch tablet screenshots | `screenshots/tablet_7in/1…7` | 1200 × 1920 |
| 10-inch tablet screenshots | `screenshots/tablet_10in/1…7` | 1600 × 2560 |

Upload the screenshots in number order. Their captions are printed on the images:

1. **Tap. Slide. Escape!** – Clear every arrow from the board
2. **1000 Levels** – 10 worlds from Beginner to Ultimate
3. **Stuck? Get a Smart Hint** – Hints show a safe move. You decide.
4. **A New Puzzle Every Day** – Keep your streak alive
5. **Earn All 3 Stars** – Plan ahead. Every life counts.
6. **Gorgeous Dark Mode** – Easy on the eyes, day or night
7. **100% Offline, No Ads** – No account. No tracking. Just puzzles.

### Category and contact
- App category: **Game → Puzzle**
- Tags (pick up to 5): Puzzle, Logic, Brain games, Offline, Casual
- Email: officiallsatyammishra@gmail.com
- Website (optional): https://github.com/Sameer348/ARROW-ESCAPE-PUZZLE-GAME

---

## 2. App content (Policy → App content)

### Privacy policy
Paste the Google Drive link of `Arrow_Escape_Privacy_Policy.pdf`.
In Drive set sharing to **"Anyone with the link → Viewer"**, otherwise Google cannot open it.
(A ready web version also exists: https://sameer348.github.io/ARROW-ESCAPE-PUZZLE-GAME/privacy.html)

### Terms of Service (optional)
Google does not require it, but it is ready: upload `Arrow_Escape_Terms_of_Service.pdf` to Drive if you want a link.

### Inside the app
Settings → About has **Privacy Policy** (full policy + contact email) and **Terms of Service**, so both are visible in the game itself.

### Ads
**No, my app does not contain ads.**

### App access
**All functionality is available without any access restrictions.** (No login.)

### Content rating (IARC questionnaire)
- Category: **Game**
- Violence: No · Fear/horror: No · Sexuality: No · Language: No
- Controlled substances (drugs, alcohol, tobacco): No
- Gambling or simulated gambling: No
- Users can interact or exchange content: No
- Shares user location: No
- Allows digital purchases: No
- Unrestricted internet / web browser: No

Expected result: **Everyone / PEGI 3 / IARC 3+**.

### Target audience and content
- Recommended age groups: **13–15, 16–17, 18 and over**
  (Selecting under 13 puts the app in the Families policy and adds extra review. The game is safe for kids, so you can add younger groups later.)
- Could unintentionally appeal to children: **No**, it is a general logic puzzle.

### News app: **No** · Government app: **No** · Financial features: **None** · Health: **None**
### COVID-19 contact tracing: **No** · Data deletion URL: not needed (no accounts)

---

## 3. Data safety form

| Question | Answer |
|---|---|
| Does your app collect or share any of the required user data types? | **No** |
| (Then Play skips the data-type list and encryption questions.) | |
| Is all of the user data collected by your app encrypted in transit? | Not asked (nothing is collected) |
| Do you provide a way for users to request that their data is deleted? | Not asked |

The store page will then show: **"No data collected · No data shared with third parties."**

Why this is true for this build:
- The release AAB requests **no INTERNET permission** and no other user permissions (checked in the merged release manifest).
- No ads, analytics, Firebase, Play Services or crash-reporting libraries are included.
- Progress is saved only on the device (SharedPreferences), and Android backup is disabled.

### Short "data collection" text (if a form or reviewer asks)
```
Arrow Escape does not collect any user data. It has no account, ads, analytics or tracking, and it cannot connect to the internet. Game progress and settings are stored only on the user's device and can be deleted with Settings → Reset game progress or by uninstalling the app.
```

---

## 4. Release
1. Testing → Internal testing (or Closed testing) → Create release → upload `ArrowEscape-1.0.0.aab`.
2. Play App Signing: accept the default (Google manages the app signing key). Our keystore is the **upload key**.
3. Release name: `1.0.0 (1)` · Release notes:
```
First release: 1000 levels, a daily puzzle, hints, undo, dark mode and full offline play.
```
4. Countries: all, **except China** (Play is not available there anyway).

## 5. Upload key (keep private, never upload)
- File: `android/keystore/upload-keystore.jks` · alias `upload`
- Passwords are in `android/key.properties` (git-ignored).
- **Back up the .jks file and password.** Every future update must be signed with the same upload key.
