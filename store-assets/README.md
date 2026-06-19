# Store Assets — Fusion Stack

Graphics required for Google Play Console store listing.

---

## Required assets

| Asset | Size | Format | Status |
|-------|------|--------|--------|
| App icon | 512 × 512 px | 32-bit PNG | Export from `assets/images/app_icon.png` |
| Phone screenshots | min. 2, recommended 4–8 | PNG or JPEG | **Capture from device** |
| Feature graphic | 1024 × 500 px | PNG or JPEG | **Create manually** |
| Short description | 80 chars | text | See `store-listing.md` |
| Full description | 4000 chars | text | See `store-listing.md` |

Tablet screenshots are optional for initial launch.

---

## Screenshots to capture

Take screenshots on your phone (Power + Volume Down on most Android devices). Use portrait orientation.

Suggested screens:

1. **Main menu** — title, best score, coins, PLAY button
2. **Gameplay** — active board with falling/merged tiles
3. **Shop** — upgrade list with coin costs
4. **Badges** — achievement screen
5. **Game over** — final score and options (optional)

Tips:
- Hide status bar clutter if possible (or crop in an editor)
- Use consistent device — all shots from the same phone look better in the store
- Minimum dimension: 320 px; maximum: 3840 px per side

Save files here when ready:

```
store-assets/screenshots/
  01-main-menu.png
  02-gameplay.png
  03-shop.png
  04-badges.png
```

---

## Feature graphic (1024 × 500)

Banner shown at the top of your Play Store listing. Create in Canva, Figma, or any image editor.

Suggested content:
- Dark background (`#0D1117`) matching the app theme
- App icon or layers icon
- Title: **Fusion Stack**
- Tagline: **Drop. Merge. Stack.**
- Optional: subtle green accent (`#43A047`)

Save as: `store-assets/feature-graphic.png`

---

## App icon for store (512 × 512)

If `assets/images/app_icon.png` is not exactly 512×512, resize/export without transparency issues:

```powershell
# Or use any image editor to export 512x512 PNG
```

Upload the 512×512 version in Play Console → Store listing → App icon.

---

## Checklist before upload

- [ ] 512×512 app icon ready
- [ ] 1024×500 feature graphic ready
- [ ] At least 2 phone screenshots
- [ ] Texts copied from `store-listing.md`
- [ ] Privacy policy hosted (GitHub Pages URL)
- [ ] Support email set in Play Console
