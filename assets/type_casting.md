# Type Checks & Casting

> **In one line:** check a type with `is`, and Kotlin **smart-casts** it for you; when you must cast by hand, prefer the safe `as?` over the throwing `as`.

**Module 1 · Basics** · ⏱ 8 min

## Why it matters
Data from APIs, intents and sealed results often arrives as a general type (`Any`, `Result`, `UiState`). Safe checks let you use the specific type without crashes.

## `is` and smart casts
```kotlin
fun describe(x: Any): String {
    if (x is String) {
        return "Text of length ${x.length}"   // x is smart-cast to String
    }
    if (x !is Int) return "Something else"
    return "Number doubled: ${x * 2}"         // here x is Int
}
```
Smart casts also work with `&&`, `||` and `when`:
```kotlin
if (x is String && x.isNotEmpty()) println(x.uppercase())

when (x) {
    is Int -> println(x + 1)
    is List<*> -> println(x.size)
    else -> println("unknown")
}
```

### When smart casts do **not** work
The compiler must be sure the value cannot change between the check and the use:
- ✅ local `val`, local `var` not captured by a lambda that modifies it
- ✅ `val` property without a custom getter, in the same module
- ❌ `var` properties (another thread could change them)
- ❌ `open` properties or ones with custom getters

Fix: copy it to a local `val` first.
```kotlin
class Screen { var state: Any = "Loading" }

fun render(screen: Screen) {
    val s = screen.state      // local snapshot
    if (s is String) println(s.length)
}
```

## Unsafe cast: `as`
```kotlin
val any: Any = "Hello"
val text = any as String    // OK
val num = any as Int        // ❌ ClassCastException at runtime
```

## Safe cast: `as?`
Returns `null` instead of throwing — combine it with Elvis:
```kotlin
val count = (any as? Int) ?: 0
val args: Map<String, Any?> = mapOf("title" to 42)
val title = args["title"] as? String ?: "Untitled"   // "Untitled" — 42 is not a String
```

## Number conversion is **not** casting
```kotlin
val i = 5
// val d = i as Double   // ❌ ClassCastException — an Int is not a Double
val d = i.toDouble()     // ✅ conversion
```

## Generics and type erasure
On the JVM, generic types are erased at runtime, so you cannot check `is List<String>`:
```kotlin
fun check(x: Any) {
    // if (x is List<String>)   // ❌ cannot check erased type
    if (x is List<*>) println("Some list of ${x.size}")
}
```
`inline` functions with `reified` type parameters keep the type — see [Inline functions](assets/inline_functions.md).

## Getting the class at runtime
```kotlin
val z = 10
println(z::class.simpleName)       // "Int"
println(z::class.qualifiedName)    // "kotlin.Int"
println(z is Int)                  // true — but this check is pointless:
                                   // z is already declared Int (IDE warns)
```

## Common mistakes
- Writing `if (z is Int)` when `z` is already an `Int` — some older tutorials show this as a "smart cast" demo; it is just always `true`.
- Using `as` on data you do not control — use `as?` + a fallback.
- Casting `Int` to `Long`/`Double` — use `toLong()` / `toDouble()`.
- Expecting smart casts on mutable properties.

## Remember it
> **"`is` asks, `as` insists, `as?` asks politely."**

## Mind map
```text
Type checks & casting
├── is / !is → check + smart cast
│   ├── works in if, &&, ||, when
│   └── needs a stable value (local val)
├── as → unsafe, throws ClassCastException
├── as? → safe, returns null → combine with ?:
├── Conversions ≠ casts → toInt(), toDouble()
├── Erasure: is List<*> only (reified fixes)
└── Runtime class: x::class.simpleName
```

## Practice
Write `fun lengthOf(x: Any?): Int` that returns: the length for a `String`, the size for a `List<*>`, `0` for `null`, and `-1` for anything else.

**Solution**
```kotlin
fun lengthOf(x: Any?): Int = when (x) {
    null -> 0
    is String -> x.length
    is List<*> -> x.size
    else -> -1
}
```

## Connects to
- Previous: [Operators](assets/operators_kotlin.md)
- Next: [if & when](assets/if_when.md)
- Related: [Sealed classes](assets/sealed_classes.md) (exhaustive `when` with `is`), [Generics](assets/generics_kotlin.md)

## Reference
- Kotlin docs, *Type checks and casts*: https://kotlinlang.org/docs/typecasts.html
