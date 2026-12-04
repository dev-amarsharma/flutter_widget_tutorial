# The `object` Keyword

> **In one line:** `object` creates a class and its single instance in one step — used for singletons (`object Name`), one-off anonymous objects (`object : Interface`), and companion objects.

**Module 6 · Classes & objects** · ⏱ 8 min

## Why it matters
App-wide helpers, constants, analytics trackers and listener implementations often need exactly one instance. Kotlin gives you that without the double-checked-locking boilerplate of Java singletons.

## 1. Object declaration — a singleton
```kotlin
object ScoreKeeper {
    private var total = 0
    fun add(points: Int) { total += points }
    fun total() = total
}

ScoreKeeper.add(10)          // accessed by its name, no constructor
println(ScoreKeeper.total())
```
- Created lazily on first access, thread-safe initialisation.
- Cannot have a constructor; can extend classes and implement interfaces.

```kotlin
object Logger : Analytics {
    override fun track(event: String) = println("track: $event")
}
```

## `data object`
Gives a nice `toString()` (`"Idle"` instead of `Idle@1a2b3c`) and sensible `equals`. Use it in sealed hierarchies:
```kotlin
sealed interface PlayerState {
    data object Idle : PlayerState
    data class Playing(val track: String) : PlayerState
}
```

## 2. Object expression — an anonymous object
Create an instance of an unnamed class on the spot (Java's anonymous inner class):
```kotlin
val listener = object : View.OnClickListener {
    override fun onClick(v: View) { println("clicked") }
}

val counter = object {        // ad-hoc object for local use
    var clicks = 0
    fun click() = ++clicks
}
counter.click()
```
For single-method interfaces prefer a lambda: `view.setOnClickListener { … }`.

Object expressions can extend a class and several interfaces:
```kotlin
val tracker = object : TimerTask(), AutoCloseable {
    override fun run() { /* … */ }
    override fun close() { cancel() }
}
```

## 3. Companion object
An object inside a class, accessible through the class name — Kotlin's answer to `static`:
```kotlin
class Lesson private constructor(val id: String) {
    companion object {
        const val PREFIX = "lesson_"
        fun create(n: Int) = Lesson(PREFIX + n)
    }
}
Lesson.create(3)
```
Details in [Companion objects](assets/companion_object.md).

## Object vs class vs companion
| | `class` | `object` | `companion object` |
|---|---|---|---|
| Instances | many | exactly one | one per class |
| Access | `Lesson()` | `ScoreKeeper.x` | `Lesson.x` |
| Constructor params | ✅ | ❌ | ❌ |

## Singletons in Android — handle with care
- Do not store an `Activity`/`View`/`Context` in an `object` — it lives as long as the process and leaks the screen. Store `applicationContext` if you must.
- Global mutable state in objects makes testing hard. Prefer dependency injection (Hilt `@Singleton`) for repositories and services.
- Good uses: stateless helpers, constants, `data object` states.

## Common mistakes
- Turning every helper into an `object` — top-level functions are often simpler.
- Expecting a fresh instance per use; there is only one.
- Holding Android UI references in an object (memory leak).

## Remember it
> **"`object` = One of a kind. Expression = One-off. Companion = Class's best friend."**

## Mind map
```text
object keyword
├── Declaration: object Name → singleton
│   ├── lazy, thread-safe init
│   ├── can extend / implement
│   └── data object → readable toString
├── Expression: object : Interface { } → anonymous instance
│   └── single-method → lambda instead
├── Companion: companion object { } → Class.member
└── Android: no Context/View inside · prefer DI for services
```

## Practice
1. Create a singleton `AppConfig` with `const val API_URL` and a function `isDebug()`.
2. Create an anonymous `Comparator<String>` that sorts by length.

**Solution**
```kotlin
object AppConfig {
    const val API_URL = "https://api.example.com"
    fun isDebug() = BuildConfig.DEBUG
}

val byLength = object : Comparator<String> {
    override fun compare(a: String, b: String) = a.length - b.length
}
// or simply: compareBy<String> { it.length }
```

## Connects to
- Previous: [Sealed classes](assets/sealed_classes.md)
- Next: [Companion objects](assets/companion_object.md)
- Related: [Dependency injection](assets/dependency_injection_intro.md), [Memory leaks](assets/memory_leaks.md)

## Reference
- Kotlin docs, *Object declarations and expressions*: https://kotlinlang.org/docs/object-declarations.html
