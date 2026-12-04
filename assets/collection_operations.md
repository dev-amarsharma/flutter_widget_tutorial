# Collection Operations

> **In one line:** instead of writing loops, chain small functions — `filter`, `map`, `sortedBy`, `groupBy`, `fold` — each doing one step of a data pipeline.

**Module 5 · Collections** · ⏱ 12 min · New lesson · ⭐ Key lesson

## Why it matters
Turning raw data into UI data ("top 3 unfinished lessons by XP") is daily Android work. Pipelines say *what* you want; loops make readers work out *how*.

## The pipeline idea
```kotlin
data class Movie(val name: String, val genre: String, val views: Int, val rating: Double)

val movies = listOf(
    Movie("Ben Hur", "Historical", 1000, 8.2),
    Movie("Quo Vadis", "Historical", 1100, 7.8),
    Movie("Avengers", "SciFi", 2100, 7.5),
    Movie("Patton", "War", 1200, 7.8),
    Movie("Interstellar", "SciFi", 9100, 8.5),
)

val topGenres = movies
    .filter { it.rating > 8.0 }   // keep
    .map { it.genre }             // transform
    .toSortedSet()                // unique + sorted
// [Historical, SciFi]
```
Each step returns a **new** collection; the original is untouched.

## The essential toolbox
| Group | Functions |
|---|---|
| Filter | `filter`, `filterNot`, `filterIsInstance<T>()`, `filterNotNull()`, `take(n)`, `drop(n)`, `distinct()` |
| Transform | `map`, `mapIndexed`, `mapNotNull`, `flatMap`, `flatten()`, `zip`, `withIndex()` |
| Find | `first { }`, `firstOrNull { }`, `find { }`, `last { }`, `single { }` |
| Check | `any { }`, `all { }`, `none { }`, `count { }`, `contains` |
| Aggregate | `sum()`, `sumOf { }`, `average()`, `maxOf { }`, `minByOrNull { }` |
| Order | `sorted()`, `sortedBy { }`, `sortedByDescending { }`, `sortedWith(compareBy(…))`, `reversed()` |
| Group | `groupBy { }`, `partition { }`, `associateBy { }`, `chunked(n)`, `windowed(n)` |
| Fold | `fold(init) { acc, x -> }`, `reduce { acc, x -> }`, `runningFold` |
| Text | `joinToString(", ", prefix, postfix) { }` |

## Examples you'll reuse
```kotlin
val titles = movies.map { it.name }
val totalViews = movies.sumOf { it.views }                 // 14500
val best = movies.maxByOrNull { it.rating }?.name          // Interstellar
val byGenre = movies.groupBy { it.genre }                  // genre → List<Movie>
val (hits, flops) = movies.partition { it.views > 1500 }
val anyWar = movies.any { it.genre == "War" }              // true
val ratings = movies.mapNotNull { it.rating.takeIf { r -> r >= 8.0 } }
val pages = (1..10).chunked(4)                             // [[1..4],[5..8],[9,10]]
val csv = movies.joinToString { it.name }                  // "Ben Hur, Quo Vadis, …"
```

## `fold` vs `reduce`
```kotlin
val total = listOf(1, 2, 3, 4, 5).fold(0) { acc, n -> acc + n }      // 15
val product = listOf(1, 2, 3, 4, 5).reduce { acc, n -> acc * n }     // 120
emptyList<Int>().fold(0) { a, n -> a + n }    // 0
// emptyList<Int>().reduce { a, n -> a + n }  // ❌ throws on empty list
```
`fold` takes an explicit start value (and can change type); `reduce` starts with the first element and fails on empty lists. For simple sums, `sum()` / `sumOf { }` is clearest.

## Sequences: lazy pipelines
Lists run each step over the whole collection. A `Sequence` processes items one by one and stops early:
```kotlin
val firstThree = (1..1_000_000).asSequence()
    .map { it * it }
    .filter { it % 3 == 0 }
    .take(3)
    .toList()          // [9, 36, 81] — only a handful of items computed
```
Use sequences for big data or long chains with `take`/`first`; for small lists, plain collection functions are faster.

## Closures inside pipelines
Lambdas can read outer variables, but avoid mutating them — that hides the data flow:
```kotlin
// Works but not idiomatic
var sum = 0
listOf(1, 2, 3).filter { it > 0 }.forEach { sum += it }
// Idiomatic
val sum2 = listOf(1, 2, 3).filter { it > 0 }.sum()
```

## Common mistakes
- `filter { }.first()` → use `first { }` (one step, clearer).
- `map { }.filterNotNull()` → `mapNotNull { }`.
- `sortedBy { }.reversed()` → `sortedByDescending { }`.
- `reduce` on a list that might be empty.
- Huge chains in one expression — name intermediate results.

## Remember it
> **"Filter the crowd, Map the faces, Fold them into one."**

## Mind map
```text
Collection operations
├── Filter: filter · filterNot · distinct · take/drop
├── Transform: map · mapNotNull · flatMap · zip
├── Find: first{} · firstOrNull{} · find{}
├── Check: any · all · none · count
├── Aggregate: sumOf · average · maxByOrNull
├── Order: sortedBy · sortedWith(compareBy)
├── Group: groupBy · partition · associateBy · chunked
├── Combine: fold(init) · reduce (non-empty!)
├── Output: joinToString
└── Lazy: asSequence() for big / early-exit chains
```

## Practice
Given `data class Lesson(val title: String, val minutes: Int, val done: Boolean)`:
1. Titles of unfinished lessons, shortest first.
2. Total minutes of finished lessons.
3. A map `done → count`.

**Solution**
```kotlin
val todo = lessons.filterNot { it.done }.sortedBy { it.minutes }.map { it.title }

val doneMinutes = lessons.filter { it.done }.sumOf { it.minutes }

val counts = lessons.groupingBy { it.done }.eachCount()
```

## Connects to
- Previous: [Maps](assets/collections_map.md)
- Next: [Classes & constructors](assets/classes_constructors.md)
- Related: [Lambdas](assets/lambdas.md), [Flow operators](assets/flow_operators.md) (same ideas over time)

## Reference
- Kotlin docs, *Collection operations overview*: https://kotlinlang.org/docs/collection-operations.html
- Kotlin docs, *Sequences*: https://kotlinlang.org/docs/sequences.html
