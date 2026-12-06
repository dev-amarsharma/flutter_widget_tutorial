# Flutter Project Structure

> **In one line:** a Flutter project is a Dart package: your code lives in `lib/`, settings and packages in `pubspec.yaml`, and each platform folder wraps the app for Android, iOS, web and desktop.

**Module 1 · First app** · ⏱ 7 min · Start here

## Why it matters
Knowing where things go saves hours: where to add an image, why a package isn't found, where the Android app id is set. Flutter compiles **one Dart codebase** to native ARM code (AOT) for release and runs it on a VM with **hot reload** (JIT) while you develop.

## Create and run
```text
flutter doctor          # checks SDK, Android Studio/Xcode, devices
flutter create my_app   # new project
cd my_app
flutter run             # build and launch on a device or emulator
```

## The folders
```text
my_app/
├── lib/                 ← your Dart code, starts at lib/main.dart
├── test/                ← unit and widget tests
├── assets/              ← images, JSON, fonts (you create it)
├── pubspec.yaml         ← name, version, dependencies, assets
├── pubspec.lock         ← exact package versions (commit it for apps)
├── analysis_options.yaml← lint rules
├── android/  ios/       ← native shells (app id, icons, permissions)
├── web/  macos/  windows/  linux/
└── build/               ← generated output (never edit, git-ignored)
```

## pubspec.yaml essentials
```yaml
name: my_app
version: 1.0.0+1            # versionName+versionCode
environment:
  sdk: ^3.7.0
dependencies:
  flutter:
    sdk: flutter
  http: ^1.2.0              # packages from pub.dev
dev_dependencies:
  flutter_test:
    sdk: flutter
  flutter_lints: ^5.0.0
flutter:
  uses-material-design: true
  assets:
    - assets/images/
```
After editing it, run `flutter pub get` (IDEs do it automatically). YAML is **indentation-sensitive**: two spaces, no tabs.

## How the layers fit
```text
Your Dart code (widgets)
      ↓
Flutter framework (Material, Cupertino, Widgets, Rendering)
      ↓
Engine (C++: Impeller/Skia graphics, text, Dart runtime)
      ↓
Embedder (Android, iOS, web, desktop)
```
Flutter draws every pixel itself, so the UI looks the same everywhere.

## Common mistakes
- **Wrong YAML indentation** in `assets:` – the asset then "doesn't exist".
- **Editing files in `build/`** – they are regenerated.
- **Putting code outside `lib/`** and wondering why imports fail.

## Remember it
> **"lib is the brain, pubspec is the shopping list, platform folders are the wrapping paper."**

## Mind map
```text
Project
├── lib/ → main.dart + your code
├── test/
├── pubspec.yaml → name · version · dependencies · assets · fonts
├── platform folders → android · ios · web · desktop
└── Tools: flutter doctor · create · run · pub get
```

## Practice
1. Where would you change the Android application id?
2. Add the `assets/icons/` folder to the app. What do you edit?

**Solution**
```text
1. android/app/build.gradle(.kts) → applicationId (namespace for the code).
2. pubspec.yaml:
   flutter:
     assets:
       - assets/icons/
   then run `flutter pub get` and do a full restart.
```

## Connects to
- Next: [main(), runApp() and Hot Reload](assets/main_runapp.md)
- Later: [Packages and Plugins](assets/packages_plugins.md), [Build, Sign and Release](assets/build_release_deploy.md).

## Reference
- Flutter docs, *Install*: https://docs.flutter.dev/get-started/install
- Flutter docs, *Architectural overview*: https://docs.flutter.dev/resources/architectural-overview
