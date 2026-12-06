# main(), runApp() and Hot Reload

> **In one line:** `main()` is where Dart starts; `runApp(widget)` makes that widget the root of the screen; hot reload swaps code in while keeping state.

**Module 1 · First app** · ⏱ 7 min · After: Project Structure

## Why it matters
Every app starts here. You'll also add start-up work here later (Firebase, saved settings), so knowing the order of events avoids white screens and crashes.

## The smallest app
```dart
import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());          // inflate this widget as the root
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      home: Scaffold(
        body: Center(child: Text('Hello, Flutter!')),
      ),
    );
  }
}
```

## Async start-up
```dart
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized(); // needed before plugins
  final prefs = await SharedPreferences.getInstance();
  runApp(MyApp(prefs: prefs));
}
```
Call `ensureInitialized()` whenever you `await` plugin work before `runApp`.

## Hot reload vs hot restart
| | Hot reload (`r`) | Hot restart (`R`) | Full restart |
|---|---|---|---|
| Speed | < 1 s | a few s | build again |
| Keeps state | ✅ | ❌ | ❌ |
| Re-runs `main()` / `initState` | ❌ | ✅ | ✅ |
| Needed for | UI tweaks | changed globals, `initState` | new assets, native code, pubspec |

## Debug, profile, release
- `flutter run` → **debug**: assertions on, hot reload, slower.
- `flutter run --profile` → measure performance.
- `flutter run --release` → what users get: AOT-compiled, fast, no debugging.

## Common mistakes
- **Expecting hot reload to re-run `initState` or `main`.** Use hot restart.
- **Awaiting a plugin before `ensureInitialized()`** → "Binding has not yet been initialized".
- **Judging performance in debug mode.** Always profile in profile mode.

## Remember it
> **"main starts Dart, runApp starts Flutter, r keeps state, R starts fresh."**

## Mind map
```text
Startup
├── main() → entry point (can be async)
├── WidgetsFlutterBinding.ensureInitialized()
├── runApp(root widget) → fills the screen
└── Dev loop
    ├── r: hot reload (keep state)
    ├── R: hot restart (reset state)
    └── modes: debug · profile · release
```

## Practice
1. Change the text to your name and hot reload. Then add a counter field and see what reload vs restart does to it.
2. Why does an image added to `pubspec.yaml` not appear after hot reload?

**Solution**
```text
1. Reload keeps the counter value; restart resets it to its initial value.
2. New assets are bundled at build time: stop and run the app again.
```

## Connects to
- Next: [Everything is a Widget](assets/widget_tree.md)
- Later: [Firebase Setup](assets/firebase_initialization.md) uses an async `main`.

## Reference
- Flutter docs, *Hot reload*: https://docs.flutter.dev/tools/hot-reload
- API: runApp – https://api.flutter.dev/flutter/widgets/runApp.html
