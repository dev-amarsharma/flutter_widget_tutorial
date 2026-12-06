# Passing Data Between Screens

> **In one line:** send data *forward* through the new screen's constructor, and get data *back* by awaiting `push` and calling `pop(result)`.

**Module 2 · Navigation** · ⏱ 9 min · After: Navigator

## Why it matters
A list opens a detail screen for *one* item; a picker screen returns the choice. These two flows cover most navigation in real apps.

## Forward: constructor arguments
```dart
class LessonScreen extends StatelessWidget {
  const LessonScreen({super.key, required this.lesson});
  final Lesson lesson;

  @override
  Widget build(BuildContext context) =>
      Scaffold(appBar: AppBar(title: Text(lesson.title)));
}

// in the list
onTap: () => Navigator.of(context).push(
  MaterialPageRoute(builder: (_) => LessonScreen(lesson: lesson)),
),
```
Type-safe, refactor-friendly, no casting.

## Back: await a result
```dart
// screen A
Future<void> _pickLevel() async {
  final level = await Navigator.of(context).push<Level>(
    MaterialPageRoute(builder: (_) => const LevelPicker()),
  );
  if (!mounted || level == null) return;   // null = user pressed back
  setState(() => _level = level);
}

// screen B (LevelPicker)
ListTile(
  title: const Text('Beginner'),
  onTap: () => Navigator.of(context).pop(Level.beginner),
);
```
Dialogs work the same way: `final ok = await showDialog<bool>(...)`.

## Named routes (and why to be careful)
```dart
MaterialApp(
  routes: {
    '/': (_) => const HomeScreen(),
    '/settings': (_) => const SettingsScreen(),
  },
);
Navigator.of(context).pushNamed('/settings');

// arguments are untyped:
Navigator.of(context).pushNamed('/lesson', arguments: lesson);
final lesson = ModalRoute.of(context)!.settings.arguments as Lesson;
```
Named routes with `arguments` lose type safety, and Flutter recommends a router package such as **go_router** for deep links and web URLs.

## Common mistakes
- **Not handling `null`** from `await push` – the user can always go back without choosing.
- **Passing huge objects around** when an id would do (and the next screen loads the rest).
- **Global variables** to "share" data between screens – pass it or use state management.

## Remember it
> **"Constructor in, pop out."**

## Mind map
```text
Screen data
├── Forward: Screen(arg) via constructor (type-safe)
├── Back: final r = await push<T>(…); … pop(result)
│   └── r == null → user went back
├── Named routes: routes map · pushNamed · arguments (untyped)
└── URLs & deep links → go_router
```

## Practice
Open an "Edit name" screen with the current name and return the new name (or nothing if cancelled).

**Solution**
```dart
final newName = await Navigator.of(context).push<String>(
  MaterialPageRoute(builder: (_) => EditNameScreen(initial: _name)),
);
if (newName != null && mounted) setState(() => _name = newName);

// In EditNameScreen's save button:
Navigator.of(context).pop(_controller.text.trim());
```

## Connects to
- Next: [Dialogs, Bottom Sheets and SnackBars](assets/dialogs_snackbars.md)
- Later: [go_router and Deep Links](assets/go_router_basics.md) (path parameters).

## Reference
- Flutter docs, *Send data to a new screen*: https://docs.flutter.dev/cookbook/navigation/passing-data
- Flutter docs, *Return data from a screen*: https://docs.flutter.dev/cookbook/navigation/returning-data
