# Google Play Console Checklist

## Technical Release

- Build Android App Bundle: `flutter build appbundle --release`.
- Replace all AdMob test IDs in `lib/src/ad_service.dart` and `android/app/src/main/AndroidManifest.xml`.
- Enable Play App Signing.
- Use a private upload key and keep it out of the repository.
- Test on at least one physical Android device and one emulator.

## Store Listing

- App name: Fusion Stack.
- Upload 512x512 icon.
- Add phone screenshots from real gameplay.
- Add short and full description.
- Add support email.

## Ads and Privacy

- Mark the app as containing ads.
- Link a hosted privacy policy URL based on `PRIVACY_POLICY.md`.
- Complete Data Safety for Google Mobile Ads SDK.
- Disclose local device storage for gameplay progress.

## Content Rating

- Complete the Play Console content rating questionnaire.
- Confirm no gambling, no real-money purchases, and no user-generated content.

## Internal Testing

- Upload the first AAB to an internal testing track.
- Verify install, launch, drop/merge loop, upgrades, offline coins, rewarded ad flows, and game over screen.
- Check Android vitals and pre-launch report before production rollout.
