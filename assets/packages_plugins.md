# Packages and Plugins (pub.dev)

> **In one line:** a *package* is reusable Dart code from pub.dev; a *plugin* is a package that also contains platform code (Kotlin, Swift…) to reach device features like the camera or payments.

**Module 1 · Ecosystem** · ⏱ 8 min · After: Project Structure

## Why it matters
You don't write HTTP clients, image caches or in-app purchases from scratch. Picking healthy packages – and keeping them updated – is a core Flutter skill. (This app uses `google_mobile_ads`, `in_app_purchase`, `shared_preferences` and more.)

## Add, use, update
```text
flutter pub add http                 # adds to pubspec.yaml and runs pub get
flutter pub add --dev mocktail       # dev-only (tests, generators)
flutter pub outdated                 # what can be upgraded
flutter pub upgrade --major-versions # bump constraints carefully
flutter pub remove http
```
```dart
import 'package:http/http.dart' as http;   // prefix avoids name clashes
```

## Version constraints
```yaml
dependencies:
  http: ^1.2.0     # >=1.2.0 <2.0.0 (caret = compatible updates)
  path: '>=1.8.0 <2.0.0'
```
`pubspec.lock` pins exact versions – commit it for apps so every build uses the same code.

## Choosing a package
Check on pub.dev:
- **Likes, pub points, popularity** and a **verified publisher**.
- Supported **platforms** (Android, iOS, web, desktop).
- Recent releases, open issues, null safety / Dart 3 support.
- Licence that fits your app.
- Size: do you need the whole package for one function?

## Plugins and native setup
Plugins often need extra steps: Android permissions in `AndroidManifest.xml`, iOS usage descriptions in `Info.plist` (e.g. `NSCameraUsageDescription`), a minimum SDK version. Read the package's README "Setup" section – and do a full rebuild after adding one (hot reload can't load native code).

## Your own packages
Split big apps into local packages (`packages/core`, `packages/ui`) and depend on them by path:
```yaml
dependencies:
  core:
    path: ../packages/core
```
Create one with `flutter create --template=package core` (or `--template=plugin`).

## Common mistakes
- **Adding a package for a few lines of code** – each dependency is maintenance.
- **"MissingPluginException"** – you hot-reloaded after adding a plugin; stop and rebuild.
- **Ignoring platform setup** – the app crashes when the feature is used on iOS.

## Remember it
> **"Check points, platforms and publisher – then read the setup."**

## Mind map
```text
Packages
├── pub.dev: likes · points · verified publisher · platforms
├── Commands: pub add · outdated · upgrade · remove
├── Versions: ^caret · pubspec.lock
├── Plugin = Dart + native code → permissions · Info.plist · full rebuild
└── Local packages: path dependencies · --template=package/plugin
```

## Practice
Add `url_launcher` and open `https://flutter.dev` in the browser.

**Solution**
```dart
// flutter pub add url_launcher
import 'package:url_launcher/url_launcher.dart';

Future<void> openFlutter() async {
  final ok = await launchUrl(Uri.parse('https://flutter.dev'),
      mode: LaunchMode.externalApplication);
  if (!ok) debugPrint('Could not open link');
}
```

## Connects to
- Next: [go_router and Deep Links](assets/go_router_basics.md)
- Later: [Platform Channels](assets/platform_channels.md), [Firebase Setup](assets/firebase_initialization.md).

## Reference
- Flutter docs, *Using packages*: https://docs.flutter.dev/packages-and-plugins/using-packages
- pub.dev: https://pub.dev
