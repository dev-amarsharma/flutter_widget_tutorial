# Sets

> **In one line:** a `Set` holds **unique** elements — adding a duplicate does nothing — and answers "is X in here?" very fast.

**Module 5 · Collections** · ⏱ 6 min

## Why it matters
Completed lesson IDs, unlocked achievements, selected filters, tags: whenever duplicates make no sense, a set expresses that rule in the type itself.

## Creating sets
```kotlin
val tags = setOf("kotlin", "android", "kotlin")   // [kotlin, android]
val done = mutableSetOf<String>()
done.add("null_safety")       // true  — added
done.add("null_safety")       // false — already present
done.remove("python")         // false — removing a missing item is fine
```
Duplicates are decided with `equals()`/`hashCode()` — data classes get both for free.

## Order
| Function | Implementation | Order |
|---|---|---|
| `setOf`, `mutableSetOf` | `LinkedHashSet` | keeps insertion order |
| `hashSetOf` | `HashSet` | no guaranteed order (slightly faster) |
| `sortedSetOf` | `TreeSet` | sorted |

## Membership is the superpower
```kotlin
val completed = setOf("variables", "loops")
if ("loops" in completed) showCheckmark()
```
`in` on a `List` checks every item (O(n)); on a hash set it is O(1) on average. For large lookups, convert once: `val ids = list.toSet()`.

## Set maths
```kotlin
val mine = setOf("kotlin", "compose", "flow")
val friend = setOf("kotlin", "room")

mine union friend         // [kotlin, compose, flow, room]
mine intersect friend     // [kotlin]
mine subtract friend      // [compose, flow]
mine + "hilt"             // new set with hilt
mine - "flow"             // new set without flow
```

## Removing duplicates from a list
```kotlin
val visits = listOf("home", "quiz", "home", "map")
visits.toSet()            // [home, quiz, map]
visits.distinct()         // List [home, quiz, map] — keeps it a List
users.distinctBy { it.email }
```

## Mutable objects in sets — careful
If you change a property that `hashCode()` depends on *after* inserting, the set can no longer find the object. Store immutable values (`val` properties) in sets.

## In Android
```kotlin
data class QuizUiState(val selectedAnswers: Set<Int> = emptySet())

fun toggle(index: Int) = _state.update { s ->
    val newSet = if (index in s.selectedAnswers) s.selectedAnswers - index
                 else s.selectedAnswers + index
    s.copy(selectedAnswers = newSet)
}
```

## Common mistakes
- Using a list and calling `contains` in a loop for big data — convert to a set.
- Expecting `hashSetOf` to keep order.
- Accessing by index — sets have no `[i]`; use `elementAt(i)` (slow) or a list.

## Remember it
> **"A Set is a guest list: each name once, and the bouncer checks it instantly."**

## Mind map
```text
Sets
├── Unique elements (equals + hashCode)
├── Create: setOf · mutableSetOf · hashSetOf · sortedSetOf
├── Order: Linked (insertion) · Hash (none) · Tree (sorted)
├── Fast: x in set
├── Maths: union · intersect · subtract · + · -
├── Dedupe: toSet() · distinct() · distinctBy{}
└── Trap: mutating elements after insert
```

## Practice
1. Find the tags two lessons share.
2. Count unique words in `"to be or not to be"`.

**Solution**
```kotlin
val shared = lessonA.tags.toSet() intersect lessonB.tags.toSet()

val unique = "to be or not to be".split(" ").toSet().size   // 4
```

## Connects to
- Previous: [Lists](assets/collections_list.md)
- Next: [Maps](assets/collections_map.md)
- Related: [Data classes](assets/data_classes.md) (`equals`/`hashCode`)

## Reference
- Kotlin docs, *Set-specific operations*: https://kotlinlang.org/docs/set-operations.html
