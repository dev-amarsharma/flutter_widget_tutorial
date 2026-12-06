# Enums, Records and Patterns

> **In one line:** enums name a fixed set of values, records bundle values without a class, and patterns take values apart inside `switch`, `if-case` and declarations.

**Module 6 · Objects** · ⏱ 11 min · After: Classes, Collections

## Why it matters
These Dart 3 features remove whole categories of bugs: a `switch` over an enum or a `sealed` class **must** handle every case, so adding a new state can't be forgotten in the UI.

## Enhanced enums
```dart
enum Level {
  beginner('Start here', 10),
  intermediate('Keep going', 20),
  advanced('Master it', 30);

  const Level(this.tagline, this.xp);
  final String tagline;
  final int xp;

  bool get isHard => this == Level.advanced;
}

print(Level.beginner.name);   // beginner
print(Level.values.length);   // 3
print(Level.advanced.xp);     // 30
```

## Records
```dart
(String, int) pair = ('Dash', 10);          // positional
print(pair.$1);                             // Dash

({String name, int age}) user = (name: 'Dash', age: 10); // named fields
print(user.name);

// import 'dart:math'; for min and max
(double, double) minMax(List<double> xs) => (xs.reduce(min), xs.reduce(max));
```
Records have value equality: `(1, 2) == (1, 2)` is `true`.

## Patterns
```dart
final (lo, hi) = minMax([3, 1, 4]);              // destructure a record
final {'name': String name} = {'name': 'Ann'};   // destructure a map
final [first, ...rest] = [1, 2, 3];              // destructure a list

if (json case {'id': int id, 'title': String t}) {
  print('Lesson $id: $t');                       // only runs if shape matches
}
```

## Exhaustive switch with sealed classes
```dart
sealed class LoadState {}
class Loading extends LoadState {}
class Loaded extends LoadState { Loaded(this.items); final List<String> items; }
class Failed extends LoadState { Failed(this.message); final String message; }

String describe(LoadState s) => switch (s) {
      Loading() => 'Loading…',
      Loaded(items: final items) when items.isEmpty => 'Nothing yet',
      Loaded(:final items) => '${items.length} lessons',
      Failed(:final message) => 'Error: $message',
    }; // no default needed; add a subclass and this stops compiling
```
This is exactly how BLoC states are rendered in modern Flutter code.

## Common mistakes
- **Using strings for states** (`'loading'`). Typos compile; enums and sealed classes don't.
- **Adding a `default`/`_` case to a sealed switch.** It hides the "you forgot a case" error.
- **Returning a `Map` from a function for two values.** Return a record instead.

## Remember it
> **"Enum names it, record groups it, pattern opens it."**

## Mind map
```text
Dart 3 data tools
├── enum: values · fields · methods · .name · .values
├── Record: (a, b) · (name: …) · $1 · value equality
├── Patterns
│   ├── destructure: var (a, b) = … · [x, ...rest] · {'k': v}
│   ├── if (x case Pattern) · when guards
│   └── switch expressions
└── sealed class → exhaustive switch
```

## Practice
1. Make an enum `Planet` with a `gravity` field for `earth (9.8)` and `mars (3.7)`.
2. Write `String label(LoadState s)` returning an emoji per state with a switch expression.

**Solution**
```dart
enum Planet {
  earth(9.8),
  mars(3.7);
  const Planet(this.gravity);
  final double gravity;
}

String label(LoadState s) => switch (s) {
      Loading() => '⏳',
      Loaded() => '✅',
      Failed() => '⚠️',
    };
```

## Connects to
- Next: [Exceptions and Error Handling](assets/exceptions.md)
- Later: [BLoC and Cubit](assets/bloc_pattern.md) uses sealed state classes.

## Reference
- Dart docs, *Enums*: https://dart.dev/language/enums
- Dart docs, *Records*: https://dart.dev/language/records
- Dart docs, *Patterns*: https://dart.dev/language/patterns
