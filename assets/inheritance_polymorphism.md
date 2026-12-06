# Inheritance and Polymorphism

> **In one line:** `extends` makes a subclass that reuses and overrides a parent class; polymorphism lets code use the parent type while each object behaves its own way.

**Module 6 · Objects** · ⏱ 9 min · After: Constructors

## Why it matters
`class MyApp extends StatelessWidget` – you write this on day one. Understanding `extends`, `super` and `@override` explains what Flutter expects from your widgets.

## extends, super and @override
```dart
class Person {
  Person({required this.name, required this.age});
  final String name;
  final int age;
  void displayInfo() => print('Name: $name, Age: $age');
}

class Student extends Person {
  Student({required super.name, required super.age, required this.university});
  final String university;

  @override
  void displayInfo() {
    super.displayInfo();               // run the parent version first
    print('University: $university');
  }

  void study() => print('$name is studying');
}
```
`super.name` in the parameter list forwards the value to the parent constructor (Dart 2.17+).

## Polymorphism
```dart
final people = <Person>[
  Person(name: 'Ann', age: 40),
  Student(name: 'Bob', age: 20, university: 'NTHU'),
];
for (final p in people) {
  p.displayInfo(); // each object runs its own version
}

final Person someone = people[1];
print(someone is Student);      // true
print(someone.runtimeType);     // Student
if (someone is Student) someone.study(); // promoted after `is`
```

## How Flutter uses it
```dart
class Greeting extends StatelessWidget {     // inherit from the framework
  const Greeting({super.key});                // forward `key` to the parent
  @override
  Widget build(BuildContext context) => const Text('Hello'); // override
}
```
Flutter holds your widget as a `Widget` and calls `build` – polymorphism in action.

## Prefer composition
Dart has **single inheritance**: one parent class. Flutter itself prefers **composing** small widgets (a `Container` *has* a child) over deep inheritance trees. Inherit from framework base classes; compose everything else.

## Common mistakes
- **Forgetting `@override`.** It still works but you lose the check that the parent really has that method (enable the `annotate_overrides` lint).
- **Subclassing a widget like `Text` to change its style.** Wrap it in your own widget instead.
- **Casting with `as` without checking `is`** – throws if the object is another subtype.

## Remember it
> **"Extend the framework, compose your app."**

## Mind map
```text
Inheritance
├── class B extends A (single parent)
├── super: super.field params · super.method()
├── @override: replace behaviour
├── Polymorphism: A variable, B behaviour
│   └── is / is! / as · runtimeType
└── Flutter: extends StatelessWidget / State<T>; compose the rest
```

## Practice
1. Create `Employee extends Person` with a `company` field and an overridden `displayInfo`.
2. Given `List<Person>`, count how many are `Student`s.

**Solution**
```dart
class Employee extends Person {
  Employee({required super.name, required super.age, required this.company});
  final String company;

  @override
  void displayInfo() {
    super.displayInfo();
    print('Company: $company');
  }
}

final students = people.whereType<Student>().length;
```

## Connects to
- Next: [Abstract Classes, Interfaces and Mixins](assets/abstract_interfaces_mixins.md)
- Later: [StatelessWidget](assets/statelesswidget.md) and [StatefulWidget](assets/statefulwidget.md).

## Reference
- Dart docs, *Extend a class*: https://dart.dev/language/extend
