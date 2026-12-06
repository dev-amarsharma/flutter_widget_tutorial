# Variables and Data Types

> **In one line:** a variable is a named reference to a value. Dart always knows the value's type, even when you write `var`.

**Module 1 · Basics** · ⏱ 8 min · Start here

## Why it matters
Every app stores data: a score, a user name, a list of lessons. Choosing the right type and keyword decides what can change and what the compiler can check for you. Dart is **statically typed**: most mistakes appear as red lines in the editor, not as crashes on a user's phone.

## The syntax
```dart
void main() {
  String firstName = 'Asha';    // explicit type
  var lastName = 'Rao';         // type String is inferred
  int age = 20;
  double height = 5.9;
  bool isMember = false;

  print('Name is $firstName $lastName, age $age');
}
```
Read a declaration left to right: **type (or `var`) → name → `=` value → `;`**.

## The built-in types
| Type | Holds | Example |
|---|---|---|
| `int` | whole numbers | `42`, `-7` |
| `double` | decimals | `3.14` |
| `num` | `int` or `double` | `num n = 1;` |
| `String` | text (UTF-16) | `'Dart'` |
| `bool` | `true` / `false` | `isReady` |
| `List<T>` | ordered items | `[1, 2, 3]` |
| `Set<T>` | unique items | `{'a', 'b'}` |
| `Map<K, V>` | key → value | `{'lang': 'Dart'}` |
| `Record` | fixed group of values | `('Dash', 10)` |

Everything is an **object** (even `5` has methods: `5.isOdd`). `int`, `double`, `String` and `bool` are **immutable**: `'Hello ' + 'world'` creates a *new* string.

## var, dynamic and Object?
```dart
var count = 0;        // inferred int. count = 'x'; ❌ compile error
dynamic anything = 0; // type checks turned off. Avoid unless you must.
Object? value = 0;    // any type, but you must check before using it
```
`var` is **not** "any type": it fixes the type at the first assignment.

## Where variables live
- **Local** – inside a function or block, visible only there.
- **Instance field** – inside a class, one per object.
- **Top-level / static** – one shared value for the whole program.

The garbage collector frees objects nothing refers to any more, so you never call `free()`.

## Common mistakes
- **Thinking `var` means "any type".** It means "infer the type once". Use `dynamic` only for truly unknown data (raw JSON) and convert quickly.
- **Using `int` for money with decimals, or `double` for money at all.** Store cents as `int`.
- **Reading a variable before giving it a value.** Non-nullable locals must be assigned before use; the compiler stops you.

## Remember it
> **"Type is a promise."** Once Dart knows the type, it holds you to it.

## Mind map
```text
Variables
├── Declare: Type name = value | var name = value
├── Types
│   ├── int · double · num
│   ├── String · bool
│   └── List · Set · Map · Record
├── Flexible: var (inferred) · dynamic (unchecked) · Object? (checked)
└── Scope: local · instance · top-level/static
```

## Practice
1. Declare your name, age, height and whether you like Dart, then print one sentence using them.
2. What type does Dart infer for `var price = 9;`? Can you then write `price = 9.5;`?
3. Fix: `var score; score = 10; score = 'ten';`

**Solution**
```dart
String name = 'Asha';
int age = 20;
double height = 1.62;
bool likesDart = true;
print('$name is $age, ${height}m tall, likes Dart: $likesDart');

// 2: int. 9.5 is a double, so the assignment is a compile error.
//    Write `double price = 9;` if decimals are possible.

// 3: `var score;` without a value infers dynamic. Give it a type:
int score = 10;
```

## Connects to
- Next: [final vs const](assets/final_vs_const.md) → [Operators](assets/operators_expressions.md)
- Later: [Null Safety](assets/null_safety.md) adds `?` to types.

## Reference
- Dart docs, *Variables*: https://dart.dev/language/variables
- Dart docs, *Built-in types*: https://dart.dev/language/built-in-types
