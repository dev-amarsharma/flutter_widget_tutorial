# FutureBuilder

> **In one line:** `FutureBuilder` rebuilds its UI as a `Future` moves from waiting to data or error, using an `AsyncSnapshot`.

**Module 2 · Async UI** · ⏱ 9 min · After: Futures, StatefulWidget

## Why it matters
Every screen that loads something needs three states: **loading**, **data**, **error**. FutureBuilder handles them declaratively – no manual `_loading` flags.

## The pattern
```dart
class LessonsScreen extends StatefulWidget {
  const LessonsScreen({super.key});
  @override
  State<LessonsScreen> createState() => _LessonsScreenState();
}

class _LessonsScreenState extends State<LessonsScreen> {
  late Future<List<Lesson>> _lessons;

  @override
  void initState() {
    super.initState();
    _lessons = repository.fetchLessons();      // start ONCE
  }

  Future<void> _retry() async =>
      setState(() => _lessons = repository.fetchLessons());

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<Lesson>>(
      future: _lessons,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return Center(
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Text('Could not load: ${snapshot.error}'),
              TextButton(onPressed: _retry, child: const Text('Retry')),
            ]),
          );
        }
        final lessons = snapshot.data!;
        if (lessons.isEmpty) return const Center(child: Text('No lessons yet'));
        return ListView.builder(
          itemCount: lessons.length,
          itemBuilder: (_, i) => ListTile(title: Text(lessons[i].title)),
        );
      },
    );
  }
}
```

## AsyncSnapshot cheatsheet
| Field | Meaning |
|---|---|
| `connectionState` | `none`, `waiting`, `active` (streams), `done` |
| `hasData` / `data` | the value |
| `hasError` / `error` / `stackTrace` | the failure |

With Dart 3 you can also switch on it:
```dart
return switch (snapshot) {
  AsyncSnapshot(hasError: true) => ErrorView(snapshot.error!),
  AsyncSnapshot(:final data?) => LessonList(data),
  _ => const LoadingView(),
};
```

## Common mistakes
- **Creating the future inside `build`**: `future: repository.fetchLessons()` – every rebuild starts a new request and flashes the spinner. Store it in `initState`.
- **Using `snapshot.data!` before checking** loading and error.
- **Showing a blank screen for empty data** – handle the empty case.

## Remember it
> **"Start the future in initState, build for wait, error, data."**

## Mind map
```text
FutureBuilder<T>
├── future: stored Future (initState)
├── builder(context, snapshot)
│   ├── waiting → spinner
│   ├── hasError → message + retry
│   └── data → UI (and empty state)
└── Retry: setState(() => _future = load())
```

## Practice
Show a user's name from `Future<String> loadName()` with a small spinner while waiting.

**Solution**
```dart
late final Future<String> _name = loadName();

FutureBuilder<String>(
  future: _name,
  builder: (context, s) => s.hasData
      ? Text('Hi ${s.data}')
      : s.hasError
          ? const Text('Hi there')
          : const SizedBox.square(dimension: 16, child: CircularProgressIndicator(strokeWidth: 2)),
);
```

## Connects to
- Next: [StreamBuilder](assets/streambuilder.md)
- Later: [REST API Integration](assets/rest_api_integration.md).

## Reference
- API: FutureBuilder – https://api.flutter.dev/flutter/widgets/FutureBuilder-class.html
