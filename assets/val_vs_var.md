# val vs var

> **In one line:** `val` fixes *which object* a name points to; `var` lets the name point somewhere else later. Neither says anything about whether the object itself can change.

**Module 1 · Basics** · ⏱ 6 min

## Why it matters
Most bugs in UI code come from state that changes when you did not expect it. Choosing `val` everywhere you can makes code easier to read, safer to share between threads, and is exactly what Jetpack Compose and ViewModels expect.

## The difference
```kotlin
val city = "Pune"
// city = "Delhi"      // ❌ Val cannot be reassigned

var lives = 3
lives = 2              // ✅ var can be reassigned
lives -= 1             // ✅
```

## Reference vs object: the key idea
`val` makes the **reference** read-only, not the **object**.
```kotlin
val scores = mutableListOf(10, 20)
scores.add(30)          // ✅ the list object changes
// scores = mutableListOf()   // ❌ the reference cannot change

var names = listOf("A", "B")   // read-only List
names = names + "C"            // ✅ a NEW list is created and assigned
// names.add("C")              // ❌ List has no add()
```

| Declaration | Reassign the name? | Change the contents? |
|---|---|---|
| `val x = mutableListOf()` | ❌ | ✅ |
| `var x = listOf()` | ✅ | ❌ |
| `val x = listOf()` | ❌ | ❌ (safest) |
| `var x = mutableListOf()` | ✅ | ✅ (avoid) |

## `val` is "read-only", not always "constant"
A `val` property can have a custom getter, so it can return a different value each time it is read:
```kotlin
class Timer(private val start: Long) {
    val elapsed: Long
        get() = System.currentTimeMillis() - start   // recalculated on every read
}
```
If you need a true compile-time constant use `const val`.

## In Android and Compose
```kotlin
class GameViewModel : ViewModel() {
    private val _score = MutableStateFlow(0)   // val: the flow object never changes
    val score: StateFlow<Int> = _score         // its *value* changes over time

    fun addPoint() { _score.value += 1 }
}
```
The pattern is: **`val` holder, changing value inside.** You rarely need `var` properties in a ViewModel.

## Common mistakes
- `var` for everything "just in case" — the IDE will even suggest converting unused vars to `val`.
- Exposing `var items = mutableListOf()` publicly: callers can both reassign and mutate. Expose `val items: List<T>` instead.
- Believing `val` makes code thread-safe on its own. It only stops reassignment; a mutable object inside can still race.

## Remember it
> **`val` = "value locked", `var` = "variable varies".** Then ask a second question: *is the object inside mutable?*

## Mind map
```text
val vs var
├── val → reference fixed (assign once)
│   ├── object may still be mutable (mutableListOf)
│   └── custom getter can compute a new value
├── var → reference can change
├── const val → compile-time, primitives & String only
└── Rule of thumb
    ├── default to val
    ├── val + read-only type = safest
    └── expose read-only, keep mutable private
```

## Practice
1. Which lines compile?
```kotlin
val a = mutableListOf(1)
a.add(2)        // line 1
a = mutableListOf()  // line 2
var b = listOf(1)
b = b + 2       // line 3
b.add(3)        // line 4
```
2. Refactor so callers can read but not change the list:
```kotlin
class Cart { var items = mutableListOf<String>() }
```

**Solution**
```kotlin
// 1: lines 1 and 3 compile. Line 2 reassigns a val; line 4 calls add on a read-only List.

class Cart {
    private val _items = mutableListOf<String>()
    val items: List<String> get() = _items
    fun add(item: String) { _items.add(item) }
}
```

## Connects to
- Previous: [Variables](assets/kotlin_variables.md)
- Next: [Type inference](assets/type_inference.md)
- Related: [Lists](assets/collections_list.md) (read-only vs mutable collections), [lateinit & lazy](assets/lateinit_lazy.md)

## Reference
- Kotlin docs, *Properties*: https://kotlinlang.org/docs/properties.html
- Kotlin docs, *Collections overview*: https://kotlinlang.org/docs/collections-overview.html
