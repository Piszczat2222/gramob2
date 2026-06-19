# Google Play Console Checklist

## Technical Release

- [x] Production AdMob IDs in `lib/src/ad_service.dart` and `android/app/src/main/AndroidManifest.xml`
- [x] Create upload keystore (`tool/setup_signing.ps1`) and `android/key.properties`
- [x] Build Android App Bundle: `.\tool\build_release.ps1`
- [ ] Enable Play App Signing on first upload
- [ ] Keep upload keystore and passwords out of the repository
- [x] Test on physical Android device

## Store Listing

- [ ] App name: Fusion Stack
- [x] Upload 512×512 icon (`store-assets/app-icon-512.png`)
- [x] Upload feature graphic 1024×500 (`store-assets/feature-graphic.png`)
- [ ] Add 4+ phone screenshots from real gameplay
- [ ] Paste short and full description from `store-assets/store-listing.md` (PL + EN)
- [ ] Set support email in Play Console

## Ads and Privacy

- [ ] Mark the app as containing ads (AdMob)
- [ ] Host privacy policy — `docs/index.html` via GitHub Pages
- [ ] Replace `YOUR_SUPPORT_EMAIL@example.com` in `docs/index.html`
- [ ] Complete Data Safety using `docs/data-safety-answers.md`
- [ ] Disclose local device storage for gameplay progress

## Content Rating

- [ ] Complete content rating questionnaire using `docs/content-rating-notes.md`
- [ ] Confirm no gambling, no real-money purchases, no user-generated content

## AdMob

- [x] App created in AdMob (`com.patryk.fusionstack`)
- [x] Rewarded and interstitial ad units created
- [ ] Link AdMob app to Play Console (Linked services)

## Internal Testing

- [ ] Upload first AAB to internal testing track
- [ ] Verify install, launch, drop/merge loop, upgrades, offline coins
- [ ] Verify rewarded ad flows and game over interstitial
- [ ] Check pre-launch report before production rollout

## Full guide

See `RELEASE_GUIDE.md` for step-by-step instructions.
