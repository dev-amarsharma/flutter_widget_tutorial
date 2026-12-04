# Loops

> **In one line:** Kotlin's `for` loops over anything iterable (ranges, lists, maps); `while` / `do-while` repeat on a condition — and often a collection function is even shorter than a loop.

**Module 2 · Control flow** · ⏱ 8 min

## Why it matters
Repeating work — rendering levels, summing scores, retrying a request — is basic programming. Kotlin has no C-style `for (i = 0; i < n; i++)`; instead you iterate over ranges and collections, which removes off-by-one errors.

## `for` over ranges
```kotlin
for (i in 1..5) print(i)            // 12345   (inclusive)
for (i in 0..<5) print(i)           // 01234   (open-ended, same as 0 until 5)
for (i in 10 downTo 1 step 3) print("$i ")  // 10 7 4 1
for (i in 0..10 step 2) print("$i ")        // 0 2 4 6 8 10
```

## `for` over collections
```kotlin
val lessons = listOf("Variables", "Strings", "Loops")

for (lesson in lessons) println(lesson)

for ((index, lesson) in lessons.withIndex()) {
    println("${index + 1}. $lesson")
}

for (i in lessons.indices) println(lessons[i])   // only when you need the index

val xp = mapOf("Kai" to 120, "Mira" to 90)
for ((name, points) in xp) println("$name → $points")
```

## `repeat`
```kotlin
repeat(3) { attempt -> println("Try #${attempt + 1}") }
```

## `while` and `do-while`
```kotlin
var lives = 3
while (lives > 0) {
    lives--
}

do {
    val input = readln()
} while (input != "quit")   // body runs at least once
```

## `break`, `continue` and labels
```kotlin
for (n in 1..10) {
    if (n % 2 == 0) continue   // skip even numbers
    if (n > 7) break           // stop the loop
    print(n)                   // 1357
}

outer@ for (row in 1..3) {
    for (col in 1..3) {
        if (col == 2) continue@outer   // jump to the next row
        print("$row$col ")
    }
}   // 11 21 31
```

### Non-local `break`/`continue` (Kotlin 2.2+, stable)
Inside lambdas passed to **inline** functions such as `forEach`, you can now use `break` and `continue` of the enclosing loop:
```kotlin
for (group in groups) {
    group.items.forEach { item ->
        if (item.isBlank()) continue   // continues the outer for loop
        println(item)
    }
}
```

## Loop vs collection function
Many loops are really "transform", "filter" or "sum":
```kotlin
// Loop
var total = 0
for (s in scores) if (s > 0) total += s

// Collection pipeline — same result, clearer intent
val total2 = scores.filter { it > 0 }.sum()
```
See [Collection operations](assets/collection_operations.md).

## Common mistakes
- `for (i in 0..list.size)` → `IndexOutOfBoundsException`. Use `list.indices` or `0..<list.size`.
- `while (true)` with `break` in the middle when a proper condition would be clearer.
- Changing a list while looping over it with `for` → `ConcurrentModificationException`. Use `removeAll { }` or build a new list.
- `for (i in 10..1)` runs **zero** times — use `downTo`.

## Remember it
> **"`..` includes, `..<` excludes, `downTo` goes down."**

## Mind map
```text
Loops
├── for (x in iterable)
│   ├── ranges: 1..5 · 0..<5 · downTo · step
│   ├── list · withIndex() · indices
│   └── map: for ((k, v) in map)
├── repeat(n) { }
├── while · do-while (runs ≥ 1 time)
├── Jumps: break · continue · label@
│   └── non-local in inline lambdas (2.2+)
└── Often better: filter · map · sum · forEach
```

## Practice
1. Print a countdown `5 4 3 2 1 Go!`.
2. Print each lesson as `"1/3 Variables"`.
3. Find the first score above 90 and stop looping (or use a collection function).

**Solution**
```kotlin
for (i in 5 downTo 1) print("$i ")
println("Go!")

lessons.forEachIndexed { i, name -> println("${i + 1}/${lessons.size} $name") }

val firstHigh = scores.firstOrNull { it > 90 }
```

## Connects to
- Previous: [if & when](assets/if_when.md)
- Next: [Ranges](assets/ranges.md)
- Related: [Lambdas](assets/lambdas.md), [Collection operations](assets/collection_operations.md)

## Reference
- Kotlin docs, *Conditions and loops*: https://kotlinlang.org/docs/control-flow.html
- Kotlin docs, *Returns and jumps*: https://kotlinlang.org/docs/returns.html
