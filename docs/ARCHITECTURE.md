# STRYDE: Architecture and Screen Plan

> Studio: CODE & CHAOS (`we build stuff.` | https://codeandchaos.dpdns.org/)
> Platform: Android 7.0+ (API 24+) first; macOS planned later
> Status: Pre-build visual review (v2 HTML viewer updated)

## 1. Visual System (Official Color Palette)

- Background Black: `#0A0B0A`
- Surface Black: `#171917`
- Dark Grey: `#5E625F`
- Light Grey: `#B3BCB5`
- White: `#FFFFFF`
- Accent Lemon Green: `#7FFA88`

Controls use tactile rounded rectangles rather than generic pill buttons, and
the identity laurel wreaths sit in a flex row beside the name so long names
and subtitles never overlap.

## 2. Startup Flow and Local JSON Storage

1. **Launch Splash (2 seconds only):** Displays the STRYDE logo, wordmark, and
   tagline (`Your Strength, Your Story.`) for 2 seconds.
2. **Mandatory First-Time Profile Setup:** New users go straight to Profile
   Setup (name, date of birth, gender, height, weight, goal, experience, weekly
   workout target, daily calorie/protein/water targets, and End-of-Day summary
   time). No main screen or tabs appear until setup is saved.
3. **Returning Users:** After the 2-second splash, opens directly on `Today`.
4. **Private Storage (`stryde_data.json`):** All user profiles, settings,
   chosen cover/profile photos, workouts, food logs, water logs, and archived
   days are written to private app internal storage
   (`context.filesDir/stryde_data.json`).
5. **Clean Uninstall Guarantee:** Zero external/cloud copies are created.
   Uninstalling the Android app automatically removes `stryde_data.json` and
   all app-stored photos.

## 3. Navigation Layout

- **Bottom Navigation Bar (5 core tabs):**
  `Today` | `Train` | `Library` | `Progress` | `Settings`
- **Slide-Out Sidebar Drawer (extra screens):**
  - Nutrition & Calories (offline food note calculator + water tracker)
  - End-of-Day Summary (user-set wrap-up time, default `10:00 PM`)
  - Profile & Milestones
  - Edit Profile & Cover Images
  - Routines & Splits
  - History & Journal
  - Body & Recovery
  - Tools (Barbell Plate Loader & 1RM Calculator)
  - Local JSON Data Inspector

## 4. Daily Nutrition Calculator & End-of-Day Reset

- **Offline Food Note Lookup:** Users type plain meal notes such as
  `2 dosa, 1 bowl sambar, 2 boiled eggs` or `150g chicken breast and rice`.
  Local lookup parses quantities and calculates calories, protein, carbs, fat,
  and fiber without internet.
- **Hydration Tracking:** Quick `+250 ml` and `+500 ml` water controls compared
  against the user's daily target.
- **10:00 PM End-of-Day Sheet:** Users set any reminder time (default `22:00`).
  When the timer fires, a local notification alerts that today's result is
  ready. Opening the sheet shows workouts completed, sets lifted, calories,
  macros, water drunk, streak, and daily note.
- **End the Day Action:** Archives the completed day inside `stryde_data.json`
  and resets food logs, water, and workout counters cleanly for a fresh day.

## 4B. Approved Extra Features

1. **Automatic Warm-Up Set Builder:** Enter a target working weight inside Live
   Session and generate progressive ramp-up sets (`40%`, `60%`, `80%`, rounded
   to `2.5 kg` / `5 lb` increments) tagged `WU` before working sets.
2. **Streak Shield & Joint-Safe Swap:** Protect active streaks on Rest Days,
   Travel Days, or Sore Joint days. Uses real RepDB tags (`knee_safe`: 369,
   `lower_back_safe`: 337, `shoulder_safe`: 317) to suggest safer swaps with
   one-tap replacement.
3. **Custom Food Builder & Meal Favorites:** Save homemade dishes with custom
   serving sizes, calories, protein, carbs, fat, and fiber inside
   `stryde_data.json`, and log them with one tap alongside quick food notes.

## 5. Clean-Room & Licensing Compliance

- **Reference:** `InlitX/GymMane` is GPL-3.0-only with Section 7(b) attribution
  terms. STRYDE is engineered clean-room from scratch in Flutter/Dart under the
  CODE & CHAOS Source-Available View-Only License.
- **Exercise Data:** `RepDB/exercise-dataset` v3 (708 exercises, 1,231 flat
  512 px WebP illustrations, 64 equipment icons, 29 muscle icons, EN/DE/ES
  instructions). `premium-samples/` files are excluded.
- **Required Attribution:** `Exercise data by RepDB (repdb.co)` appears in
  `README.md`, `CREDITS.md`, and Settings > About.
- **Zero Internet Permission:** Android release manifest omits
  `android.permission.INTERNET`.

## 5B. Brand Asset Integration

- Android launcher, round adaptive, and themed monochrome icons integrated from
  the standalone STRYDE logo kit (`#0A0B0A`, `#FFFFFF`, `#7FFA88`, `#B3BCB5`).
- Notification small icon wired to `R.drawable.ic_stat_stryde` (24dp white silhouette).
- Future macOS `.icns` source reserved at `J:\Logo Maker\projects\stryde\kit\exports\macos\stryde-icon-1024.png` (no change to Android build).

## 6. Automated Release Pipeline (Planned on Proceed)

Workflow file: `.github/workflows/release.yml`
- Triggers on semantic tag push (`v*.*.*`) and `workflow_dispatch`
- Builds `STRYDE-[version].apk`, `STRYDE-arm64-v8a-[version].apk`, and
  `SHA256SUMS.txt`
- Publishes plain, everyday-English release highlights via
  `softprops/action-gh-release`
