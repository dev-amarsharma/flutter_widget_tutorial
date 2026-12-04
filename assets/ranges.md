# Ranges & Progressions

> **In one line:** a range is a pair of bounds (`1..10`) you can loop over, test with `in`, or step through; a progression adds a direction and a step.

**Module 2 · Control flow** · ⏱ 6 min

## Why it matters
Ranges make bounds checks and counting loops readable: `if (age in 13..19)` says exactly what it means. They also back `when` branches, slicing and validation.

## Creating ranges
| Code | Contains | Notes |
|---|---|---|
| `1..5` | 1, 2, 3, 4, 5 | closed (inclusive) — `rangeTo` |
| `1..<5` | 1, 2, 3, 4 | open-ended — `rangeUntil` (Kotlin 1.9+) |
| `1 until 5` | 1, 2, 3, 4 | older spelling of `..<` |
| `5 downTo 1` | 5, 4, 3, 2, 1 | descending progression |
| `1..10 step 3` | 1, 4, 7, 10 | progression with a step |
| `'a'..'e'` | a…e | `CharRange` |
| `1.0..2.0` | any Double between | only for `in` checks, not iteration |

## Membership checks
```kotlin
val age = 15
if (age in 13..19) println("Teen")
if (age !in 0..120) println("Invalid")

val grade = when (score) {
    in 90..100 -> "A"
    in 75..<90 -> "B"
    else -> "C"
}
```

## Iterating
```kotlin
for (level in 1..3) println("Level $level")
for (i in 10 downTo 0 step 5) print("$i ")   // 10 5 0
('a'..'e').forEach { print(it) }            // abcde
```

## Useful properties and functions
```kotlin
val r = 1..10
r.first         // 1
r.last          // 10
r.count()       // 10
r.reversed()    // 10 downTo 1
r.sum()         // 55
(1..10 step 3).last   // 10
(1..9 step 3).toList() // [1, 4, 7]
(5..1).isEmpty()       // true — an empty range, not a countdown
```

## Ranges with lists and strings
```kotlin
val list = listOf("a", "b", "c", "d")
list.indices                // 0..3
list.slice(1..2)            // [b, c]
list.slice(1..<2)           // [b]
"Kotlin".substring(0..<3)   // "Kot"
```

## Clamping values
```kotlin
val volume = input.coerceIn(0, 100)   // keep a value inside a range
val safe = input.coerceIn(0..100)
```

## Your own types
Any type `T` that implements `Comparable<T>` can form a range (for `in` checks):
```kotlin
data class Version(val major: Int, val minor: Int) : Comparable<Version> {
    override fun compareTo(other: Version) =
        compareValuesBy(this, other, { it.major }, { it.minor })
}

val supported = Version(2, 0)..Version(2, 5)
println(Version(2, 3) in supported)   // true
```

## Common mistakes
- `5..1` is **empty**. Use `5 downTo 1`.
- `0..list.size` goes one past the end. Use `list.indices` or `0..<list.size`.
- `step` must be positive — direction comes from `downTo`.
- Older tutorials write `if (i in 5..8 step 2)`: that checks membership in the *progression* 5, 7, so 6 is **not** in it. Be clear whether you want a range or a progression.

## Remember it
> **"Two dots hug both ends, dot-dot-less lets go of the last."** (`..` vs `..<`)

## Mind map
```text
Ranges
├── Build: a..b · a..<b · a until b · b downTo a · step n
├── Types: IntRange · LongRange · CharRange · Comparable ranges
├── Use
│   ├── for (i in range)
│   ├── x in range / !in
│   ├── when branches
│   └── slice · substring · indices
├── Helpers: first · last · reversed() · count() · coerceIn
└── Traps: 5..1 empty · 0..size off-by-one
```

## Practice
1. Print all even numbers from 20 down to 10.
2. Write `fun isValidPin(pin: Int) = ...` that accepts 4-digit numbers only.
3. Clamp a player's health to 0–100.

**Solution**
```kotlin
for (n in 20 downTo 10 step 2) print("$n ")

fun isValidPin(pin: Int) = pin in 1000..9999

val health = rawHealth.coerceIn(0, 100)
```

## Connects to
- Previous: [Loops](assets/loops_kotlin.md)
- Next: [Null safety](assets/null_safety.md)
- Related: [Operators](assets/operators_kotlin.md) (`rangeTo`, `contains`), [Lists](assets/collections_list.md)

## Reference
- Kotlin docs, *Ranges and progressions*: https://kotlinlang.org/docs/ranges.html
