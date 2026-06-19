# Data Safety — Google Play Console Answers

Use this when filling **Policy → App content → Data safety** for Fusion Stack.

Verify against the latest [Google Mobile Ads SDK disclosure](https://developers.google.com/admob/android/privacy) before submitting — SDK requirements can change.

App package: `com.patryk.fusionstack`

---

## Overview

| Question | Answer |
|----------|--------|
| Does your app collect or share user data? | **Yes** |
| Is all user data encrypted in transit? | **Not applicable** — no developer backend; AdMob handles its own connections |
| Can users request data deletion? | **Yes** — uninstall app or clear app data in Android settings |
| Committed to Play Families Policy? | **No** (general audience, not targeting children under 13) |

---

## Data collected BY THE APP (developer)

### App activity / Other — gameplay save (local only)

| Field | Value |
|-------|-------|
| Collected? | Yes |
| Shared? | No |
| Processed ephemerally? | No |
| Required or optional? | Required for save feature |
| Purpose | App functionality |
| Storage | On device only (`shared_preferences`) |

**What is stored locally:**
- Coin balance and upgrade levels
- Achievement progress
- Best scores and highest tile
- Last save timestamp (offline coins)
- Ad boost timer state

**Not collected by developer:** name, email, phone, location, photos, contacts, financial info.

---

## Data collected BY THIRD-PARTY SDK (Google AdMob)

Declare per Google's current AdMob / Play Data Safety guidance. Typically includes:

| Data type | Collected | Shared | Purpose |
|-----------|-----------|--------|---------|
| Device or other IDs | Yes | Yes (Google/ad partners) | Advertising |
| App interactions (ad views, clicks) | Yes | Yes | Advertising, Analytics |
| Diagnostics (crash, performance) | May apply per SDK version | Per Google disclosure | Analytics |
| Approximate location | May apply per SDK | Per Google disclosure | Advertising |

**Steps in Play Console:**
1. Open Data safety → **Start**
2. When asked about third-party SDK data, indicate AdMob may collect data on your behalf
3. Use **Import from SDK** if Play offers Google Mobile Ads template
4. Cross-check with AdMob console → **App settings → Data safety**

---

## Security practices

- Data encrypted in transit: N/A for local-only save; AdMob uses HTTPS
- Users can request deletion: Yes (uninstall / clear storage)
- Independent security review: No

---

## Quick checklist

- [ ] Mark app as **Contains ads**
- [ ] Privacy policy URL points to hosted `docs/index.html` (GitHub Pages)
- [ ] Support email matches privacy policy
- [ ] No account creation — no "Personal info → Email" from your app code
- [ ] No in-app purchases declared
