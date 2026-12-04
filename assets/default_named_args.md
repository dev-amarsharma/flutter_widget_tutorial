# Default & Named Arguments

> **In one line:** give parameters default values so callers can skip them, and name arguments at the call site so the call reads like a sentence.

**Module 4 · Functions** · ⏱ 6 min

## Why it matters
Default and named arguments replace the "telescoping overloads" and Builder pattern common in Java. Every Jetpack Compose function relies on them: `Text(text = "Hi", fontSize = 18.sp)`.

## Default values
```kotlin
fun startQuiz(
    topic: String,
    questions: Int = 10,
    timed: Boolean = true,
    difficulty: String = "normal",
) {
    println("$topic: $questions questions, timed=$timed, $difficulty")
}

startQuiz("Kotlin")                       // 10, true, normal
startQuiz("Kotlin", 5)                    // 5, true, normal
```
A default can use earlier parameters: `fun range(from: Int, to: Int = from + 10)`.

## Named arguments
```kotlin
startQuiz("Kotlin", difficulty = "hard")  // skip the middle ones
startQuiz(topic = "Compose", timed = false, questions = 3)  // any order
```
Rules:
- Positional arguments first, then named ones (mixing is allowed when positions still match).
- Names are especially valuable for `Boolean` and number parameters: `setVisible(true)` vs `setVisible(animated = true)`.

## Trailing commas
Allowed in parameter and argument lists — they make diffs cleaner:
```kotlin
startQuiz(
    topic = "Flow",
    questions = 8,
)
```

## Compose uses this everywhere
```kotlin
@Composable
fun XpBadge(
    xp: Int,
    modifier: Modifier = Modifier,          // convention: first optional parameter
    color: Color = MaterialTheme.colorScheme.primary,
) { /* … */ }

XpBadge(xp = 120)
XpBadge(xp = 120, color = Color.Yellow)
```

## Java interop: `@JvmOverloads`
Java has no default arguments. To let Java callers skip parameters, generate overloads:
```kotlin
class ScoreView @JvmOverloads constructor(
    context: Context,
    attrs: AttributeSet? = null,
    defStyle: Int = 0,
) : View(context, attrs, defStyle)
```

## Defaults vs overloads
| | Overloads | Defaults |
|---|---|---|
| Code to write | one function per combination | one function |
| Call clarity | positional only | named args |
| Risk | ambiguous calls | very low |

Older tutorials sometimes declare **both** — `fun hof(msg, lf, m = "ok")` and `fun hof(msg, lf)`. A call with two arguments compiles, because Kotlin prefers the overload that needs no default values, but the second body is then only reachable by passing `m`. That hidden rule confuses readers — pick one approach.

## Common mistakes
- Putting a required parameter after defaulted ones and then calling positionally — use names.
- Changing the order of parameters in a public function — positional callers silently change meaning.
- Long Boolean parameter lists without names: `show(true, false, true)`.

## Remember it
> **"Defaults decide, names narrate."**

## Mind map
```text
Default & named arguments
├── Default: param: Type = value
│   └── may use earlier params
├── Named: f(name = value)
│   ├── any order
│   └── skip middle defaults
├── Trailing commas
├── Compose: modifier: Modifier = Modifier
├── Java: @JvmOverloads
└── Replace overloads (avoid ambiguity)
```

## Practice
1. Write `fun notify(title: String, body: String = "", silent: Boolean = false)` and call it with only a title and `silent = true`.
2. Which `send` runs, and why is this design a problem?
```kotlin
fun send(to: String, cc: String = "") {}
fun send(to: String) {}
send("me")
```

**Solution**
```kotlin
fun notify(title: String, body: String = "", silent: Boolean = false) { }
notify("Level up!", silent = true)

// 2: send(to: String) runs — Kotlin prefers the overload that needs no defaults.
// Readers cannot easily tell which body runs, so remove the second overload.
```

## Connects to
- Previous: [Functions](assets/functions_kotlin.md)
- Next: [Lambdas](assets/lambdas.md)
- Related: [Data classes](assets/data_classes.md) (`copy` uses named args)

## Reference
- Kotlin docs, *Functions → Default arguments*: https://kotlinlang.org/docs/functions.html#default-arguments
- Kotlin docs, *Named arguments*: https://kotlinlang.org/docs/functions.html#named-arguments
