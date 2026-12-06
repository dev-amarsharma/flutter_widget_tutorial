# Control Flow: if, switch and loops

> **In one line:** `if` and `switch` choose a path, loops repeat work; in Dart 3 `switch` is also an expression that must cover every case.

**Module 2 · Control flow** · ⏱ 10 min · After: Operators

## Why it matters
Apps react: show a login screen *if* no user, repeat a row *for* every lesson, pick a colour *depending on* the level. Dart 3's switch expressions make those decisions short and checked by the compiler.

## if / else
```dart
final score = 72;
if (score >= 90) {
  print('Gold');
} else if (score >= 60) {
  print('Silver');
} else {
  print('Try again');
}
final badge = score >= 60 ? 'Pass' : 'Fail'; // expression form
```

## switch statement and switch expression
```dart
const level = 'beginner';

switch (level) {               // statement: no break needed in Dart 3
  case 'beginner':
    print('Start with Dart');
  case 'advanced':
    print('Go to testing');
  default:
    print('Explore');
}

final minutes = switch (level) { // expression: returns a value
  'beginner' => 10,
  'intermediate' || 'advanced' => 20,
  _ => 15,                       // _ matches anything else
};
```
Cases can also test ranges: `case >= 90: ...` or `int n when n.isEven => ...`.

## Loops
```dart
for (var i = 0; i < 3; i++) print(i);        // classic counter

for (final name in ['Ann', 'Bob']) print(name); // for-in over a collection

var tries = 0;
while (tries < 3) { tries++; }                // check first

do { tries--; } while (tries > 0);            // run at least once

for (var i = 0; i < 10; i++) {
  if (i.isOdd) continue;  // skip to next round
  if (i > 6) break;       // leave the loop
  print(i);               // 0 2 4 6
}
```
Labels let `break` leave an outer loop: `outer: for (...) { for (...) { break outer; } }`.

## Collection if / for (used everywhere in Flutter)
```dart
final isPro = true;
final items = [
  'Home',
  if (isPro) 'Pro tools',
  for (final n in [1, 2]) 'Lesson $n',
]; // [Home, Pro tools, Lesson 1, Lesson 2]
```
This is how you add widgets conditionally inside `children: [...]`.

## Closures in loops are safe
Each iteration of a `for` loop gets its **own** `i`, so callbacks created in a loop remember the right value (unlike old JavaScript `var`).

## Common mistakes
- **Writing `break` in every Dart 3 switch case.** Not needed any more; cases don't fall through.
- **Forgetting the `_` case** in a switch expression over strings or ints: the compiler reports it is not exhaustive.
- **Infinite `while` loops** because the condition variable never changes.

## Remember it
> **"If picks, switch matches, loops repeat."**

## Mind map
```text
Control flow
├── Choose
│   ├── if / else if / else · ?: ternary
│   └── switch: statement · expression (=>) · patterns · when guards
├── Repeat
│   ├── for (i) · for-in · while · do-while
│   └── break · continue · labels
└── In collections: if · for (Flutter children lists)
```

## Practice
1. Write a switch expression mapping `hour` to `'Morning'` (<12), `'Afternoon'` (<18) or `'Evening'`.
2. Print the even numbers from 1 to 10 with a `for` loop and `continue`.
3. Build `['Start', 'Bonus']` only when `hasBonus` is true, else `['Start']`, with collection if.

**Solution**
```dart
final part = switch (hour) {
  < 12 => 'Morning',
  < 18 => 'Afternoon',
  _ => 'Evening',
};

for (var i = 1; i <= 10; i++) {
  if (i.isOdd) continue;
  print(i);
}

final steps = ['Start', if (hasBonus) 'Bonus'];
```

## Connects to
- Next: [Null Safety](assets/null_safety.md) → [Functions](assets/functions_optional_parameters.md)
- Later: [Enums, Records and Patterns](assets/enums_records_patterns.md) unlocks the full power of `switch`.

## Reference
- Dart docs, *Branches*: https://dart.dev/language/branches
- Dart docs, *Loops*: https://dart.dev/language/loops
