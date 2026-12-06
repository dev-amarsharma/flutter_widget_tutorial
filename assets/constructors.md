# Constructors: named, const and factory

> **In one line:** constructors build objects; Dart offers shorthand (`this.x`), named constructors, initializer lists, `const` constructors and `factory` constructors.

**Module 6 · Objects** · ⏱ 9 min · After: Classes and Objects

## Why it matters
Every widget call is a constructor call: `Text('Hi')`, `EdgeInsets.all(8)`, `Image.asset(...)`. Model classes use `fromJson` factory constructors. Mastering constructors lets you read and write Flutter APIs fluently.

## Generative constructor shorthand
```dart
class Point {
  Point(this.x, this.y);   // assigns fields directly
  final double x, y;
}
```

## Named constructors
```dart
class Person {
  Person({required this.name, required this.age});

  Person.fromMap(Map<String, dynamic> data)   // a second way to build
      : name = data['name'] as String,         // initializer list
        age = data['age'] as int;

  Person.guest() : this(name: 'Guest', age: 0); // redirecting

  final String name;
  final int age;
}

final p = Person.fromMap({'name': 'Dave', 'age': 25});
```
Flutter is full of them: `EdgeInsets.symmetric`, `ListView.builder`, `Image.network`.

## Initializer lists and asserts
```dart
class Level {
  Level(this.value) : assert(value >= 1, 'Levels start at 1');
  final int value;
}
```
The initializer list (after `:`) runs **before** the body; use it for final fields and asserts.

## const constructors
```dart
class Tag {
  const Tag(this.label);  // all fields must be final
  final String label;
}
const a = Tag('dart');
const b = Tag('dart');
print(identical(a, b));   // true – one shared instance
```
That's why `const Text('Hi')` and `const SizedBox(height: 8)` are cheap.

## factory constructors
A `factory` may return an existing object or a subtype instead of always creating a new one.
```dart
class Logger {
  Logger._internal();
  static final Logger _instance = Logger._internal();
  factory Logger() => _instance;    // singleton
}

class User {
  const User(this.id, this.name);
  final int id;
  final String name;

  factory User.fromJson(Map<String, dynamic> json) =>
      User(json['id'] as int, json['name'] as String);
}
```

## copyWith for immutable models
```dart
User copyWith({String? name}) => User(id, name ?? this.name);
```

## Common mistakes
- **Assigning final fields in the constructor body.** Too late – use `this.x` or the initializer list.
- **A `const` constructor with a non-final field.** Not allowed.
- **Using `this` inside an initializer list expression** – not available yet.

## Remember it
> **"Named for variety, const for sharing, factory for choosing."**

## Mind map
```text
Constructors
├── Default: Point(this.x, this.y)
├── Named: Person.fromMap(…) · Person.guest()
├── Initializer list: : field = …, assert(…)
├── const: final fields · canonical instances
├── factory: cache · subtype · fromJson
└── Private: Logger._internal()
```

## Practice
1. Add a named constructor `Lesson.quick(String title)` that sets `minutes` to 5.
2. Write `factory Lesson.fromJson(Map<String, dynamic> j)`.

**Solution**
```dart
class Lesson {
  const Lesson({required this.title, required this.minutes});
  const Lesson.quick(this.title) : minutes = 5;

  factory Lesson.fromJson(Map<String, dynamic> j) => Lesson(
        title: j['title'] as String,
        minutes: j['minutes'] as int? ?? 5,
      );

  final String title;
  final int minutes;
}
```

## Connects to
- Next: [Inheritance and Polymorphism](assets/inheritance_polymorphism.md)
- Later: [JSON and Model Classes](assets/json_parsing.md) is built on `fromJson` factories.

## Reference
- Dart docs, *Constructors*: https://dart.dev/language/constructors
