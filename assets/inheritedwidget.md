# InheritedWidget

> **In one line:** an `InheritedWidget` makes data available to every widget below it; descendants read it with `context.dependOnInheritedWidgetOfExactType` and rebuild when it changes.

**Module 1 · Built in** · ⏱ 9 min · After: Lifting State Up, BuildContext

## Why it matters
`Theme.of(context)`, `MediaQuery.of(context)` and Provider all work this way. Understanding it removes the "magic" from state management packages.

## Build one
```dart
class UserScope extends InheritedWidget {
  const UserScope({super.key, required this.userName, required super.child});

  final String userName;

  static UserScope of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<UserScope>();
    assert(scope != null, 'No UserScope found above this widget');
    return scope!;
  }

  @override
  bool updateShouldNotify(UserScope old) => old.userName != userName;
}
```

## Provide and read
```dart
// high in the tree
UserScope(
  userName: _name,               // from some State above
  child: const HomeScreen(),
);

// anywhere below – no constructor passing
class Greeting extends StatelessWidget {
  const Greeting({super.key});
  @override
  Widget build(BuildContext context) => Text('Hi ${UserScope.of(context).userName}');
}
```
`dependOn…` registers `Greeting` as a dependent: when the value changes (and `updateShouldNotify` returns true), only dependents rebuild – not every widget in between.

## Making it change
An InheritedWidget is immutable. To update it, a `StatefulWidget` above rebuilds it with a new value:
```text
_AppState (setState) → UserScope(userName: new) → dependents rebuild
```
Packages wrap exactly this pattern: Provider = InheritedWidget + a notifier + disposal.

## Read without subscribing
`context.getInheritedWidgetOfExactType<UserScope>()` reads once without rebuilding later – useful in callbacks.

## Common mistakes
- **Calling `of(context)` in `initState`** – use `didChangeDependencies` or `build`.
- **`updateShouldNotify` always true** – extra rebuilds.
- **Putting mutable objects inside** and mutating them – dependents aren't notified.

## Remember it
> **"Inherited = broadcast down the tree; `of(context)` = tune in."**

## Mind map
```text
InheritedWidget
├── holds data + child
├── static of(context) → dependOnInheritedWidgetOfExactType
├── updateShouldNotify(old) → rebuild dependents?
├── Changes via a StatefulWidget above
└── Powers: Theme · MediaQuery · Provider · Riverpod scope
```

## Practice
Write `ThemeModeScope` exposing a `bool isDark` with an `of` method.

**Solution**
```dart
class ThemeModeScope extends InheritedWidget {
  const ThemeModeScope({super.key, required this.isDark, required super.child});
  final bool isDark;

  static bool of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<ThemeModeScope>()!.isDark;

  @override
  bool updateShouldNotify(ThemeModeScope old) => old.isDark != isDark;
}
```

## Connects to
- Next: [ValueNotifier and ChangeNotifier](assets/valuenotifier.md) → [Provider](assets/provider_basics.md)

## Reference
- API: InheritedWidget – https://api.flutter.dev/flutter/widgets/InheritedWidget-class.html
