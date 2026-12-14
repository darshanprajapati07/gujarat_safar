# Android release (Phase 18)

## 1. Create the upload key (once, keep it forever)

Run in PowerShell from the project folder. Choose your own passwords when asked.

```powershell
keytool -genkey -v -keystore "$env:USERPROFILE\gujarat-safar-upload.jks" -keyalg RSA -keysize 2048 -validity 10000 -alias upload
```

**Back this file up somewhere safe (not in git).** If it is lost you can no
longer update the app on Play Store without Google support.

## 2. Create `android/key.properties` (git-ignored)

```properties
storeFile=C:\\Users\\<you>\\gujarat-safar-upload.jks
storePassword=<the store password>
keyAlias=upload
keyPassword=<the key password>
```

`android/app/build.gradle.kts` picks this up automatically. Without the file,
release builds are signed with the debug key — fine for testing on a phone,
rejected by Play Store.

## 3. Version

The first release is `1.0.0+1`. Bump `version:` in `pubspec.yaml` for every upload, e.g. `1.0.0+1` → `1.0.1+2`
(the number after `+` is the Play Store version code and must always increase).

## 4. Build

```powershell
flutter build appbundle --release      # for Play Store  → build/app/outputs/bundle/release/app-release.aab
flutter build apk --release            # to install on a phone directly
```

## 5. Play Console

Listing text (Gujarati and English), the Data safety answers, the privacy
policy and account-deletion URLs and the other App content forms are all in
[PLAY_STORE.md](PLAY_STORE.md).

Already handled in the build:
- Android's own cloud backup is off (`allowBackup="false"` and
  `data_extraction_rules.xml`); signed-in users restore from their account.
- No advertising-ID permissions (the app has no ads).
- Analytics and crash reports stay off until the user agrees.
- The name under the icon is "ગુજરાત સફર" on Gujarati phones and
  "Gujarat Safar" elsewhere.

Start with **Internal testing**, then Closed testing, then Production. New
personal developer accounts must run a closed test before Production; check
the current rule in Play Console.
