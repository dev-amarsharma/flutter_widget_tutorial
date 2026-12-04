# Type Inference

> **In one line:** Kotlin is statically typed, but you rarely have to write the type — the compiler works it out from the value and never changes it afterwards.

**Module 1 · Basics** · ⏱ 6 min

## Why it matters
Inference keeps code short without losing safety. Every variable still has exactly one type, checked at compile time. Knowing *what* gets inferred prevents surprises like `Int` overflow or a `List` you cannot add to.

## How it works
```kotlin
val count = 10          // Int
val big = 10L           // Long  (L suffix)
val price = 9.99        // Double
val ratio = 0.5f        // Float (f suffix)
val name = "Kai"        // String
val ok = true           // Boolean
val letters = listOf('a', 'b')   // List<Char>
val ages = mapOf("Kai" to 7)     // Map<String, Int>
```
The type is fixed forever:
```kotlin
var level = 1
// level = "two"   // ❌ Type mismatch: inferred type is Int
```

## Number literal rules
| Literal | Inferred type |
|---|---|
| `42` | `Int` (or `Long` if it does not fit in Int) |
| `42L` | `Long` |
| `3.14` | `Double` |
| `3.14f` | `Float` |
| `0xFF`, `0b1010` | `Int` |
| `1_000_000` | `Int` (underscores are just for reading) |

An explicit type can make a smaller type: `val b: Byte = 1`.

## Inference from expressions and functions
```kotlin
val result = if (ok) 1 else 0          // Int
val label = when (count) { 0 -> "none"; else -> "some" }   // String
fun double(x: Int) = x * 2             // return type Int inferred
```
If branches have different types, Kotlin picks the closest common supertype:
```kotlin
val mixed = if (ok) 1 else "one"       // Any  — usually a sign of a mistake
```

## When to write the type yourself
- **Public API**: public functions and properties should declare types so a change inside does not silently change your API.
- **Empty collections**: `val ids = mutableListOf<Int>()` or `val ids: MutableList<Int> = mutableListOf()`.
- **Wider type on purpose**: `val shape: Shape = Circle()`.
- **Nullable start**: `var user: User? = null`.
- **Readability**: when the right side is long and the type is not obvious.

## Special types you will meet
- `Any` – the root of all non-null types.
- `Unit` – "no useful value" (like Java's `void`), inferred for functions with a block body and no return.
- `Nothing` – a function that never returns, e.g. `throw` or `TODO()`; it fits into any type.

```kotlin
fun fail(msg: String): Nothing = throw IllegalStateException(msg)
val name: String = userName ?: fail("No name")   // Nothing fits where String is expected
```

## Common mistakes
- Thinking inference means dynamic typing — it does not; types never change at runtime.
- `val list = emptyList()` → error: the compiler cannot infer the element type. Write `emptyList<String>()`.
- Integer division surprise: `val avg = 7 / 2` is `3` (Int). Use `7 / 2.0` or `.toDouble()`.

## Remember it
> **"Kotlin guesses once and never forgets."** Annotate types at the edges (public API), let inference work inside.

## Mind map
```text
Type inference
├── From literals
│   ├── 1 → Int · 1L → Long
│   ├── 1.0 → Double · 1f → Float
│   └── "x" → String · true → Boolean
├── From expressions (if / when / function body)
│   └── different branch types → common supertype (often Any)
├── Write the type when
│   ├── public API
│   ├── empty collections
│   ├── nullable or wider type
└── Special types: Any · Unit · Nothing
```

## Practice
What type does each value get?
```kotlin
val a = 7 / 2
val b = 7 / 2.0
val c = listOf(1, 2.5)
val d = if (a > 3) "big" else null
```

**Solution**
```kotlin
// a: Int (3)   b: Double (3.5)
// c: a List of the common supertype of Int and Double —
//    Number (the IDE shows it as {Comparable<*> & Number})
// d: String?   — String or null
```

## Connects to
- Previous: [val vs var](assets/val_vs_var.md)
- Next: [Primitive types](assets/primitive_types.md)
- Related: [Generics](assets/generics_kotlin.md) (inference of type arguments)

## Reference
- Kotlin docs, *Basic types*: https://kotlinlang.org/docs/basic-types.html
- Kotlin docs, *Numbers*: https://kotlinlang.org/docs/numbers.html
