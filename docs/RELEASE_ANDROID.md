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

Bump `version:` in `pubspec.yaml` for every upload, e.g. `0.1.0+1` → `0.1.1+2`
(the number after `+` is the Play Store version code and must always increase).

## 4. Build

```powershell
flutter build appbundle --release      # for Play Store  → build/app/outputs/bundle/release/app-release.aab
flutter build apk --release            # to install on a phone directly
```

## 5. Play Console checklist

- App name: ગુજરાત સફર / Gujarat Safar · package `com.gujaratsafar.gujarat_safar`
- Privacy policy URL (the in-app Privacy screen text can be hosted on Firebase Hosting)
- Data safety form: analytics & crash reports are **off until the user agrees**;
  saved items and journey are stored only on the device; sign-in uses Firebase Auth (email).
- Screenshots (phone), 512×512 icon, 1024×500 feature graphic
- Content rating questionnaire, target audience
- Start with **Internal testing**, then Closed testing, then Production.
