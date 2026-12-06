# MaterialApp

> **In one line:** `MaterialApp` is the root widget that sets up Material Design: theme, navigator, routes, localisation and the debug banner.

**Module 3 · App shell** · ⏱ 7 min · After: main() and runApp()

## Why it matters
Without it, Material widgets like `Scaffold`, `TextField` and `AppBar` don't get the theme, text direction, navigator and localisations they need. It's normally the first widget you return from your root widget.

## A typical root
```dart
class LearnApp extends StatelessWidget {
  const LearnApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Learn Flutter',                  // task switcher label
      debugShowCheckedModeBanner: false,       // hide the DEBUG ribbon
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
      ),
      darkTheme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.deepPurple,
          brightness: Brightness.dark,
        ),
      ),
      themeMode: ThemeMode.system,             // follow the device setting
      home: const HomeScreen(),                // first screen
    );
  }
}
```

## What it provides
| Feature | Property |
|---|---|
| Visual style | `theme`, `darkTheme`, `themeMode` |
| First screen | `home` (or `initialRoute` + `routes`) |
| Navigation | a root `Navigator`, `navigatorKey`, `onGenerateRoute` |
| Messages | a root `ScaffoldMessenger` for SnackBars |
| Languages | `locale`, `localizationsDelegates`, `supportedLocales` |
| Declarative routing | `MaterialApp.router(routerConfig: ...)` for go_router |

## Material vs Cupertino
`CupertinoApp` gives an iOS look. Most apps use `MaterialApp` everywhere and adapt a few widgets per platform (e.g. `Switch.adaptive`). Material 3 is the default since Flutter 3.16.

## Common mistakes
- **Creating `MaterialApp` inside each screen.** Have exactly one at the root; push screens with the navigator.
- **Rebuilding `MaterialApp` with a new `ThemeData` object on every frame** in a busy widget – keep the theme in a field or constant.
- **Using `home` and a `'/'` route together** – pick one.

## Remember it
> **"One app, one MaterialApp – it's the house, screens are rooms."**

## Mind map
```text
MaterialApp
├── title · debugShowCheckedModeBanner
├── theme · darkTheme · themeMode
├── home | initialRoute + routes | .router(routerConfig)
├── Navigator + ScaffoldMessenger (root)
└── Localisation: locale · delegates · supportedLocales
```

## Practice
Make the app follow the system light/dark mode with a teal seed colour.

**Solution**
```dart
MaterialApp(
  theme: ThemeData(colorSchemeSeed: Colors.teal),
  darkTheme: ThemeData(colorSchemeSeed: Colors.teal, brightness: Brightness.dark),
  themeMode: ThemeMode.system,
  home: const HomeScreen(),
);
```

## Connects to
- Next: [Scaffold, AppBar and Navigation Bars](assets/scaffold_appbar.md) → [Theme and ThemeData](assets/theme_themedata_basics.md)
- Later: [go_router](assets/go_router_basics.md), [Internationalization](assets/internationalization.md).

## Reference
- API: MaterialApp – https://api.flutter.dev/flutter/material/MaterialApp-class.html
