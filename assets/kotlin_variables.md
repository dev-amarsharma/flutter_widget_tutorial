# Variables

> **In one line:** a variable is a named box for a value. In Kotlin you declare it with `val` (read-only) or `var` (changeable), and the compiler always knows its type.

**Module 1 · Basics** · ⏱ 8 min · Start here

## Why it matters
Every program stores data: a score, a user name, a list of lessons. How you declare that data decides who can change it and when. Kotlin pushes you towards safe, read-only values, which removes a whole family of bugs.

## The syntax
```kotlin
val appName: String = "Kotlin Quest"   // keyword  name  : Type = value
var score = 0                          // type Int is inferred
score += 10                            // OK, var can be reassigned
// appName = "Other"                   // ❌ compile error: val cannot be reassigned
```

Read the declaration from left to right: **keyword → name → (optional) type → value**.

## Where variables can live
| Place | Example | Visible to |
|---|---|---|
| Local (inside a function) | `val total = a + b` | That block only |
| Property (inside a class) | `class Player { var lives = 3 }` | Every instance of the class |
| Top-level (in a file) | `val MAX_LIVES = 3` | The whole package (and others when imported) |

```kotlin
const val MAX_LIVES = 3          // compile-time constant, top-level or in an object

class Player(val name: String) { // name is a property declared in the constructor
    var lives = MAX_LIVES        // property with an initial value
}

fun main() {
    val player = Player("Asha")  // local variable
    player.lives--               // change the property, not the val
    println("${player.name} has ${player.lives} lives")
}
```

## Declare now, assign later
A local `val` may be assigned exactly once, even if not on the same line, as long as the compiler can prove it happens before use:
```kotlin
val message: String
if (score > 50) {
    message = "Great!"
} else {
    message = "Keep going"
}
println(message)
```
Better still, use an expression: `val message = if (score > 50) "Great!" else "Keep going"`.

## `const val` vs `val`
- `const val` is replaced at compile time. Only allowed for `String` and primitive types, at top level or inside an `object` / `companion object`.
- `val` is computed at runtime and can hold any type, e.g. `val startedAt = System.currentTimeMillis()`.

## Naming rules
- Use **camelCase** for variables and properties: `userName`, `isLoggedIn`.
- Use **SCREAMING_SNAKE_CASE** for constants: `MAX_RETRIES`.
- Booleans read well with `is`, `has`, `can`: `isVisible`, `hasPermission`.
- Names cannot start with a digit and cannot be keywords (wrap a keyword in back-ticks only for Java interop).

## Common mistakes
- **Using `var` by default.** Start with `val` and switch to `var` only when the value really changes.
- **Shadowing a parameter.** Some older tutorials write `fun test(x: Int) { var x = 3 }`. This creates a *new* local `x` that hides the parameter, and the compiler warns about it. Pick a different name.
- **Expecting `val` to make an object immutable.** `val list = mutableListOf(1)` cannot be reassigned, but `list.add(2)` still works. See [val vs var](assets/val_vs_var.md).

## Remember it
> **"Val is a Vault, var is Variable."** Lock the box by default; unlock it only when you must.

## Mind map
```text
Variables
├── Keywords
│   ├── val  → read-only reference (assign once)
│   ├── var  → mutable reference
│   └── const val → compile-time constant
├── Parts: keyword · name · : Type · = value
├── Scope
│   ├── local (function / block)
│   ├── property (class)
│   └── top-level (file / package)
└── Style: camelCase · CONSTANT_CASE · isX for Boolean
```

## Practice
1. Declare a constant for the maximum level (`10`) and a `var` for the current level that starts at `1`.
2. Write a `val greeting` that is `"Good morning"` before 12 and `"Hello"` otherwise, using an `if` expression.
3. Find the bug:
```kotlin
fun bonus(points: Int): Int {
    var points = points * 2
    return points
}
```

**Solution**
```kotlin
const val MAX_LEVEL = 10
var currentLevel = 1

val hour = 9
val greeting = if (hour < 12) "Good morning" else "Hello"

// 3: the local var shadows the parameter. Use a new name and a val.
fun bonus(points: Int): Int {
    val doubled = points * 2
    return doubled
}
```

## Connects to
- Next: [val vs var](assets/val_vs_var.md) → [Type inference](assets/type_inference.md)
- Later: [Null safety](assets/null_safety.md) adds the `?` to types.

## Reference
- Kotlin docs, *Basic syntax → Variables*: https://kotlinlang.org/docs/basic-syntax.html#variables
- Kotlin docs, *Properties*: https://kotlinlang.org/docs/properties.html
