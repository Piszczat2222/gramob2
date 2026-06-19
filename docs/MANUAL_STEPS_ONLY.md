# Tylko to musisz zrobić sam (reszta jest gotowa)

Poniższe kroki wymagają Twojego konta Google / GitHub — nie da się ich zrobić automatycznie.

---

## 1. Zapisz hasła keystore (2 min)

Otwórz plik **`android/signing-credentials.local.txt`** (tylko na Twoim PC).

Skopiuj hasła do menedżera haseł. Zrób kopię zapasową **`android/upload-keystore.jks`** (pendrive / chmura prywatna).

Bez tego nie zaktualizujesz gry w sklepie.

---

## 2. E-mail wsparcia (1 min)

Zamień `YOUR_SUPPORT_EMAIL@example.com` na swój e-mail w:

- `docs/index.html`
- `docs/privacy-policy.md`

---

## 3. GitHub + polityka prywatności (10 min)

Repo nie ma jeszcze zdalnego GitHub. Wykonaj:

```powershell
git remote add origin https://github.com/Piszczat2222/gramob2.git
git push -u origin master
```

Potem na GitHubie: **Settings → Pages → Source: master, folder `/docs`**.

URL polityki: `https://piszczat2222.github.io/gramob2/`

---

## 4. Konto Google Play Developer (jednorazowo)

- https://play.google.com/console — opłata **$25**
- Weryfikacja tożsamości może potrwać kilka dni

---

## 5. Play Console — wgranie i formularze

Gotowe pliki:

| Co | Gdzie |
|----|--------|
| **AAB do uploadu** | `build/app/outputs/bundle/release/app-release.aab` |
| Ikona 512×512 | `store-assets/app-icon-512.png` |
| Feature graphic | `store-assets/feature-graphic.png` |
| Opisy PL+EN | `store-assets/store-listing.md` |
| Data Safety | `docs/data-safety-answers.md` |
| Content rating | `docs/content-rating-notes.md` |
| Pełna instrukcja | `RELEASE_GUIDE.md` |

Screenshoty: zrób 4 zrzuty z telefonu (menu, gra, sklep, odznaki) i wgraj w listing — telefon nie był podłączony podczas automatyzacji.

W Play Console:

1. Utwórz aplikację → `com.patryk.fusionstack`
2. **Internal testing** → upload AAB
3. Store listing → wklej teksty + grafiki
4. App content → privacy URL, ads, data safety, rating
5. AdMob → połącz z Play (Linked services)

---

## Co już zrobiłem za Ciebie

- [x] Keystore + `key.properties`
- [x] Podpisany build release (AAB)
- [x] Dokumenty Play Store (opisy, data safety, rating)
- [x] Polityka prywatności HTML (GitHub Pages)
- [x] Ikona sklepu 512×512
- [x] Feature graphic 1024×500
- [x] Skrypty `tool/setup_signing.ps1` i `tool/build_release.ps1`
