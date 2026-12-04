# Lists (and Arrays)

> **In one line:** a `List` is an ordered collection that allows duplicates; Kotlin splits it into **read-only** `List` and **mutable** `MutableList`, and keeps fixed-size `Array`s for special cases.

**Module 5 · Collections** · ⏱ 10 min

## Why it matters
Lessons, quiz questions, chat messages — most screens show a list. Using read-only lists by default makes state predictable, which is exactly what `LazyColumn` and `StateFlow` need.

## Read-only vs mutable
```kotlin
val lessons: List<String> = listOf("Variables", "Strings", "Loops")
// lessons.add("Ranges")         // ❌ List has no add()

val queue: MutableList<String> = mutableListOf("Q1", "Q2")
queue.add("Q3")
queue.removeAt(0)
queue[0] = "Q2b"
```
"Read-only" means *this reference* cannot change the list — not that the list is deeply immutable. Expose `List`, keep `MutableList` private.

## Creating lists
```kotlin
val empty = emptyList<Int>()
val numbers = listOf(1, 2, 3)
val squares = List(5) { it * it }            // [0, 1, 4, 9, 16]
val built = buildList {
    add("intro")
    addAll(listOf("a", "b"))
}
val noNulls = listOfNotNull("a", null, "b")  // [a, b]
```

## Reading
```kotlin
val l = listOf("a", "b", "c", "d")
l[0]; l.first(); l.last()         // a  a  d
l.getOrNull(10)                   // null (no exception)
l.size; l.isEmpty(); l.indices    // 4  false  0..3
"b" in l; l.indexOf("c")          // true  2
l.subList(1, 3)                   // [b, c]
l.slice(1..2)                     // [b, c]
l.take(2); l.drop(2); l.takeLast(1)   // [a, b] [c, d] [d]
```

## "Adding" to a read-only list creates a new one
```kotlin
var levels = listOf(1, 2)
levels = levels + 3        // new list [1, 2, 3]
levels += 4                // also creates a new list (var required)
```

## Changing a MutableList safely
```kotlin
val names = mutableListOf("Banana", "Kiwi", "Mango", "Apple")
names.removeAll { it.startsWith("K") }    // remove by condition
names.replaceAll { it.uppercase() }       // transform in place
names.sort()                              // sort in place
names.shuffle()
```
You do **not** need an explicit `iterator` to change a list (a myth from older tutorials). Use `removeAll`, `retainAll`, `replaceAll`, or build a new list with `filter`/`map`. Use a `MutableListIterator` only for complex in-place edits while walking.

Never modify a list inside a `for` loop over the same list → `ConcurrentModificationException`.

## Sorting and copies
```kotlin
val scores = listOf(30, 10, 20)
scores.sorted()                   // [10, 20, 30] — new list
scores.sortedDescending()
users.sortedBy { it.name }
users.sortedWith(compareBy({ it.level }, { it.name }))
scores.toMutableList()            // a mutable copy
```

## Arrays
`Array` has a fixed size, mutable elements, and no `add`:
```kotlin
val countries = arrayOf("India", "USA", "China")
countries[2] = "Japan"           // ✅ change an element
// countries.add("Nepal")        // ❌
val bigger = countries + "Nepal" // new array of size 4
val zeros = IntArray(5)          // primitive array, no boxing
```
`countries.plus("Nepal")` on its own does nothing to `countries` — the result must be stored. Prefer `List` in app code; use arrays for performance-sensitive code or APIs that require them (`vararg`, Java).

| | `Array` | `List` | `MutableList` |
|---|---|---|---|
| Size | fixed | fixed | grows |
| Change elements | ✅ | ❌ | ✅ |
| Add/remove | ❌ | ❌ (new list) | ✅ |
| `==` compares content | ❌ (use `contentEquals`) | ✅ | ✅ |

## In Compose
```kotlin
LazyColumn {
    items(lessons, key = { it.id }) { lesson -> LessonRow(lesson) }
}
```
Update state by replacing the list (`_state.update { it.copy(lessons = it.lessons + newLesson) }`) so Compose sees a new value.

## Common mistakes
- Exposing `MutableList` from a ViewModel.
- `list[list.size]` → out of bounds; last index is `size - 1` (`lastIndex`).
- Comparing arrays with `==`.
- Forgetting that `sorted()` returns a new list while `sort()` changes the list.

## Remember it
> **"List looks, MutableList moves, Array is a fixed row of boxes."**

## Mind map
```text
Lists
├── List (read-only) · MutableList · Array (fixed)
├── Create: listOf · mutableListOf · List(n){} · buildList · listOfNotNull
├── Read: [i] · first/last · getOrNull · indices · in · slice · take/drop
├── New list: + · filter · map · sorted
├── In place: add · removeAll{} · replaceAll{} · sort()
├── Traps: modify while looping · arrays ==
└── Compose: items(list, key) · replace, don't mutate
```

## Practice
1. From `listOf(5, 3, 8, 1)` produce the two largest numbers.
2. Remove all blank strings from a `MutableList<String>` in place.
3. Create a list of the first 5 odd numbers using `List(n) { }`.

**Solution**
```kotlin
val topTwo = listOf(5, 3, 8, 1).sortedDescending().take(2)   // [8, 5]

items.removeAll { it.isBlank() }

val odds = List(5) { it * 2 + 1 }   // [1, 3, 5, 7, 9]
```

## Connects to
- Previous: [Inline functions](assets/inline_functions.md)
- Next: [Sets](assets/collections_set.md)
- Related: [Collection operations](assets/collection_operations.md), [val vs var](assets/val_vs_var.md)

## Reference
- Kotlin docs, *Collections overview*: https://kotlinlang.org/docs/collections-overview.html
- Kotlin docs, *List-specific operations*: https://kotlinlang.org/docs/list-operations.html
- Kotlin docs, *Arrays*: https://kotlinlang.org/docs/arrays.html
