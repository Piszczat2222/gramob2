# Fusion Stack

Endless drop-and-merge arcade game for Android. Blocks fall with numbers — move left/right, tap to drop faster, merge matching neighbors, chase high scores and upgrades.

## Features

- 5×8 grid (expandable to 6 columns via upgrade).
- Drop, merge, combo, and game-over loop.
- 8 permanent meta-upgrades.
- Achievement badges with coin rewards.
- Offline coin earnings (8h base cap, extendable).
- AdMob: banner, rewarded (undo / remove row / 2× coins / 2× score), interstitial after game over.
- Local save via `shared_preferences`.

## Setup

```powershell
flutter pub get
flutter test
flutter analyze
flutter build appbundle
```

Uses Google AdMob **test** IDs. Replace them in `lib/src/ad_service.dart` and `android/app/src/main/AndroidManifest.xml` before release.

See `PRIVACY_POLICY.md` and `PLAY_CONSOLE_CHECKLIST.md` for Play Store prep.
