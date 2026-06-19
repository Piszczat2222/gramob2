# Content Rating (IARC) — Questionnaire Notes

Use when completing **Policy → App content → Content ratings** in Play Console.

Game: **Fusion Stack** — casual drop-and-merge puzzle, ad-supported, no IAP.

---

## Expected answers

| Topic | Answer | Notes |
|-------|--------|-------|
| Category | Game | |
| Violence | None or very mild | Abstract numbered tiles only; no realistic violence |
| Sexuality | None | |
| Language | None | No profanity in UI |
| Controlled substances | None | |
| Gambling / simulated gambling | No | Coins are in-game only, no real-money gambling |
| Real-money purchases | No | No IAP, no subscriptions |
| User-generated content | No | |
| Location sharing | No | App does not request location permission |
| Personal info collection | No direct collection | AdMob handles ad-related data per its policies |
| Ads | Yes | Google AdMob — rewarded and interstitial |
| Internet access | Yes | For ads |
| Unrestricted web access | No | |
| Social features / chat | No | |
| Shares user data with third parties | Via ads SDK only | Declare AdMob in questionnaire |

---

## Target audience

- **Recommended:** General audience (not "Designed for Families" unless you configure AdMob child-directed settings)
- **Age:** Casual puzzle for teens and adults; if asked, 13+ or general without child-specific targeting

---

## Why not "Designed for Families"

Fusion Stack uses AdMob with standard ad serving. Family program requires stricter ad and content rules. Stay on general audience unless you reconfigure AdMob for child-directed treatment.

---

## After submission

IARC assigns ratings (e.g. PEGI 3, ESRB Everyone). Review the generated certificate in Play Console before publishing.
