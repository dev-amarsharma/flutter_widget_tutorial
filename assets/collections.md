# Lists, Sets and Maps

> **In one line:** `List` = ordered items by index, `Set` = unique items, `Map` = values looked up by key. All are generic: `List<int>`, `Map<String, User>`.

**Module 5 · Collections** · ⏱ 10 min · After: Control Flow

## Why it matters
Screens show collections: a list of lessons, a set of favourite ids, a map of settings. JSON from an API arrives as `List` and `Map`. Choosing the right collection makes code shorter and faster.

## List
```dart
final scores = <int>[10, 20, 30];
scores.add(40);          // [10, 20, 30, 40]
scores[0] = 15;          // replace by index
scores.removeAt(1);      // [15, 30, 40]
print(scores.length);    // 3
print(scores.first);     // 15
final fixed = List.filled(3, 0); // fixed length: [0, 0, 0]
```

## Set
```dart
final tags = {'dart', 'flutter'};
tags.add('dart');               // ignored, already there
print(tags.contains('flutter')); // true – fast lookup
final both = tags.intersection({'flutter', 'firebase'}); // {flutter}
```
`{}` alone is an empty **Map**. Write `<String>{}` for an empty set.

## Map
```dart
final langs = <String, String>{
  'lang': 'Dart',
  'client': 'Flutter',
};
langs['server'] = 'Firebase';   // add or replace
langs.remove('client');
print(langs['lang']);           // Dart
print(langs['missing']);        // null – lookup returns V?

for (final e in langs.entries) {
  print('${e.key}: ${e.value}');
}
```

## Transforming collections
```dart
final names = ['ann', 'bob', 'cy'];
names.map((n) => n.toUpperCase()).toList();  // [ANN, BOB, CY]
names.where((n) => n.length > 2).toList();   // [ann, bob]
names.any((n) => n.startsWith('c'));         // true
final joined = [...names, 'dee'];            // spread operator
final byLength = {for (final n in names) n: n.length}; // map comprehension
```

## Which one?
| Need | Use |
|---|---|
| Order and duplicates matter | `List` |
| "Have I seen this?" checks | `Set` |
| Find a value by an id/key | `Map` |
| First-in, first-out queue | `Queue` from `dart:collection` |

## Common mistakes
- **`var s = {};` expecting a Set.** It's a `Map<dynamic, dynamic>`.
- **Modifying a list while looping over it** with for-in: throws `ConcurrentModificationError`. Use `removeWhere`.
- **Assuming `map['key']` is non-null.** It returns `V?`; handle the null.

## Remember it
> **"List lines up, Set says once, Map looks up."**

## Mind map
```text
Collections
├── List<T>: index · add · removeAt · first/last
├── Set<T>: unique · contains · union/intersection
├── Map<K,V>: [key] → V? · entries · keys · values
├── Transform: map · where · any · fold · toList
└── Literals: [...spread] · if/for inside · {k: v for …}
```

## Practice
1. Remove duplicates from `[3, 1, 3, 2, 1]` keeping a List.
2. Count words: `'a b a c b a'` → `{a: 3, b: 2, c: 1}`.

**Solution**
```dart
final unique = [3, 1, 3, 2, 1].toSet().toList(); // [3, 1, 2]

final counts = <String, int>{};
for (final w in 'a b a c b a'.split(' ')) {
  counts[w] = (counts[w] ?? 0) + 1;
}
```

## Connects to
- Next: [Generics](assets/generics.md)
- Later: [ListView](assets/listview.md) turns a List into widgets; [JSON](assets/json_parsing.md) decodes to Map/List.

## Reference
- Dart docs, *Collections*: https://dart.dev/language/collections
- Dart docs, *Iterable collections*: https://dart.dev/libraries/collections/iterables
