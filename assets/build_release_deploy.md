# Build, Sign and Release

> **In one line:** set the app id, version, icon and permissions, sign the build, create an App Bundle (Android) or archive (iOS), and roll it out through testing tracks in Google Play and App Store Connect.

**Module 3 · Performance & release** · ⏱ 11 min · After: Project Structure

## Why it matters
An app isn't finished until people can install it. Release steps are easy to get wrong (lost signing keys, debuggable builds, missing privacy forms) – a checklist saves days.

## Before the first release
- **Application id / bundle id**: unique and permanent (`com.yourname.app`).
- **Name & icon**: `flutter_launcher_icons` generates all sizes; splash via `flutter_native_splash`.
- **Version** in `pubspec.yaml`: `version: 1.2.0+7` → name `1.2.0`, build number `7` (must increase every upload).
- **Permissions**: only what you use; iOS usage strings in `Info.plist`.
- **Privacy**: privacy policy URL, Play *Data safety* and App Store *privacy nutrition labels*.

## Android
1. Create an upload key once – **back it up**; losing it is painful:
```text
keytool -genkey -v -keystore ~/upload-keystore.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload
```
2. Reference it from `android/key.properties` (git-ignored) and the `signingConfigs` in `android/app/build.gradle(.kts)`.
3. Build an App Bundle:
```text
flutter build appbundle --release
# build/app/outputs/bundle/release/app-release.aab
```
4. Play Console: create the app → upload to **Internal testing** → closed/open testing → **Production** with a staged rollout (e.g. 10% → 100%). Play App Signing holds the real app-signing key.

## iOS
1. Apple Developer account; set the bundle id, team and signing in Xcode (`ios/Runner.xcworkspace`).
2. Build and upload:
```text
flutter build ipa --release
# then upload build/ios/ipa/*.ipa with Xcode Organizer or Transporter
```
3. App Store Connect: **TestFlight** testers → submit for review → release.

## Release-quality build flags
```text
flutter build appbundle --obfuscate --split-debug-info=build/symbols
```
Keep the symbols to read crash reports (upload them to Crashlytics). Use flavors (`--flavor prod`) and `--dart-define=API_URL=…` for environment-specific settings.

## Automate
CI/CD (GitHub Actions, Codemagic, Fastlane) can run tests, build, sign and upload on every tag.

## After release
Monitor crashes (Crashlytics / Play vitals), ANRs, reviews and analytics; ship fixes with a higher build number.

## Common mistakes
- **Reusing a build number** → upload rejected.
- **Committing the keystore or passwords** to git.
- **Testing only debug builds** – release can behave differently (missing INTERNET permission, obfuscation, tree-shaking).

## Remember it
> **"Bump, sign, bundle, test track, roll out, watch."**

## Mind map
```text
Release
├── Identity: app id · name · icon · version name+number
├── Android: upload keystore (backup!) · key.properties · appbundle · Play tracks · staged rollout
├── iOS: signing in Xcode · build ipa · TestFlight · review
├── Flags: --release · --obfuscate --split-debug-info · flavors · dart-define
├── Policy: permissions · privacy policy · data safety
└── After: crash reports · vitals · reviews · CI/CD
```

## Practice
Your current version is `1.4.2+18`. What do you write for a bug-fix release?

**Solution**
```yaml
version: 1.4.3+19   # patch bump in the name, build number always +1
```

## Connects to
- Next track: [Project: Dice Roller](assets/project_dice_roller.md)
- Before: [Integration Tests](assets/integration_tests.md).

## Reference
- Flutter docs, *Deploy to Android*: https://docs.flutter.dev/deployment/android
- Flutter docs, *Deploy to iOS*: https://docs.flutter.dev/deployment/ios
