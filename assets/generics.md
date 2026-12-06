# Generics

> **In one line:** generics are type parameters (`<T>`) that let one class or function work with many types while staying type-safe.

**Module 5 · Collections** · ⏱ 8 min · After: Lists, Sets and Maps

## Why it matters
You already use generics: `List<String>`, `Future<User>`, `Stream<int>`, `ValueNotifier<bool>`. Writing your own generic helpers removes copy-paste code and keeps the compiler on your side.

## Generic functions
```dart
T firstElement<T>(List<T> list) {
  if (list.isEmpty) throw StateError('The list is empty');
  return list.first;
}

final n = firstElement([1, 2, 3]);    // T inferred as int
final s = firstElement(['a', 'b']);   // T inferred as String
```

## Bounded type parameters
```dart
T maxValue<T extends Comparable<T>>(T a, T b) =>
    a.compareTo(b) > 0 ? a : b;

print(maxValue(3, 7));          // 7
print(maxValue('apple', 'kiwi')); // kiwi
```
`extends` limits `T` to types that have the methods you need.

## Generic classes
```dart
class Box<T> {
  Box(this.value);
  T value;
}

class Result<T> {
  const Result.ok(this.data) : error = null;
  const Result.fail(this.error) : data = null;
  final T? data;
  final String? error;
}

final box = Box<int>(5);
final r = Result<String>.ok('loaded');
```

## Why not just use `dynamic`?
```dart
List<dynamic> anything = [1, 'two'];
// anything[1].isEven  → compiles, crashes at runtime
List<int> numbers = [1, 2];
// numbers.add('three') → compile error, caught early
```

## Common mistakes
- **Leaving out the type on empty literals:** `final ids = [];` is `List<dynamic>`. Write `<int>[]`.
- **Over-generalising.** Add a type parameter only when two or more real types need the code.
- **Forgetting the bound** and then calling `compareTo` on a plain `T`.

## Remember it
> **"T is a blank you fill in later – but only once."**

## Mind map
```text
Generics <T>
├── Functions: T first<T>(List<T>)
├── Classes: Box<T> · Result<T>
├── Bounds: <T extends Comparable<T>>
├── Inference: firstElement([1]) → T = int
└── Everywhere in Flutter: Future<T> · Stream<T> · State<W>
```

## Practice
1. Write `List<T> repeat<T>(T value, int times)`.
2. Write a `Pair<A, B>` class with `first` and `second`.

**Solution**
```dart
List<T> repeat<T>(T value, int times) => List.filled(times, value);

class Pair<A, B> {
  const Pair(this.first, this.second);
  final A first;
  final B second;
}
```

## Connects to
- Next: [Classes and Objects](assets/classes_objects.md)
- Later: [Futures](assets/futures_async_await.md) (`Future<T>`), [StatefulWidget](assets/statefulwidget.md) (`State<MyWidget>`).

## Reference
- Dart docs, *Generics*: https://dart.dev/language/generics
