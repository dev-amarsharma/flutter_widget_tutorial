# Functions

> **In one line:** a function is a named, reusable block declared with `fun name(params): ReturnType`; in Kotlin it can live at top level, inside a class, or even inside another function.

**Module 4 · Functions** · ⏱ 10 min

## Why it matters
Functions are how you name ideas: `calculateXp()`, `showLevelUp()`. Small, well-named functions make code testable and readable — and Compose UIs are literally built from functions.

## Anatomy
```kotlin
fun xpFor(correct: Int, streak: Int): Int {
//  name   parameters (name: Type)   return type
    val base = correct * 10
    return base + streak * 2
}

val xp = xpFor(correct = 4, streak = 3)   // 46
```
- Parameters are read-only (`val`); you cannot reassign them.
- Parameter types are always required; return type is required for block bodies (except `Unit`).

## Single-expression functions
When the body is one expression, drop the braces and `return`:
```kotlin
fun xpFor(correct: Int, streak: Int) = correct * 10 + streak * 2
fun isPassing(score: Int) = score >= 50
fun medal(rank: Int) = when (rank) { 1 -> "Gold"; 2 -> "Silver"; else -> "None" }
```
Public API tip: keep the explicit return type (`: Int`) so the signature does not change by accident.

## `Unit` — no useful result
```kotlin
fun log(message: String) {        // same as : Unit
    println("[LOG] $message")
}
```

## Where functions live
```kotlin
// Top-level: no class needed (unlike Java)
fun formatXp(xp: Int) = "$xp XP"

class Player(val name: String) {
    // Member function
    fun greet() = "Hi, I'm $name"
}

fun validate(email: String): Boolean {
    // Local function — only visible inside validate
    fun hasAt() = '@' in email
    return email.isNotBlank() && hasAt()
}
```

## Overloading
Same name, different parameter lists:
```kotlin
fun show(message: String) = println(message)
fun show(code: Int) = println("Error $code")
```
Often [default arguments](assets/default_named_args.md) replace overloads entirely.

## Variable number of arguments: `vararg`
```kotlin
fun total(vararg points: Int): Int = points.sum()

total(1, 2, 3)                 // 6
val bonus = intArrayOf(5, 5)
total(10, *bonus)              // 20 — spread operator *
```

## Infix functions
Single-parameter member or extension functions marked `infix` can be called without dots and parentheses:
```kotlin
infix fun Int.pointsFor(task: String) = "$this points for $task"
val text = 10 pointsFor "quiz"      // same as 10.pointsFor("quiz")
val pair = "Kai" to 120             // `to` is an infix function that creates a Pair
```

## Returning several values
Return a `Pair` / `Triple`, or better a small data class:
```kotlin
data class Result(val xp: Int, val levelUp: Boolean)
fun finishQuiz(correct: Int) = Result(xp = correct * 10, levelUp = correct >= 8)

val (xp, levelUp) = finishQuiz(9)   // destructuring
```

## `Nothing` for functions that never return
```kotlin
fun fail(reason: String): Nothing = throw IllegalStateException(reason)
```

## Tail recursion
`tailrec` turns a recursive call in tail position into a loop (no stack overflow):
```kotlin
tailrec fun gcd(a: Int, b: Int): Int = if (b == 0) a else gcd(b, a % b)
```

## Common mistakes
- One function doing five jobs. Aim for one job per function; name it with a verb.
- Forgetting the `=` vs `{}` difference: `fun f() = { 1 }` returns a **lambda**, not `1`.
- Too many parameters (5+) — group them into a data class.
- Overloads that differ only by a defaulted parameter. An older tutorial declares `hof(msg, lf, m = "ok")` **and** `hof(msg, lf)`. It compiles — Kotlin silently picks the overload that needs no defaults — but readers cannot tell which body runs. Keep just one function with a default.

## Remember it
> **"fun name(what it needs): what it gives"** — read every signature like a sentence.

## Mind map
```text
Functions
├── fun name(p: Type): Return { }
│   └── single expression: = expr
├── Unit (nothing useful) · Nothing (never returns)
├── Where: top-level · member · local
├── Parameters
│   ├── defaults & named → own lesson
│   ├── vararg + spread *
│   └── read-only (val)
├── Special: infix · operator · tailrec · inline
├── Overloading (prefer defaults)
└── Return many → data class / Pair
```

## Practice
1. Write a single-expression function `stars(score: Int): String` that returns `"★★★"` for ≥ 90, `"★★"` for ≥ 60, otherwise `"★"`.
2. Write `average(vararg values: Double)` returning `0.0` when empty.

**Solution**
```kotlin
fun stars(score: Int): String = when {
    score >= 90 -> "★★★"
    score >= 60 -> "★★"
    else -> "★"
}

fun average(vararg values: Double): Double =
    if (values.isEmpty()) 0.0 else values.average()
```

## Connects to
- Previous: [lateinit & lazy](assets/lateinit_lazy.md)
- Next: [Default & named arguments](assets/default_named_args.md)
- Related: [Lambdas](assets/lambdas.md), [Extensions](assets/extensions.md)

## Reference
- Kotlin docs, *Functions*: https://kotlinlang.org/docs/functions.html
