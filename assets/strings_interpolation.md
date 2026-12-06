# Strings and Interpolation

> **In one line:** strings are immutable UTF-16 text; put values inside them with `$name` or `${expression}`.

**Module 1 · Basics** · ⏱ 7 min · After: Operators

## Why it matters
Almost every screen shows text built from data: "3 lessons left", "Hi, Asha". Clean string building avoids messy `+` chains and formatting bugs.

## Creating strings
```dart
var single = 'Dart';
var double_ = "It's easy";          // use the other quote to avoid escaping
var multi = '''
Line one
Line two''';
var raw = r'C:\new\folder';        // raw: backslashes stay as typed
```

## Interpolation
```dart
final name = 'Asha';
final done = 3, total = 10;
print('Hi $name!');                         // simple identifier
print('Progress: ${done / total * 100}%');  // any expression needs {}
print('Name has ${name.length} letters');
```

## Useful methods
```dart
final s = '  Flutter is fun  ';
s.trim();                 // 'Flutter is fun'
s.toUpperCase();          // '  FLUTTER IS FUN  '
s.contains('fun');        // true
'a,b,c'.split(',');       // ['a', 'b', 'c']
'Dart'.padLeft(6, '*');   // '**Dart'
3.14159.toStringAsFixed(2); // '3.14'
int.parse('42');          // 42  (throws on bad input)
int.tryParse('x');        // null (safe)
```

## Building long strings
```dart
final buffer = StringBuffer();
for (final item in ['a', 'b', 'c']) {
  buffer.write(item);
}
print(buffer.toString()); // abc, without creating a new String each time
```

## Common mistakes
- **`'Total: $price.toStringAsFixed(2)'`** prints the variable then the literal text `.toStringAsFixed(2)`. Wrap expressions: `${price.toStringAsFixed(2)}`.
- **Using `int.parse` on user input.** Use `int.tryParse` and handle `null`.
- **Comparing with `identical`.** Use `==` to compare string contents.

## Remember it
> **"Dollar for a name, braces for a sum."**

## Mind map
```text
Strings
├── Literals: '…' "…" '''multi''' r'raw'
├── Interpolation: $name · ${expression}
├── Methods: trim · split · contains · padLeft · toUpperCase
├── Convert: int.parse / tryParse · toStringAsFixed
└── Build many: StringBuffer
```

## Practice
1. Print `Asha scored 87.5%` from `name = 'Asha'`, `score = 0.875`.
2. Turn `'  dart, flutter ,pub '` into `['dart', 'flutter', 'pub']`.

**Solution**
```dart
print('$name scored ${(score * 100).toStringAsFixed(1)}%');

final tags = '  dart, flutter ,pub '
    .split(',')
    .map((t) => t.trim())
    .toList();
```

## Connects to
- Next: [Control Flow](assets/control_flow.md)
- Later: the [Text widget](assets/text.md) displays these strings; [Internationalization](assets/internationalization.md) replaces hard-coded text.

## Reference
- Dart docs, *Strings*: https://dart.dev/language/built-in-types#strings
