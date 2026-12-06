# Navigator: push and pop

> **In one line:** the `Navigator` keeps a stack of routes (screens); `push` puts a new screen on top, `pop` removes it and goes back.

**Module 2 · Navigation** · ⏱ 9 min · After: BuildContext Basics

## Why it matters
Every multi-screen app needs it. Understanding the *stack* explains the back button, why a screen "comes back" with its state, and how to clear history after login.

## Push and pop
```dart
// Go to a details screen
Navigator.of(context).push(
  MaterialPageRoute(builder: (context) => const LessonScreen()),
);

// Go back (also what the AppBar back arrow and Android back do)
Navigator.of(context).pop();
```
```text
Stack after push:   [Home, Lesson]  ← top is visible
After pop:          [Home]
```

## Replacing the stack
```dart
// Replace the current screen (e.g. Splash → Home)
Navigator.of(context).pushReplacement(
  MaterialPageRoute(builder: (_) => const HomeScreen()),
);

// After login: clear everything and start at Home
Navigator.of(context).pushAndRemoveUntil(
  MaterialPageRoute(builder: (_) => const HomeScreen()),
  (route) => false,          // remove all previous routes
);

// Go back to the first screen
Navigator.of(context).popUntil((route) => route.isFirst);
```

## Route types
- `MaterialPageRoute` – platform transitions (slide on iOS, fade/zoom on Android).
- `CupertinoPageRoute` – iOS swipe-back everywhere.
- `PageRouteBuilder` – custom transitions.
- Dialogs and bottom sheets are routes too – `pop` closes them.

## Controlling "back"
```dart
PopScope(
  canPop: !_hasUnsavedChanges,
  onPopInvokedWithResult: (didPop, result) async {
    if (didPop) return;
    final leave = await confirmLeave(context);
    if (leave && context.mounted) Navigator.of(context).pop();
  },
  child: const EditorScreen(),
);
```
(`WillPopScope` is deprecated; use `PopScope`.)

## Common mistakes
- **`Navigator.of(context)` with a context above the `MaterialApp`** → "context does not include a Navigator".
- **Pushing Home after login** with `push` – the user can press back into the login screen. Use `pushAndRemoveUntil`.
- **Using context after an `await`** without `if (!context.mounted) return;`.

## Remember it
> **"Push = a plate on the stack, pop = take it off."**

## Mind map
```text
Navigator (stack of routes)
├── push(MaterialPageRoute(builder))
├── pop([result])
├── pushReplacement · pushAndRemoveUntil · popUntil
├── Routes: Material · Cupertino · PageRouteBuilder · dialogs
└── Back control: PopScope (canPop, onPopInvokedWithResult)
```

## Practice
From a Splash screen, open Home after 2 seconds so that back does **not** return to Splash.

**Solution**
```dart
@override
void initState() {
  super.initState();
  Future.delayed(const Duration(seconds: 2), () {
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => const HomeScreen()),
    );
  });
}
```

## Connects to
- Next: [Passing Data Between Screens](assets/route_arguments_results.md)
- Later: [go_router and Deep Links](assets/go_router_basics.md).

## Reference
- Flutter docs, *Navigation basics*: https://docs.flutter.dev/cookbook/navigation/navigation-basics
