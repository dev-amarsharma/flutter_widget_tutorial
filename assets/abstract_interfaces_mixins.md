# Abstract Classes, Interfaces and Mixins

> **In one line:** an abstract class defines *what* must exist, `implements` promises a contract, and a `mixin` adds reusable behaviour to many classes.

**Module 6 · Objects** · ⏱ 11 min · After: Inheritance

## Why it matters
Clean apps depend on **contracts**, not concrete classes: a `LessonRepository` can be a real API or a fake for tests. And Flutter animation code uses mixins like `SingleTickerProviderStateMixin` – you need to know what `with` means.

## Abstract classes
```dart
abstract class Shape {
  double get area;                 // abstract: no body
  void describe() => print('Area: ${area.toStringAsFixed(1)}'); // concrete
}

class Circle extends Shape {
  Circle(this.r);
  final double r;
  @override
  double get area => 3.14159 * r * r;
}
// Shape() ❌ cannot create an abstract class
```

## Interfaces with implements
Every class is also an interface. `implements` means "I provide all of your members myself".
```dart
abstract interface class LessonRepository {
  Future<List<String>> fetchTitles();
}

class ApiLessonRepository implements LessonRepository {
  @override
  Future<List<String>> fetchTitles() async => ['Variables', 'Widgets'];
}

class FakeLessonRepository implements LessonRepository {
  @override
  Future<List<String>> fetchTitles() async => ['Test lesson'];
}
```
A class can implement **many** interfaces but extend only one class.

## Mixins
```dart
mixin Logging {
  void log(String msg) => print('[${runtimeType}] $msg');
}

mixin Rating {
  int stars = 0;
  void rate(int s) => stars = s.clamp(0, 5);
}

class Course with Logging, Rating {}

final c = Course()..rate(4)..log('rated');
```
Restrict where a mixin can be used with `mixin Saves on State<MyWidget>`.

## Dart 3 class modifiers (quick view)
| Modifier | Means |
|---|---|
| `abstract` | can't be instantiated |
| `interface` | others may implement, not extend (outside the library) |
| `base` | others may extend, not implement |
| `final` | no subtypes outside the library |
| `sealed` | known, closed set of subtypes → exhaustive `switch` |
| `mixin class` | usable as class and as mixin |

## In Flutter
```dart
class _SpinnerState extends State<Spinner>
    with SingleTickerProviderStateMixin {   // adds a vsync ticker
  late final controller = AnimationController(vsync: this, duration: const Duration(seconds: 1));
}
```

## Common mistakes
- **Using `extends` when you only need the contract.** `implements` keeps classes independent.
- **Mixins with constructors.** A `mixin` cannot declare a generative constructor.
- **Depending on the concrete `ApiLessonRepository` in widgets.** Depend on the abstract type so tests can swap it.

## Remember it
> **"Abstract says what, implements promises it, with lends a hand."**

## Mind map
```text
Contracts & reuse
├── abstract class: no instances · abstract members
├── implements: fulfil an interface (many allowed)
├── extends: inherit code (one parent)
├── mixin + with: reusable behaviour · on Type restriction
└── Modifiers: interface · base · final · sealed · mixin class
```

## Practice
1. Write an abstract `Animal` with `String sound()`, and `Dog`/`Cat` implementations.
2. Write a mixin `Countable` with `int count` and `void increment()`, and use it in `Clicker`.

**Solution**
```dart
abstract class Animal { String sound(); }
class Dog extends Animal { @override String sound() => 'Woof'; }
class Cat extends Animal { @override String sound() => 'Meow'; }

mixin Countable {
  int count = 0;
  void increment() => count++;
}
class Clicker with Countable {}
```

## Connects to
- Next: [Enums, Records and Patterns](assets/enums_records_patterns.md)
- Later: [Explicit Animations](assets/explicit_animations.md) (ticker mixins), [Clean Architecture](assets/clean_architecture_basics.md) (repository interfaces).

## Reference
- Dart docs, *Mixins*: https://dart.dev/language/mixins
- Dart docs, *Class modifiers*: https://dart.dev/language/class-modifiers
