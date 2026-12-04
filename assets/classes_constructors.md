# Classes & Constructors

> **In one line:** a class is a blueprint; its **primary constructor** sits in the header and can declare properties directly, `init` blocks run setup code, and **secondary constructors** offer extra ways to create it.

**Module 6 · Classes & objects** · ⏱ 12 min · New lesson · ⭐ Key lesson

## Why it matters
Models, ViewModels, repositories, adapters — almost every Android file declares a class. Kotlin removes Java's boilerplate (fields + constructor + getters + setters) so a class often fits on one line.

## From Java-style to Kotlin-style
```kotlin
// Verbose — what Java habits produce
class Player1(name: String, level: Int) {
    var name: String = ""
    var level: Int = 0
    init {
        this.name = name
        this.level = level
    }
}

// Idiomatic — declare properties in the primary constructor
class Player(val name: String, var level: Int = 1)

val p = Player("Kai")
p.level++              // property access calls the generated getter/setter
println(p.name)
```
`val` → read-only property (getter); `var` → getter + setter; no keyword → plain constructor parameter, **not** a property.

## Initialisation order
Property initialisers and `init` blocks run **top to bottom**, after the primary constructor receives its arguments:
```kotlin
class Quiz(val title: String, questionCount: Int) {
    val maxScore = questionCount * 10          // 1st
    init { println("Quiz $title created") }     // 2nd
    val label = "$title ($maxScore pts)"        // 3rd
    init { require(questionCount > 0) { "Need questions" } }   // 4th
}
```
Plain parameters (like `questionCount`) are usable in initialisers and `init` blocks only.

## Secondary constructors
Every secondary constructor must delegate to the primary one with `this(...)`. And yes — **a secondary constructor can contain code** (some older tutorials claim it cannot):
```kotlin
class Lesson(val id: Int, val title: String) {
    var notes: String = ""

    constructor(id: Int, title: String, notes: String) : this(id, title) {
        this.notes = notes          // body runs AFTER init blocks
        println("Lesson with notes")
    }
}
```
Prefer default arguments over secondary constructors: `class Lesson(val id: Int, val title: String, var notes: String = "")`. Secondary constructors are mostly for Java interop or Android `View` subclasses.

## Custom getters and setters
```kotlin
class Account(initial: Int) {
    var balance: Int = initial
        private set                       // only this class can change it

    val isRich: Boolean
        get() = balance > 1_000           // computed on each read

    var nickname: String = ""
        set(value) { field = value.trim() }   // `field` = the backing field
}
```

## Visibility of the constructor
```kotlin
class Token private constructor(val value: String) {
    companion object {
        fun create(raw: String): Token? = raw.takeIf { it.length == 32 }?.let(::Token)
    }
}
```

## Equality and printing
Regular classes compare by **identity** and print like `Player@1b6d3586`. If a class is mainly data, make it a [data class](assets/data_classes.md) to get `equals`, `hashCode`, `toString` and `copy`.

## Nested and inner classes
```kotlin
class Outer(val name: String) {
    class Nested { fun hi() = "no access to Outer" }
    inner class Inner { fun hi() = "I see $name" }    // holds a reference to Outer
}
```
In Android, avoid `inner` classes that outlive their outer object (leaks).

## Common mistakes
- Declaring properties twice (in the body *and* assigning from constructor params).
- Forgetting `val`/`var` in the constructor and then wondering why `player.name` does not exist.
- Writing a test like `var test: Float = 0.0f` then setting it again in `init` — just initialise once.
- Doing heavy work (I/O, network) in `init`.

## Remember it
> **"Header holds the properties, init does the chores, secondary just redirects."**

## Mind map
```text
Classes & constructors
├── class Name(val a: T, var b: T = default)
│   ├── val → getter · var → getter + setter
│   └── no keyword → parameter only
├── Init order: top-to-bottom initialisers + init { }
├── Secondary: constructor(...) : this(...) { code ok }
│   └── prefer default arguments
├── Accessors: get() · set(value) { field = … } · private set
├── private constructor + factory
├── Nested (static) vs inner (has outer ref)
└── Identity equality → use data class for values
```

## Practice
1. Write `class Timer(val seconds: Int)` that throws if `seconds` is negative and exposes `val minutes` as a computed property.
2. Write a class `Counter` whose `count` can be read by anyone but only changed through `increment()`.

**Solution**
```kotlin
class Timer(val seconds: Int) {
    init { require(seconds >= 0) { "seconds must be ≥ 0" } }
    val minutes: Int get() = seconds / 60
}

class Counter {
    var count = 0
        private set
    fun increment() { count++ }
}
```

## Connects to
- Previous: [Collection operations](assets/collection_operations.md)
- Next: [Inheritance & interfaces](assets/inheritance_interfaces.md)
- Related: [Data classes](assets/data_classes.md), [Visibility modifiers](assets/visibility_modifiers.md), [lateinit & lazy](assets/lateinit_lazy.md)

## Reference
- Kotlin docs, *Classes*: https://kotlinlang.org/docs/classes.html
- Kotlin docs, *Properties*: https://kotlinlang.org/docs/properties.html
- Kotlin docs, *Nested and inner classes*: https://kotlinlang.org/docs/nested-classes.html
