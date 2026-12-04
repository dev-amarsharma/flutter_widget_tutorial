# Basic (Primitive) Types

> **In one line:** Kotlin has no separate "primitive" keywords — `Int`, `Double`, `Boolean`, `Char` are normal classes, and the compiler turns them into fast JVM primitives where it can.

**Module 1 · Basics** · ⏱ 8 min

## Why it matters
Picking the right number type avoids overflow and precision bugs (money, timers, IDs). Kotlin also never converts numbers silently, which surprises Java developers.

## The built-in types
| Group | Type | Size | Example |
|---|---|---|---|
| Integers | `Byte` | 8 bit | `val b: Byte = 1` |
| | `Short` | 16 bit | `val s: Short = 1` |
| | `Int` | 32 bit | `val i = 1` |
| | `Long` | 64 bit | `val l = 1L` |
| Unsigned | `UByte`, `UShort`, `UInt`, `ULong` | same | `val u = 1u` |
| Floating point | `Float` | 32 bit | `val f = 1.5f` |
| | `Double` | 64 bit | `val d = 1.5` |
| Logic | `Boolean` | – | `true`, `false` |
| Characters | `Char` | 16 bit | `'K'` |
| Text | `String` | – | `"Kotlin"` (see [Strings](assets/strings_templates.md)) |

Everything is an object, so you can call functions on numbers:
```kotlin
val n = 42
println(n.toString(2))   // "101010"
println(n.coerceIn(0, 10)) // 10
```

## No implicit widening
```kotlin
val i: Int = 10
// val l: Long = i          // ❌ Type mismatch
val l: Long = i.toLong()    // ✅ explicit conversion
val sum = i + 5L            // ✅ arithmetic operators are overloaded → Long
```
Conversion functions: `toByte()`, `toShort()`, `toInt()`, `toLong()`, `toFloat()`, `toDouble()`, and `digitToInt()` for `Char`.

## Integer division and overflow
```kotlin
println(7 / 2)            // 3   (Int division truncates)
println(7 / 2.0)          // 3.5
println(7 % 2)            // 1   (remainder)
println(Int.MAX_VALUE + 1) // -2147483648 — overflow wraps silently!
```
Use `Long` for timestamps and large counters, and `Math.addExact` when overflow must throw.

## Floating point is approximate
```kotlin
println(0.1 + 0.2)          // 0.30000000000000004
println(0.1 + 0.2 == 0.3)   // false
```
For money use `Long` cents or `java.math.BigDecimal`, never `Double`.

## Boxing and nullability
`Int` compiles to the JVM primitive `int`. `Int?` or `List<Int>` needs an object (`java.lang.Integer`). This matters for identity:
```kotlin
val a: Int = 10_000
val boxedA: Int? = a
val anotherBoxedA: Int? = a
println(boxedA == anotherBoxedA)   // true  (equal values)
println(boxedA === anotherBoxedA)  // false (different objects)
```
Rule: compare numbers with `==`, never `===`.

## Booleans and chars
```kotlin
val canPlay = hasLives && !isPaused || isDemo   // && || ! are lazy (short-circuit)
val c = 'A'
println(c.code)            // 65
println(c.lowercaseChar()) // 'a'
println('7'.digitToInt())  // 7
```

## Arrays of primitives
`IntArray`, `DoubleArray`, `BooleanArray`… avoid boxing; `Array<Int>` boxes every element.
```kotlin
val scores = IntArray(5)        // [0, 0, 0, 0, 0]
val squares = IntArray(5) { it * it }
```

## Common mistakes
- Expecting `Int` to become `Long` automatically.
- Using `Double` for money.
- Using `===` on numbers.
- Using `Array<Int>` in hot code instead of `IntArray`.

## Remember it
> **"Bytes Shrink, Ints Live, Longs Last"** — B·S·I·L for integer sizes, and **"Doubles Drift"** for floating point.

## Mind map
```text
Basic types
├── Integers: Byte · Short · Int · Long
│   └── unsigned: UByte · UShort · UInt · ULong
├── Floating: Float(f) · Double
├── Boolean: && || ! (short-circuit)
├── Char: code · digitToInt()
├── String → own lesson
├── Rules
│   ├── no implicit conversion → toLong(), toInt()
│   ├── Int / Int truncates
│   ├── overflow wraps
│   └── compare with ==, not ===
└── Arrays: IntArray (fast) vs Array<Int> (boxed)
```

## Practice
1. Convert seconds (`Int`) to milliseconds safely for a value like `3_000_000`.
2. Fix: `val average: Double = total / count` where both are `Int`.

**Solution**
```kotlin
val seconds = 3_000_000
val millis: Long = seconds.toLong() * 1000   // convert BEFORE multiplying

val total = 7; val count = 2
val average: Double = total.toDouble() / count   // 3.5
```

## Connects to
- Previous: [Type inference](assets/type_inference.md)
- Next: [Strings & templates](assets/strings_templates.md)
- Related: [Type casting](assets/type_casting.md), [Operators](assets/operators_kotlin.md)

## Reference
- Kotlin docs, *Numbers*: https://kotlinlang.org/docs/numbers.html
- Kotlin docs, *Unsigned integer types*: https://kotlinlang.org/docs/unsigned-integer-types.html
