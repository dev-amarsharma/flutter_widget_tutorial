# Operators and Expressions

> **In one line:** an expression produces a value; operators combine values. Dart adds handy ones like `~/`, `??`, `?.` and the cascade `..`.

**Module 1 · Basics** · ⏱ 8 min · After: Variables

## Why it matters
**Statements** do something and end with `;` (`print('hi');`). **Expressions** evaluate to a value (`2 + 3`, `'Hi ' + name`). Flutter code is full of expressions: widget arguments, conditions inside lists, computed sizes. Knowing the operators keeps that code short and readable.

## Arithmetic and comparison
```dart
print(7 + 2);   // 9
print(7 / 2);   // 3.5  (always a double)
print(7 ~/ 2);  // 3    (integer division)
print(7 % 2);   // 1    (remainder)
var lives = 3;
lives++;        // 4,  also --, +=, -=, *=
print(lives >= 3 && lives != 5); // true
```

## Type test operators
```dart
Object value = 'Dart';
if (value is String) print(value.length); // smart cast after `is`
var n = value as String;                  // cast; throws if wrong
print(value is! int);                     // true
```

## Null-aware operators
```dart
String? nickname;
print(nickname ?? 'Guest');   // ?? default if null
nickname ??= 'Dash';          // assign only if null
print(nickname?.length);      // ?. call only if not null
```

## Conditional and cascade
```dart
final label = lives > 0 ? 'Playing' : 'Game over'; // condition ? a : b

final buffer = StringBuffer()
  ..write('Hello')   // .. calls on the same object
  ..write(', Dart'); // and returns that object
print(buffer);       // Hello, Dart
```

## Precedence in one line
`()` → unary (`!`, `-`, `++`) → `* / ~/ %` → `+ -` → comparisons → `==` → `&&` → `||` → `??` → `?:` → assignment. When unsure, add parentheses.

## Common mistakes
- **Expecting `/` to give an `int`.** Use `~/` for whole-number division.
- **Using `as` instead of `is`.** `as` throws on the wrong type; test with `is` first.
- **Writing `if (x = 5)`.** Assignment is not a boolean; Dart rejects it. Use `==`.

## Remember it
> **"Two slashes wavy, the decimals go away"**: `~/` drops the fraction.

## Mind map
```text
Operators
├── Arithmetic: + - * / ~/ % ++ --
├── Compare & logic: == != < > <= >= && || !
├── Types: is · is! · as
├── Null-aware: ?? · ??= · ?.
└── Shortcuts: ?: (ternary) · .. (cascade)
```

## Practice
1. Split 17 sweets between 5 children: how many each and how many left?
2. Print `"Hello, <name>"` using `'friend'` when `name` is null.
3. Rewrite with a cascade: `final p = Paint(); p.color = c; p.strokeWidth = 4;`

**Solution**
```dart
print('${17 ~/ 5} each, ${17 % 5} left'); // 3 each, 2 left

String? name;
print('Hello, ${name ?? 'friend'}');

final p = Paint()
  ..color = c
  ..strokeWidth = 4;
```

## Connects to
- Next: [Strings and Interpolation](assets/strings_interpolation.md) → [Control Flow](assets/control_flow.md)
- Later: [Null Safety](assets/null_safety.md) explains `?` types in depth.

## Reference
- Dart docs, *Operators*: https://dart.dev/language/operators
