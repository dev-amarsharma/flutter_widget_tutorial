# Operators

> **In one line:** operators are short symbols (`+`, `==`, `in`, `?:`…) that Kotlin translates into ordinary function calls — which is why you can also define them for your own types.

**Module 1 · Basics** · ⏱ 8 min

## Why it matters
Operators are everywhere: score maths, comparisons, ranges, null checks. Knowing the difference between `==` and `===`, or that `in` calls `contains()`, prevents subtle bugs.

## Arithmetic and assignment
```kotlin
var xp = 10
xp + 5    // 15      xp - 5  // 5
xp * 2    // 20      xp / 3  // 3 (Int division)
xp % 3    // 1       -xp     // -10
xp += 5   // xp = xp + 5
xp++      // increment after use
++xp      // increment before use
```

## Comparison and equality
| Operator | Meaning | Calls |
|---|---|---|
| `==` / `!=` | same **content** | `equals()` (null-safe) |
| `===` / `!==` | same **object** in memory | identity check |
| `<` `>` `<=` `>=` | ordering | `compareTo()` |

```kotlin
val a = Player("Kai"); val b = Player("Kai")   // data class
println(a == b)    // true  — equal content
println(a === b)   // false — two different objects
```

## Logical operators
```kotlin
val canStart = hasLives && !isPaused    // && and || short-circuit
val showHint = isNewUser || failedTwice
```
For `Int` bit operations Kotlin uses named infix functions: `and`, `or`, `xor`, `inv()`, `shl`, `shr`, `ushr`.
```kotlin
val flags = 0b0101 and 0b0100   // 4
```

## Range and membership
```kotlin
val level = 7
level in 1..10        // true  — calls (1..10).contains(level)
level !in 1..<5       // true  — ..< is the open-ended range (Kotlin 1.9+)
"kotlin" in listOf("kotlin", "java")   // true
```

## Null-safety operators
```kotlin
val name: String? = null
name?.length          // safe call → null
name ?: "Guest"       // Elvis → fallback
name!!                // not-null assertion → throws if null (avoid)
```
Full story in [Null safety](assets/null_safety.md).

## Type operators
```kotlin
if (item is String) println(item.length)   // is → type check + smart cast
val text = item as? String                 // as? → safe cast, null if wrong type
```
See [Type casting](assets/type_casting.md).

## Indexing and invoke
```kotlin
val list = listOf("a", "b")
list[0]           // list.get(0)
map["key"] = 1    // map.set("key", 1)
action()          // action.invoke()
```

## Operator overloading
Mark a function with `operator` and use the matching name:
```kotlin
data class Vec(val x: Int, val y: Int) {
    operator fun plus(other: Vec) = Vec(x + other.x, y + other.y)
    operator fun times(k: Int) = Vec(x * k, y * k)
}

val move = Vec(1, 2) + Vec(3, 4)   // Vec(4, 6)
val far = move * 3                 // Vec(12, 18)
```
| Expression | Function name |
|---|---|
| `a + b`, `a - b`, `a * b`, `a / b`, `a % b` | `plus`, `minus`, `times`, `div`, `rem` |
| `a..b`, `a..<b` | `rangeTo`, `rangeUntil` |
| `a in b` | `b.contains(a)` |
| `a[i]`, `a[i] = v` | `get`, `set` |
| `a()` | `invoke` |
| `a += b` | `plusAssign` (or `plus` + assign) |
| `a > b` | `compareTo` |

## Precedence (high → low, simplified)
`a++ a.b a?.b` → `-a !a ++a` → `* / %` → `+ -` → `..` `..<` → named infix (`shl`, `to`, …) → `?:` → `in is` → `< >` → `== !=` → `&&` → `||` → `=` `+=`

When in doubt, add parentheses.

## Common mistakes
- Using `===` to compare strings or numbers — use `==`.
- Expecting `&`/`|` for bits like Java — Kotlin uses `and`/`or`.
- Forgetting that `?:` has low precedence: `a ?: b + 1` means `a ?: (b + 1)`.
- Overloading operators with surprising meaning (`+` that deletes!). Keep the natural meaning.

## Remember it
> **"Double equals checks the Data, triple equals checks the Twin."** (`==` content, `===` same object.)

## Mind map
```text
Operators
├── Arithmetic: + - * / % · ++ -- · += -=
├── Compare: == (equals) · === (identity) · < > (compareTo)
├── Logic: && || ! · bits: and or xor shl shr
├── Ranges: .. · ..< · in · !in
├── Null: ?. · ?: · !!
├── Types: is · as · as?
├── Index & call: [] → get/set · () → invoke
└── Overloading: operator fun plus/times/get/contains…
```

## Practice
1. Write `operator fun minus` for `Vec`.
2. What prints?
```kotlin
val a: String? = null
println(a?.length ?: -1 + 2)
```

**Solution**
```kotlin
operator fun Vec.minus(o: Vec) = Vec(x - o.x, y - o.y)   // as an extension

// 2: ?: has lower precedence than +, so it is a?.length ?: (-1 + 2) → prints 1
```

## Connects to
- Previous: [Strings & templates](assets/strings_templates.md)
- Next: [Type casting](assets/type_casting.md)
- Related: [Ranges](assets/ranges.md), [Extensions](assets/extensions.md)

## Reference
- Kotlin docs, *Operator overloading*: https://kotlinlang.org/docs/operator-overloading.html
- Kotlin docs, *Equality*: https://kotlinlang.org/docs/equality.html
- Kotlin grammar, *Operator precedence*: https://kotlinlang.org/docs/reference/grammar.html#expressions
