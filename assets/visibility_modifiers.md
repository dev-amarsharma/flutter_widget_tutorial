# Visibility Modifiers

> **In one line:** `public` (default), `internal`, `protected` and `private` decide who can see a declaration — use the smallest visibility that works.

**Module 6 · Classes & objects** · ⏱ 6 min · New lesson

## Why it matters
Hiding details lets you change them later without breaking other code. In multi-module Android apps, `internal` keeps a feature's implementation private to its module.

## The four modifiers
| Modifier | Top-level declaration (in a file) | Class member |
|---|---|---|
| `public` *(default)* | visible everywhere | visible to anyone who sees the class |
| `internal` | visible inside the same **module** | same module |
| `protected` | — not allowed | this class **and subclasses** |
| `private` | visible inside the same **file** | inside this class only |

A **module** is a set of files compiled together: a Gradle module (`:app`, `:feature:quiz`), a Maven project, etc.

```kotlin
// File: QuizEngine.kt  in module :feature:quiz
private const val MAX_TIME = 30          // only this file

internal class QuestionShuffler          // whole :feature:quiz module

class QuizEngine {                        // public
    private var current = 0               // only inside QuizEngine
    protected open fun onFinish() {}      // ❌ class must be open for this to be useful
    internal fun debugState() = "q=$current"
    fun next() { current++ }
}
```

## Clarifying a common misunderstanding
An older cookbook says *"modifiers are on class, not allowed on variables in functions"*. More precisely: **local** declarations (inside a function body) cannot have visibility modifiers because they are already visible only in that block. Top-level declarations, classes and members **can** have them.

## `protected` details
```kotlin
open class BaseScreen {
    protected val tag = "Screen"
    protected open fun log(msg: String) = println("[$tag] $msg")
}

class HomeScreen : BaseScreen() {
    override fun log(msg: String) = super.log("Home: $msg")   // still protected
}
```
Kotlin's `protected` does **not** include the same package (unlike Java).

## Private setters and backing properties
```kotlin
class QuizViewModel : ViewModel() {
    private val _score = MutableStateFlow(0)      // writable, hidden
    val score: StateFlow<Int> = _score.asStateFlow() // read-only, public

    var attempts = 0
        private set                               // public read, private write
}
```
Kotlin 2.4 also made **explicit backing fields** stable, a shorter way to write the same pattern:
```kotlin
val score: StateFlow<Int>
    field = MutableStateFlow(0)          // inside the class, `score` is the MutableStateFlow

fun add() { score.value += 1 }           // allowed in the class; outsiders see StateFlow
```

## Constructors
```kotlin
class Session private constructor(val id: String) {
    companion object { fun start() = Session(java.util.UUID.randomUUID().toString()) }
}
```

## Overriding rules
An override keeps the parent's visibility unless you widen it; you can never make it narrower.

## Common mistakes
- Leaving everything `public` — your API grows by accident.
- Using `protected` in final classes (it behaves like private; the IDE warns).
- Exposing `MutableStateFlow` / `MutableList` publicly.
- Expecting `internal` to hide code from other files in the same module — it does not; use `private`.

## Remember it
> **"Private = Pocket, Protected = Parents and kids, Internal = Inside the module, Public = Planet."**

## Mind map
```text
Visibility
├── public (default) → everyone
├── internal → same module (Gradle module)
├── protected → class + subclasses (members only, no package access)
├── private → file (top-level) · class (member)
├── Local declarations → no modifiers needed
├── Patterns
│   ├── private _state + public read-only state
│   ├── var x … private set
│   └── explicit backing field (2.4+)
└── private constructor + factory
```

## Practice
1. Make a `Wallet` class whose `coins` anyone can read but only `earn(n)` can change.
2. Which modifier would you give a helper function used only in one file?

**Solution**
```kotlin
class Wallet {
    var coins = 0
        private set
    fun earn(n: Int) { require(n > 0); coins += n }
}
// 2: private (top-level private = file-private)
```

## Connects to
- Previous: [Inheritance & interfaces](assets/inheritance_interfaces.md)
- Next: [Data classes](assets/data_classes.md)
- Related: [Modularization](assets/modularization.md), [ViewModel basics](assets/viewmodel_basics.md)

## Reference
- Kotlin docs, *Visibility modifiers*: https://kotlinlang.org/docs/visibility-modifiers.html
- Kotlin docs, *Properties → Explicit backing fields*: https://kotlinlang.org/docs/properties.html
