# Classes and Objects

> **In one line:** a class is a blueprint (a type); an object is one instance built from it, with its own fields and shared methods.

**Module 6 · Objects** · ⏱ 10 min · After: Functions

## Why it matters
Flutter is object-oriented through and through: every widget is a class, every screen is an object tree. Your data (a `Lesson`, a `User`) should be classes too, not loose maps.

## A first class
```dart
class Person {
  // fields (instance variables)
  String name;
  int age;

  // constructor with named, required parameters
  Person({required this.name, required this.age});

  // method
  void displayInfo() => print('Name: $name, Age: $age');
}

void main() {
  final alice = Person(name: 'Alice', age: 20); // an instance
  alice.displayInfo();                          // Name: Alice, Age: 20
  print(alice is Person);                       // true
}
```
`new` is optional and normally omitted.

## Getters, setters and privacy
```dart
class Account {
  Account(this.owner);
  final String owner;
  int _balance = 0;              // _ = private to this library (file)

  int get balance => _balance;   // getter: read like a field
  set deposit(int amount) {      // setter: write like a field
    if (amount <= 0) throw ArgumentError('Must be positive');
    _balance += amount;
  }
}

final acc = Account('Asha')..deposit = 50;
print(acc.balance); // 50
```

## Static members
```dart
class AppInfo {
  static const version = '1.0.0'; // one value for the class
  static int opened = 0;
  static void open() => opened++;
}
AppInfo.open();
```

## Equality and printing
By default `==` checks identity (same object). Override `==`, `hashCode` and `toString` for value objects – or use a record or `package:equatable`.
```dart
@override
String toString() => 'Person($name, $age)';
```

## Immutable models
In Flutter prefer immutable data: `final` fields + a `const` constructor + a `copyWith` method. See [Constructors](assets/constructors.md).

## Common mistakes
- **Using `Map<String, dynamic>` as your model.** Typos in keys become runtime bugs. Make a class.
- **Thinking `_name` is private to the class.** It's private to the **file** (library).
- **Mutable public fields everywhere** – the UI can't tell what changed.

## Remember it
> **"Class = cookie cutter, object = cookie."**

## Mind map
```text
Class
├── Fields: instance · final · _private (per library)
├── Constructor → creates objects
├── Methods · getters (get) · setters (set)
├── static: belongs to the class, not objects
└── Object: identity · ==/hashCode · toString
```

## Practice
1. Create a `Lesson` class with `title`, `minutes` and a method `isShort` (< 10 minutes).
2. Add a getter `label` returning `'Title (8 min)'`.

**Solution**
```dart
class Lesson {
  const Lesson({required this.title, required this.minutes});
  final String title;
  final int minutes;

  bool isShort() => minutes < 10;
  String get label => '$title ($minutes min)';
}
```

## Connects to
- Next: [Constructors](assets/constructors.md) → [Inheritance](assets/inheritance_polymorphism.md)
- Later: [StatelessWidget](assets/statelesswidget.md) is "just a class with a build method".

## Reference
- Dart docs, *Classes*: https://dart.dev/language/classes
