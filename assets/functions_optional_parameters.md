# Functions and Parameters

> **In one line:** a function names a piece of behaviour; Dart parameters can be positional, optional `[ ]`, or named `{ }` with defaults and `required`.

**Module 4 · Functions** · ⏱ 9 min · After: Control Flow

## Why it matters
Flutter's whole API uses named parameters: `Text('Hi', style: ..., maxLines: 2)`. Knowing the parameter kinds lets you read any widget's constructor and write clean helpers.

## Declaring and calling
```dart
// return type, name, parameters
int add(int a, int b) {   // a, b are parameters
  return a + b;
}

int square(int x) => x * x; // arrow body: one expression

void main() {
  print(add(10, 20));       // 10, 20 are arguments
  print(square(4));
}
```

## Three kinds of parameters
```dart
// 1. Required positional
String greet(String name) => 'Hi $name';

// 2. Optional positional – in [ ], nullable or with a default
String sign(String msg, [String? author]) => '$msg — ${author ?? 'Anonymous'}';

// 3. Named – in { }, optional unless `required`
void setSize({int width = 10, required int height}) {
  print('$width x $height');
}

void main() {
  sign('Hello');                    // Hello — Anonymous
  setSize(height: 20);              // 10 x 20
  setSize(height: 5, width: 30);    // order of named args does not matter
}
```

## Returning more than one value (records)
```dart
(String, int) userInfo(Map<String, dynamic> json) =>
    (json['name'] as String, json['age'] as int);

final (name, age) = userInfo({'name': 'Dash', 'age': 10});
```

## Functions without a result
`void` means "returns nothing useful". `Never` means "never returns" (always throws). Async functions return `Future<T>` – see [Futures](assets/futures_async_await.md).

## Common mistakes
- **Mixing `[ ]` and `{ }`** in one function – not allowed. Pick one optional style.
- **Optional parameter without a default and without `?`.** It could be null, so the compiler refuses it.
- **Using arrow syntax for several statements.** `=>` takes exactly one expression.

## Remember it
> **"Square brackets: maybe by position. Curly braces: by name."**

## Mind map
```text
Functions
├── Shape: ReturnType name(params) { body } | => expr
├── Parameters
│   ├── required positional
│   ├── optional positional [ ]
│   └── named { } · default values · required
├── Return: value · record (a, b) · void · Never
└── Arguments: positional order · name: value
```

## Practice
1. Write `double area({required double w, double h = 1})`.
2. Write `String describe(String name, [int? age])` that omits the age when missing.
3. Return min and max of a list as a record.

**Solution**
```dart
double area({required double w, double h = 1}) => w * h;

String describe(String name, [int? age]) =>
    age == null ? name : '$name ($age)';

(int, int) minMax(List<int> xs) {
  var lo = xs.first, hi = xs.first;
  for (final x in xs) {
    if (x < lo) lo = x;
    if (x > hi) hi = x;
  }
  return (lo, hi);
}
```

## Connects to
- Next: [Arrow Functions, Closures and Higher-Order Functions](assets/closures_higher_order.md)
- Later: [Classes and Objects](assets/classes_objects.md) – methods are functions on objects.

## Reference
- Dart docs, *Functions*: https://dart.dev/language/functions
