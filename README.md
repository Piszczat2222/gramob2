# Fusion Stack

Endless drop-and-merge arcade game for Android. Blocks fall with numbers — move left/right, tap to drop faster, merge matching neighbors, chase high scores and upgrades.

## Features

- 5×8 grid (expandable to 6 columns via upgrade).
- Drop, merge, combo, and game-over loop.
- 8 permanent meta-upgrades.
- Achievement badges with coin rewards.
- Offline coin earnings (8h base cap, extendable).
- AdMob: rewarded (undo / remove row / 2× coins), interstitial after game over.
- Local save via `shared_preferences`.

## Setup

```powershell
flutter pub get
flutter test
flutter analyze
```

## Release build (Google Play)

1. Create upload keystore and `android/key.properties` — see `android/key.properties.example`
2. Build App Bundle:

```powershell
.\tool\build_release.ps1
```

3. Upload `build/app/outputs/bundle/release/app-release.aab` to Play Console

Full instructions: **`RELEASE_GUIDE.md`**

## Play Store assets

| File | Purpose |
|------|---------|
| `RELEASE_GUIDE.md` | Step-by-step Play Console guide |
| `PLAY_CONSOLE_CHECKLIST.md` | Quick checklist |
| `store-assets/store-listing.md` | Store descriptions (PL + EN) |
| `store-assets/README.md` | Screenshots and graphics specs |
| `docs/index.html` | Privacy policy for GitHub Pages |
| `docs/data-safety-answers.md` | Data Safety form answers |
| `docs/content-rating-notes.md` | Content rating questionnaire |

## AdMob

Production ad units are configured in `lib/src/ad_service.dart` and `android/app/src/main/AndroidManifest.xml`.
