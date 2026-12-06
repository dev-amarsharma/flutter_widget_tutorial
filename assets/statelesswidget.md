# StatelessWidget

> **In one line:** a `StatelessWidget` draws UI purely from its constructor arguments; it has no data of its own that changes over time.

**Module 2 · Widgets & state** · ⏱ 9 min · After: Widget Tree

## Why it matters
Most widgets in a good app are stateless: cards, labels, list rows. They are simple, reusable, `const`-friendly and easy to test.

## Anatomy
```dart
class LessonCard extends StatelessWidget {
  const LessonCard({super.key, required this.title, this.minutes = 5});

  final String title;   // inputs are final fields
  final int minutes;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: const Icon(Icons.menu_book),
        title: Text(title),
        subtitle: Text('$minutes min'),
      ),
    );
  }
}

// usage
const LessonCard(title: 'Variables', minutes: 8);
```
- Extend `StatelessWidget`, pass `super.key`.
- Inputs are `final` fields set through the constructor.
- `build` returns the widget tree; Flutter calls it whenever needed.

## When is build called?
1. The first time the widget is inserted.
2. When the parent rebuilds and passes new arguments.
3. When an `InheritedWidget` it depends on changes (e.g. `Theme.of(context)`).

`build` must be **fast and side-effect free**: no network calls, no timers.

## Stateless or stateful?
Ask: *does this widget need to remember something that changes while it is on screen?* No → stateless. The data may still change – but then the **parent** rebuilds it with new arguments.

## Common mistakes
- **Non-final fields** in a StatelessWidget – the analyzer warns (`@immutable`).
- **Fetching data in `build`.** It can run 60 times a second during animations.
- **Missing `const`** on the constructor, so callers can't create `const` instances.

## Remember it
> **"Stateless = a pure function: same input, same picture."**

## Mind map
```text
StatelessWidget
├── extends StatelessWidget
├── const constructor + super.key
├── final fields = inputs
├── build(context) → widget tree
│   └── fast · no side effects
└── rebuilds when parent / inherited data changes
```

## Practice
Create `ScoreBadge` showing a coloured circle with a number: gold for ≥ 90, grey otherwise.

**Solution**
```dart
class ScoreBadge extends StatelessWidget {
  const ScoreBadge({super.key, required this.score});
  final int score;

  @override
  Widget build(BuildContext context) {
    return CircleAvatar(
      backgroundColor: score >= 90 ? Colors.amber : Colors.grey,
      child: Text('$score'),
    );
  }
}
```

## Connects to
- Next: [StatefulWidget](assets/statefulwidget.md)
- Before: [Classes and Objects](assets/classes_objects.md), [Constructors](assets/constructors.md).

## Reference
- API: StatelessWidget – https://api.flutter.dev/flutter/widgets/StatelessWidget-class.html
