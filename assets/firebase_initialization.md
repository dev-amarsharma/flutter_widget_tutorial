# Firebase Setup with FlutterFire

> **In one line:** create a Firebase project, run `flutterfire configure` to generate `firebase_options.dart`, then call `Firebase.initializeApp` before `runApp`.

**Module 1 · Setup** · ⏱ 10 min · After: Packages, Futures

## Why it matters
Firebase gives you sign-in, a realtime database, file storage, push notifications, analytics and crash reports without running servers. Everything starts with a correct setup.

## 1. Tools
```text
npm install -g firebase-tools        # Firebase CLI
firebase login
dart pub global activate flutterfire_cli
```

## 2. Configure the app
```text
flutterfire configure                # pick/create a project and platforms
```
This registers your Android/iOS/web apps in Firebase and writes **`lib/firebase_options.dart`** (plus the platform config files).

## 3. Add packages and initialise
```text
flutter pub add firebase_core
```
```dart
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const MyApp());
}
```
Then add only the services you need: `firebase_auth`, `cloud_firestore`, `firebase_storage`, `firebase_messaging`, `firebase_analytics`, `firebase_crashlytics`. Re-run `flutterfire configure` after adding platforms or some services.

## Environments
Use separate Firebase projects for **dev** and **prod** (e.g. via `flutterfire configure --project=myapp-dev --out=lib/firebase_options_dev.dart` and flavors), so testing never touches real user data.

## Security basics
- The values in `firebase_options.dart` are **identifiers, not secrets** – security comes from **Security Rules** and **App Check**.
- Start Firestore/Storage rules locked down; open only what each user needs.

## Common mistakes
- **Calling Firebase before `initializeApp`** → "No Firebase App '[DEFAULT]' has been created".
- **Forgetting `ensureInitialized()`** before awaiting.
- **Test mode rules left open** in production.
- **Android `minSdk` too low** for some Firebase SDKs – follow the error message and raise it.

## Remember it
> **"CLI configure, core initialise, rules protect."**

## Mind map
```text
Firebase setup
├── Tools: firebase-tools · flutterfire_cli
├── flutterfire configure → firebase_options.dart
├── firebase_core: initializeApp(options: currentPlatform) before runApp
├── Add services: auth · firestore · storage · messaging · crashlytics
├── Dev vs prod projects
└── Security: rules · App Check (options aren't secrets)
```

## Practice
Which two lines must run before `runApp` in an app using Firebase?

**Solution**
```dart
WidgetsFlutterBinding.ensureInitialized();
await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
```

## Connects to
- Next: [Firebase Authentication](assets/firebase_authentication.md) → [Cloud Firestore](assets/cloud_firestore.md)

## Reference
- FlutterFire docs: https://firebase.google.com/docs/flutter/setup
