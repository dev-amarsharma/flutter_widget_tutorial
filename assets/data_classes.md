# Data Classes

> **In one line:** add `data` to a class whose job is to hold values, and Kotlin generates `equals`, `hashCode`, `toString`, `copy` and destructuring for you.

**Module 6 · Classes & objects** · ⏱ 10 min · ⭐ Key lesson

## Why it matters
API responses, database rows and UI state are all "bags of values". Data classes make them one-liners and give them **value equality**, which Compose and `StateFlow` use to decide whether anything changed.

## Declaring one
```kotlin
data class Lesson(
    val id: String,
    val title: String,
    val minutes: Int = 10,
    val done: Boolean = false,
)
```
Requirements: at least one parameter in the primary constructor, all of them `val`/`var`; a data class cannot be `abstract`, `open`, `sealed` or `inner`.

## What you get for free
```kotlin
val a = Lesson("k1", "Variables")
val b = Lesson("k1", "Variables")

println(a)            // Lesson(id=k1, title=Variables, minutes=10, done=false)
println(a == b)       // true  — compares property values
println(a === b)      // false — still two objects
println(setOf(a, b).size)   // 1 — consistent hashCode
```
Only properties **in the primary constructor** take part in these functions; properties declared in the body are ignored.

## `copy` — change one thing, keep the rest
```kotlin
val finished = a.copy(done = true)      // a is unchanged
```
This is the standard way to update immutable UI state:
```kotlin
_uiState.update { it.copy(isLoading = false, lessons = result) }
```

## Destructuring
Data classes generate `component1()`, `component2()`… in declaration order:
```kotlin
val (id, title) = a                      // position-based
for ((key, lesson) in lessonsById) { /* Map.Entry destructuring */ }
```

### Name-based destructuring (Kotlin 2.5)
Position-based destructuring silently breaks if someone reorders the properties. Kotlin 2.5 makes a **name-based** form stable, written with `val` inside the parentheses:
```kotlin
(val title, val minutes) = lesson               // matches by property name
(val name = title, val time = minutes) = lesson // rename while destructuring
[val first, val second] = lesson                // explicit position-based form
```
The classic `val (a, b) = x` still works and stays position-based by default.

## `val` vs `var` in data classes
Prefer `val`. Mutable data classes used as map keys or in sets can "disappear" when a property changes, because the hash changes. Older examples like `data class Pers(var name: String, var age: Int)` that mutate `age` with `apply { age += 1 }` work, but immutable data + `copy()` is safer.

## Data objects
For singletons in sealed hierarchies, use `data object` to get a readable `toString`:
```kotlin
sealed interface UiEvent {
    data object Refresh : UiEvent                 // prints "Refresh"
    data class Open(val id: String) : UiEvent
}
```

## Validation
```kotlin
data class Email(val value: String) {
    init { require("@" in value) { "Invalid email: $value" } }
}
```

## Arrays inside data classes
`equals` uses `Array.equals` (identity), so two data classes with equal arrays are **not** equal. Use `List` instead.

## Common mistakes
- Putting important state in the class body — it is ignored by `equals`/`copy`.
- Using `var` properties and mutating shared instances.
- Relying on positional destructuring of classes whose properties may be reordered.
- Making a data class for something with behaviour and identity (a `ViewModel`, a `Repository`).

## Remember it
> **"Data classes are Labels on a box: Equal if the contents match, Copy to change one label."**

## Mind map
```text
Data classes
├── data class X(val a: A, val b: B)
├── Generated: equals · hashCode · toString · copy · componentN
│   └── only primary-constructor properties count
├── copy(changes) → immutable updates (UI state)
├── Destructuring
│   ├── val (a, b) = x  (positional)
│   └── (val a, val b) = x  (by name, 2.5)
├── data object for singletons
├── Prefer val · use List not Array
└── Not for classes with identity/behaviour
```

## Practice
1. Create `data class Score(val player: String, val points: Int)`. Make a copy with 10 more points.
2. Will `Score("A", 1) == Score("A", 1)` be `true`? And for a normal class?
3. Use `groupBy` on a list of scores to get player → total points.

**Solution**
```kotlin
val s = Score("Kai", 40)
val boosted = s.copy(points = s.points + 10)

// 2: true for a data class; false for a regular class (identity equality)

val totals = scores.groupBy { it.player }.mapValues { (_, list) -> list.sumOf { it.points } }
```

## Connects to
- Previous: [Visibility modifiers](assets/visibility_modifiers.md)
- Next: [Enums](assets/enums_kotlin.md)
- Related: [Sealed classes](assets/sealed_classes.md), [StateFlow](assets/stateflow.md)

## Reference
- Kotlin docs, *Data classes*: https://kotlinlang.org/docs/data-classes.html
- Kotlin docs, *Destructuring declarations*: https://kotlinlang.org/docs/destructuring-declarations.html
