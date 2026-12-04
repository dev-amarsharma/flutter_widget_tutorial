# if & when

> **In one line:** in Kotlin `if` and `when` are **expressions** — they produce a value — and `when` replaces both `switch` and long `if-else` chains.

**Module 2 · Control flow** · ⏱ 10 min

## Why it matters
UI code is full of decisions: which screen to show, which colour a score gets, what to do with each result type. Expression-style branching keeps that logic short and makes the compiler check that you handled every case.

## `if` as a statement and as an expression
```kotlin
if (lives == 0) {
    showGameOver()
} else if (lives == 1) {
    showWarning()
} else {
    continueGame()
}

// As an expression — there is no ternary operator ?: in Kotlin, this replaces it
val label = if (score >= 50) "Pass" else "Try again"
```
When used as an expression, `if` **must** have an `else`. In a block, the last expression is the value:
```kotlin
val bonus = if (streak > 3) {
    println("Streak!")
    50          // value of the block
} else 0
```

## `when` with a subject
```kotlin
val medal = when (rank) {
    1 -> "Gold"
    2 -> "Silver"
    3 -> "Bronze"
    in 4..10 -> "Top 10"
    else -> "Keep going"
}
```
Branch conditions can be:
- constants, several at once: `0, 1 -> "low"`
- ranges / collections: `in 1..10`, `!in validCodes`
- types: `is String -> x.length` (smart cast)
- any expression: `computeLimit() -> ...`

## `when` without a subject
A cleaner `if-else-if` chain — each branch is a Boolean:
```kotlin
val feedback = when {
    score == 100 -> "Perfect!"
    score >= 80 -> "Great"
    score >= 50 -> "Good"
    else -> "Practice more"
}
```

## Exhaustiveness
When `when` is used as an expression, every possibility must be covered. With **enums**, **sealed** types and `Boolean`, the compiler can check that without an `else`:
```kotlin
sealed interface UiState
data object Loading : UiState
data class Success(val items: List<String>) : UiState
data class Error(val message: String) : UiState

fun render(state: UiState): String = when (state) {
    Loading -> "Loading…"
    is Success -> "${state.items.size} items"
    is Error -> "Error: ${state.message}"
}   // no else needed — add a new state and the compiler shows you every place to update
```

## Guard conditions (Kotlin 2.2+, stable)
Add an extra `if` to a branch of a `when` with a subject:
```kotlin
fun render(state: UiState): String = when (state) {
    Loading -> "Loading…"
    is Success if state.items.isEmpty() -> "Nothing here yet"
    is Success -> "${state.items.size} items"
    is Error -> "Error: ${state.message}"
}
```

## Capturing the subject
```kotlin
when (val response = api.fetch()) {
    is Success -> show(response.data)
    is Error -> log(response.message)
}   // response is only visible inside the when
```

## Order matters
`when` checks branches **top to bottom and stops at the first match**. A classic bug from older tutorials:
```kotlin
when (name) {          // name: String
    is String -> println("a string")   // always matches first...
    "Josh" -> println("Hello Josh")    // ...so this is unreachable
    else -> println("Hi")
}
```
Put the most specific branches first.

## Common mistakes
- Forgetting `else` in an `if` expression.
- Adding `else` to a `when` over a sealed type — it hides new cases from the compiler. Prefer listing every case.
- Long `if-else-if` chains where a subject-less `when` reads better.
- Comparing strings with `compareTo(...) == 0` — just use `==` or `when (name) { "Josh" -> … }`.

## Remember it
> **"`if` for two roads, `when` for a roundabout."** And both hand you back a value.

## Mind map
```text
if & when
├── if
│   ├── statement or expression (needs else)
│   └── last line of block = value
├── when (subject)
│   ├── constants · a, b · in range · is Type
│   ├── guard: is X if cond  (2.2+)
│   └── when (val x = f()) capture
├── when { } (no subject) → if-else chain
├── Exhaustive: enum · sealed · Boolean
└── First match wins → specific first
```

## Practice
1. Convert to a `when` expression:
```kotlin
var grade = ""
if (marks >= 90) grade = "A" else if (marks >= 75) grade = "B" else grade = "C"
```
2. Write `fun describe(x: Any): String` returning `"empty"` for an empty string, `"text"` for other strings, `"number"` for `Int`, `"other"` otherwise.

**Solution**
```kotlin
val grade = when {
    marks >= 90 -> "A"
    marks >= 75 -> "B"
    else -> "C"
}

fun describe(x: Any): String = when (x) {
    is String if x.isEmpty() -> "empty"
    is String -> "text"
    is Int -> "number"
    else -> "other"
}
```

## Connects to
- Previous: [Type casting](assets/type_casting.md)
- Next: [Loops](assets/loops_kotlin.md)
- Related: [Sealed classes](assets/sealed_classes.md), [Enums](assets/enums_kotlin.md)

## Reference
- Kotlin docs, *Conditions and loops*: https://kotlinlang.org/docs/control-flow.html
