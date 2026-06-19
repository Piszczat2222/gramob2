# Fusion Stack — Release Guide (Google Play)

Step-by-step guide to publish Fusion Stack on Google Play.

**Package name:** `com.patryk.fusionstack`  
**Current version:** `1.0.0+1` (see `pubspec.yaml`)

---

## Before you start

You need:

1. [Google Play Developer account](https://play.google.com/console) — $25 one-time fee, identity verification (may take a few days)
2. Support email address (replace `YOUR_SUPPORT_EMAIL@example.com` in privacy docs)
3. GitHub account (for hosting privacy policy — simplest free option)
4. AdMob account — already configured with production ad units

---

## Step 1 — Create upload keystore

**Automated (recommended):**

```powershell
.\tool\setup_signing.ps1
```

This creates `android/upload-keystore.jks`, `android/key.properties`, and saves passwords to `android/signing-credentials.local.txt`.

**Manual alternative:**

```powershell
keytool -genkey -v -keystore upload-keystore.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload
```

- Store the `.jks` file and passwords in a password manager
- **Never commit** the keystore or `key.properties` to git

Copy the keystore to a safe location, e.g. `android/upload-keystore.jks` (gitignored).

Create `android/key.properties` from the example:

```powershell
Copy-Item android\key.properties.example android\key.properties
# Edit key.properties with your real passwords and storeFile path
```

---

## Step 2 — Build release App Bundle (AAB)

```powershell
.\tool\build_release.ps1
```

Output file:

```
build\app\outputs\bundle\release\app-release.aab
```

Upload this file to Play Console — not the APK.

If `key.properties` is missing, the build uses debug signing (fine for local testing, not for production).

---

## Step 3 — Host privacy policy (GitHub Pages)

1. Push this repo to GitHub
2. Replace `YOUR_SUPPORT_EMAIL@example.com` in:
   - `docs/index.html`
   - `docs/privacy-policy.md`
3. GitHub repo → **Settings → Pages**
4. Source: branch `master`, folder **`/docs`**
5. Your URL will be: `https://<username>.github.io/<repo>/`

Use this URL in Play Console → App content → Privacy policy.

---

## Step 4 — Create app in Play Console

1. Open [Play Console](https://play.google.com/console)
2. **Create app** → name: Fusion Stack
3. Default language: **Polish** (add English translation later)
4. App or game: **Game**
5. Free or paid: **Free**
6. Declarations: ads yes, not primarily for children (unless you configure otherwise)

---

## Step 5 — Set up Play App Signing

On first AAB upload, Play Console will ask about app signing:

- Choose **Google Play App Signing** (recommended)
- Google holds the production key; you keep the upload keystore

---

## Step 6 — Internal testing release

1. **Release → Testing → Internal testing**
2. Create new release → upload `app-release.aab`
3. Add release notes (e.g. "Initial internal test build")
4. Save → review → start rollout to internal testers
5. Add your Google account as internal tester
6. Install from the opt-in link and test:
   - Launch, play, merge, game over
   - Shop upgrades, offline coins, achievements
   - Rewarded ads (undo, remove row, 2× coins)
   - Interstitial after game over (min. 4 min between shows)

---

## Step 7 — Store listing

**Grow → Store presence → Main store listing**

| Field | Source |
|-------|--------|
| App name | Fusion Stack |
| Short description | `store-assets/store-listing.md` (PL) |
| Full description | `store-assets/store-listing.md` (PL) |
| App icon | 512×512 PNG |
| Feature graphic | 1024×500 — see `store-assets/README.md` |
| Screenshots | 4+ from phone — see `store-assets/README.md` |
| Contact email | Your support email |

Add **English** translation with EN texts from `store-listing.md`.

Category: **Games → Casual**

---

## Step 8 — App content (Policy)

Complete all sections under **Policy → App content**:

| Section | Guide |
|---------|-------|
| Privacy policy | GitHub Pages URL from Step 3 |
| Ads | Contains ads — Yes; AdMob |
| Data safety | `docs/data-safety-answers.md` |
| Content rating | `docs/content-rating-notes.md` |
| Target audience | General; not Designed for Families |
| News app / COVID / etc. | Not applicable |

---

## Step 9 — Link AdMob and Play

1. [AdMob Console](https://admob.google.com) → your Fusion Stack app
2. **App settings → Linked services** → link Google Play app
3. Ensure package name matches: `com.patryk.fusionstack`

Ad units already in the project:

| Type | Location |
|------|----------|
| App ID | `android/app/src/main/AndroidManifest.xml` |
| Rewarded | `lib/src/ad_service.dart` |
| Interstitial | `lib/src/ad_service.dart` |

---

## Step 10 — Pre-launch and production

1. Wait for **Pre-launch report** on internal track — fix critical issues
2. Complete all Play Console checklist items (green checks)
3. **Release → Production** → promote from internal testing or create production release
4. Start with **staged rollout** (10% → 50% → 100%)
5. Monitor **Android vitals** and AdMob revenue after launch

---

## Updating the app later

1. Bump version in `pubspec.yaml` — e.g. `1.0.1+2` (versionName+versionCode)
2. Run `.\tool\build_release.ps1`
3. Upload new AAB to Play Console
4. Use the **same upload keystore** every time

---

## File reference

| File | Purpose |
|------|---------|
| `android/key.properties.example` | Signing template |
| `tool/build_release.ps1` | Build AAB script |
| `docs/index.html` | Hosted privacy policy |
| `store-assets/store-listing.md` | Store texts PL + EN |
| `store-assets/README.md` | Screenshot and graphic specs |
| `docs/data-safety-answers.md` | Data Safety form |
| `docs/content-rating-notes.md` | IARC questionnaire |
| `PLAY_CONSOLE_CHECKLIST.md` | Quick checklist |

---

See also **`docs/MANUAL_STEPS_ONLY.md`** for the shortest list of what only you can do (Play Console login, GitHub, email).

**Build fails — JAVA_HOME invalid**  
Set `JAVA_HOME` to `C:\Program Files\Eclipse Adoptium\jdk-17.0.14.7-hotspot` (or fix system env var). The build script sets this automatically.

**Ads not showing**  
New AdMob units can take up to an hour. Check device internet, AdMob account status, and that production IDs are in the build you installed.

**Upload rejected — debug signing**  
Create `android/key.properties` and rebuild with your upload keystore.
