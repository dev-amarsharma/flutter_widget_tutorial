# final vs const

> **In one line:** `final` = set once at runtime; `const` = known at compile time and shared. Both stop reassignment.

**Module 1 · Basics** · ⏱ 6 min · After: Variables

## Why it matters
Values that never change make code easier to reason about. In Flutter, `const` widgets are created once and **skipped on rebuild**, which is free performance.

## The difference
```dart
final startedAt = DateTime.now(); // ✅ computed when this line runs
const maxLives = 3;               // ✅ literal, known when compiling
// const now = DateTime.now();    // ❌ not a compile-time constant

final names = ['Ann'];
names.add('Bob');                 // ✅ the list itself can change
// names = [];                    // ❌ the variable cannot be reassigned

const ids = [1, 2];
// ids.add(3);                    // ❌ runtime error: const lists are deeply immutable
```

| | `final` | `const` |
|---|---|---|
| When is the value fixed? | first assignment (runtime) | compile time |
| Can the object change inside? | yes | no (deeply immutable) |
| Identical copies shared? | no | yes, one canonical instance |
| Allowed for fields? | yes | only `static const` |

## const in Flutter
```dart
class Header extends StatelessWidget {
  const Header({super.key});          // const constructor
  @override
  Widget build(BuildContext context) {
    return const Padding(              // whole subtree is constant
      padding: EdgeInsets.all(16),
      child: Text('Lessons'),
    );
  }
}
```
Put `const` on widgets whose inputs are all constants. The `prefer_const_constructors` lint will suggest them for you.

## Common mistakes
- **Believing `final` makes an object immutable.** It locks the variable, not the list or object it points to.
- **Using `const` with runtime values** like `DateTime.now()` or a constructor argument.
- **Forgetting `const` on static widgets** – not a bug, but extra rebuild work in big lists.

## Remember it
> **"final = Fixed Later, const = Carved in stone."**

## Mind map
```text
Immutability
├── final → assign once, at runtime, contents may change
├── const → compile-time, deeply immutable, canonical
│   └── const widgets are skipped on rebuild
└── var → can be reassigned
```

## Practice
1. Which of these compile? `const a = 2 * 3;` `const b = DateTime.now();` `final c = DateTime.now();`
2. Make this list impossible to modify: `final colors = ['red'];`

**Solution**
```dart
const a = 2 * 3;            // ✅ arithmetic on constants is constant
// const b = DateTime.now(); ❌
final c = DateTime.now();   // ✅

const colors = ['red'];     // or: final colors = List.unmodifiable(['red']);
```

## Connects to
- Next: [Operators and Expressions](assets/operators_expressions.md)
- Later: [Constructors](assets/constructors.md) shows `const` constructors; [Performance Basics](assets/performance_optimization_basics.md) uses `const` widgets.

## Reference
- Dart docs, *Final and const*: https://dart.dev/language/variables#final-and-const
