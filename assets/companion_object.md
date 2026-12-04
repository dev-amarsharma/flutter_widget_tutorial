# Companion Objects

> **In one line:** a `companion object` is a singleton tied to a class, so its members are called on the class name — `Lesson.create()` — much like Java's `static` members.

**Module 6 · Classes & objects** · ⏱ 8 min

## Why it matters
Factory functions, constants, `newInstance()` patterns for Fragments, and `TAG`s for logging all belong to a class rather than to one instance.

## Basic syntax
```kotlin
class User private constructor(val name: String) {
    companion object {
        const val MAX_NAME = 20
        fun create(name: String): User {
            require(name.length <= MAX_NAME)
            return User(name.trim())
        }
    }
}

val u = User.create("Kai")
println(User.MAX_NAME)
```
The companion can access the class's `private` members (like the private constructor).

## Naming and interfaces
A companion is a real object — it can have a name, implement interfaces, and be passed around:
```kotlin
interface Factory<T> { fun create(): T }

class Lesson(val id: String) {
    companion object Maker : Factory<Lesson> {
        override fun create() = Lesson("new")
    }
}

val f: Factory<Lesson> = Lesson    // the class name refers to its companion
Lesson.Maker.create()              // explicit name also works
```

## Not truly static on the JVM
Companion members live on an instance (`Lesson.Companion`). For Java callers, generate real statics when needed:
```kotlin
class Prefs {
    companion object {
        @JvmStatic fun clear() { /* … */ }
        @JvmField val DEFAULT_THEME = "dark"
        const val KEY = "prefs"     // const is always a static field
    }
}
```

## Android patterns
```kotlin
class LessonFragment : Fragment() {
    companion object {
        private const val ARG_ID = "lesson_id"
        fun newInstance(id: String) = LessonFragment().apply {
            arguments = bundleOf(ARG_ID to id)
        }
    }
}

class QuizViewModel(private val repo: QuizRepository) : ViewModel() {
    companion object {
        val Factory: ViewModelProvider.Factory = viewModelFactory {
            initializer { QuizViewModel(QuizRepository()) }
        }
    }
}
```

## Companion extensions
```kotlin
fun User.Companion.guest() = create("Guest")
val g = User.guest()
```
Kotlin 2.5 previews **companion extensions** that work even when the class has no companion object (experimental).

## Top-level vs companion
If a function does not need the class's private members, a **top-level function** in the same file is often simpler than a companion:
```kotlin
fun formatXp(xp: Int) = "$xp XP"    // no class needed
```

## Common mistakes
- Putting everything in a companion "because Java had static".
- Storing mutable global state in a companion.
- Forgetting `@JvmStatic` when Java code calls the function.

## Remember it
> **"Companion = the class's own helper desk: ask it by the class name."**

## Mind map
```text
Companion objects
├── companion object { } inside a class
├── Call: ClassName.member
├── Can access private constructor/members
├── Can be named · implement interfaces · be passed as value
├── JVM: @JvmStatic · @JvmField · const val
├── Patterns: factory · newInstance · constants · ViewModel Factory
├── Extensions: fun X.Companion.f()
└── Prefer top-level funs when no private access needed
```

## Practice
Create `class Color private constructor(val hex: String)` with a companion `fromHex(hex: String): Color?` that accepts only 7-char strings starting with `#`.

**Solution**
```kotlin
class Color private constructor(val hex: String) {
    companion object {
        fun fromHex(hex: String): Color? =
            if (hex.length == 7 && hex.startsWith("#")) Color(hex) else null
    }
}
```

## Connects to
- Previous: [object keyword](assets/object_keyword.md)
- Next: [Delegation](assets/delegation.md)
- Related: [Visibility modifiers](assets/visibility_modifiers.md), [Fragments](assets/fragment_basics.md)

## Reference
- Kotlin docs, *Object declarations → Companion objects*: https://kotlinlang.org/docs/object-declarations.html#companion-objects
- Kotlin docs, *Calling Kotlin from Java*: https://kotlinlang.org/docs/java-to-kotlin-interop.html
