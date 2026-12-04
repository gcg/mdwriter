# Play Store launch

Everything the Play Console asks for, in the order it asks. Assets and listing text are in
`fastlane/metadata/android/en-US/` (the layout `fastlane supply` reads, but you can upload by hand).

## 0. Two things to settle first

**Signing key (decide before the first upload; it cannot be changed later).**
Play signs every app with an *app signing key* that it keeps. Recommended: give Play your existing key
(`~/.config/mdwriter/release.jks`). Then the phones that already run a `make install` build update from
the Play Store in place, notes kept. If Play generates a new key instead, those phones must export their notes,
uninstall and reinstall from Play.

1. Console > Create app > ... > Test and release > Setup > App signing > **Use a different key** >
   **Export and upload a key from Java keystore**. Download `pepk.jar` and the encryption key from that page and
   run the command it shows against `~/.config/mdwriter/release.jks` (alias and passwords are in
   `~/.config/mdwriter/keystore.properties`). Upload the resulting zip.
2. Create a separate **upload key**:
   `keytool -genkeypair -v -keystore ~/.config/mdwriter/upload.jks -alias upload -keyalg RSA -keysize 4096 -validity 10000`,
   export its certificate (`keytool -export -rfc -keystore ~/.config/mdwriter/upload.jks -alias upload -file upload_cert.pem`)
   and upload `upload_cert.pem` on the same page.
3. Write `~/.config/mdwriter/upload.properties` (same four keys as `keystore.properties`, pointing at `upload.jks`)
   and build with it: `make bundle KEYSTORE_PROPS=~/.config/mdwriter/upload.properties`. A lost upload key can be
   reset through Play support; the app signing key cannot, which is why they are kept apart.
   Back up `upload.jks` and `upload.properties` next to `release.jks`. Keep `make install` (sideloading) on
   `release.jks` as today.

**Testing rule for personal accounts.** A *personal* developer account created after 13 Nov 2023 must run a
**closed test with at least 12 testers opted in for 14 days in a row** before it can apply for production.
Organisation accounts, and older personal accounts, skip this. Check under Console > Dashboard. If it applies,
plan two weeks of closed testing (see step 6) and collect 12 Google accounts (friends, family, a second
account of your own does not count twice).

## 1. Create the app

Console > **Create app**
- App name: `mdwriter: Markdown Editor` (fastlane/.../title.txt, 25/30 chars)
- Default language: English (United States)
- App or game: **App**. Free or paid: **Free** (a free app can never become paid later).
- Accept the declarations.

The package name `me.gcg.mdwriter` is fixed by the first upload.

## 2. Store listing (Grow users > Store presence > Main store listing)

| Field | Source | Limit |
|---|---|---|
| App name | `title.txt` | 30 |
| Short description | `short_description.txt` | 80 (74 used) |
| Full description | `full_description.txt` (uses Play's `<b>` tags) | 4000 (~1700 used) |
| App icon | `images/icon.png` 512x512 | required |
| Feature graphic | `images/featureGraphic.png` 1024x500 | required |
| Phone screenshots | `images/phoneScreenshots/1-7.png` 1080x1920 | 2-8 |
| 10-inch tablet screenshots | `images/tenInchScreenshots/1.png` 1600x1000 | optional |

- Category: **Productivity**. Tags: Note taking, Word processor (pick what Play offers).
- Contact email: required and public; use an address you are happy to publish. Website: `https://gcg.me/mdwriter/`.
- Regenerate the images after UI changes: re-take raw shots into `tools/store/shots/` (emulator
  `Pixel_10_Pro_XL`, demo-mode status bar at 9:30), then `tools/store/render.sh`.
- Keep other apps' names (e.g. iA Writer) out of the listing: Play's metadata policy forbids references to other apps.

## 3. App content (Policy > App content)

| Section | Answer |
|---|---|
| Privacy policy | `https://gcg.me/mdwriter/privacy.html` |
| Ads | No, the app contains no ads |
| App access | All functionality is available without special access |
| Content rating (IARC) | Category: *All other app types* (utility/productivity). No to violence, sexuality, language, drugs, gambling. Users interact/exchange content: **No** (sharing goes through Android's share sheet, not in-app). Shares location: No. Digital purchases: No. Expected result: Everyone / PEGI 3. |
| Target audience | 13 and over (all bands from 13-15 up). Selecting under-13 brings in the Families policy for no benefit. Not designed for children. |
| News app | No |
| Data safety | Collects data: **No**. Shares data: **No**. (Android Auto Backup is a platform feature; Google's guidance says it is not developer collection.) Encryption in transit / deletion request questions are skipped when nothing is collected. |
| Government app / Financial features / Health | No / none / none |
| Advertising ID | No (app does not use it; there is no `AD_ID` permission) |

## 4. Build

```sh
git pull && make check     # what CI runs
make bundle                # app/build/outputs/bundle/release/app-release.aab
```
- versionCode is minutes since 2026-01-01, so each build is higher than the last; Play only needs it to increase.
- versionName is `0.1.0` in `app/build.gradle.kts`; bump it for user-visible releases (e.g. `1.0.0` for launch).
- R8 is on. Upload `app/build/outputs/mapping/release/mapping.txt` with each release (App bundle explorer >
  Downloads > ReTrace mapping file) so Play Vitals stack traces are readable.
- Release notes: `fastlane/metadata/android/en-US/changelogs/default.txt` (500 chars max).

## 5. Reach

`minSdk` is 36, so only phones on **Android 16 or newer** can install it; Play will show "not available for your
device" to everyone else. That is fine for a personal project, but it is the main limit on audience. Lowering it is a
code change (check every API used above the new level), not a store setting.

## 6. Tracks and rollout

1. **Internal testing** (instant, up to 100 testers): upload the first AAB, add your own Google account, install from
   the opt-in link, and check that it updates your sideloaded install in place (only true with the existing key, step 0).
2. **Closed testing** (only if the 12-testers rule applies): create a track, add the 12+ testers by email or Google
   Group, share the opt-in link, keep them opted in for 14 days, then Dashboard > **Apply for production** and answer
   the short questionnaire about the test.
3. **Production**: create a release, choose countries (all is fine; the app has no locale-dependent content beyond English UI),
   staged rollout 100% is fine for a first release. The first review usually takes a few days.

## 7. After launch

- README: replace "mdwriter is not on the Play Store" with the Play link; keep the `make install` route for developers.
- Landing page (`docs/index.html`): point the **Install** button at
  `https://play.google.com/store/apps/details?id=me.gcg.mdwriter` and add Google's "Get it on Google Play" badge
  (use the official badge artwork and follow its brand guidelines).
- Sideloaded phones: once installed from Play (same key), future updates come from Play; stop running `make install`
  on them or you will race Play's versionCodes (harmless, but confusing).
