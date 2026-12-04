# Inline Functions & reified

> **In one line:** `inline` tells the compiler to copy a function's body — and the lambdas passed to it — into every call site, removing lambda overhead and unlocking `reified` types and non-local `return`.

**Module 4 · Functions** · ⏱ 10 min · Advanced

## Why it matters
Higher-order functions normally create an object for each lambda. In hot paths (lists, Compose recomposition) inlining avoids that. More importantly, `reified` lets you write `inline fun <reified T> …` helpers like `viewModels<T>()` or `gson.fromJson<T>()`.

## What inlining does
```kotlin
inline fun measure(block: () -> Unit) {
    val start = System.nanoTime()
    block()
    println("took ${System.nanoTime() - start} ns")
}

measure { loadLessons() }
```
Compiled roughly as:
```kotlin
val start = System.nanoTime()
loadLessons()
println("took ${System.nanoTime() - start} ns")
```
No function object, no extra call.

## Non-local return
Because the lambda body is pasted into the caller, a bare `return` inside it returns from the **caller**:
```kotlin
fun findAdmin(users: List<User>): User? {
    users.forEach { if (it.isAdmin) return it }   // forEach is inline → returns from findAdmin
    return null
}
```

## `reified` type parameters
Normally generic types are erased at runtime. In an inline function, the real type is known at each call site, so you can use `T` like a class:
```kotlin
inline fun <reified T> Any?.isA(): Boolean = this is T

inline fun <reified T : Activity> Context.start() {
    startActivity(Intent(this, T::class.java))
}

context.start<LessonActivity>()
"text".isA<String>()      // true
```
The standard library uses this in `filterIsInstance<T>()`:
```kotlin
val strings = listOf(1, "a", 2.0, "b").filterIsInstance<String>()  // [a, b]
```

## `noinline` and `crossinline`
| Modifier | Use when |
|---|---|
| `noinline` | a lambda parameter must be stored or passed on as an object |
| `crossinline` | a lambda will be called from another context (e.g. inside a `Runnable`), so non-local `return` must be forbidden |

```kotlin
inline fun runLater(crossinline action: () -> Unit) {
    handler.post { action() }            // called later, inside another lambda
}

inline fun register(onEvent: () -> Unit, noinline onError: (Throwable) -> Unit) {
    errorHandlers += onError             // stored → cannot be inlined
    onEvent()
}
```

## Inline properties
Accessors without a backing field can be inline too:
```kotlin
val Lesson.isLong: Boolean inline get() = minutes > 15
```

## When **not** to inline
- Large function bodies — every call copies the code (bigger APK).
- Functions without function-type parameters and without `reified` — the IDE warns: "expected performance impact is insignificant".
- Public inline functions cannot use private members of their class (the body is copied into callers).

## Value classes (related)
`@JvmInline value class` wraps a single value with zero runtime cost — "inline" for types:
```kotlin
@JvmInline
value class UserId(val raw: String)

fun load(id: UserId) { /* can't accidentally pass an email String */ }
```

## Common mistakes
- Marking every function `inline` "for speed".
- Being surprised that `return` in a `forEach` exits the whole function — use `return@forEach`.
- Trying `T::class` in a non-inline generic function → "Cannot use 'T' as reified type parameter".

## Remember it
> **"Inline = copy-paste by the compiler. Reified = the type survives the paste."**

## Mind map
```text
Inline functions
├── inline fun f(block: () -> Unit)
│   ├── body + lambda copied to call site
│   └── no lambda object
├── Non-local return (return from caller)
├── reified T → T::class · is T · filterIsInstance<T>
├── Lambda modifiers
│   ├── noinline → store / pass the lambda
│   └── crossinline → called elsewhere, no non-local return
├── inline properties (no backing field)
├── Don't: big bodies · no lambda params
└── Cousin: @JvmInline value class
```

## Practice
1. Write `inline fun <reified T> List<*>.countOf(): Int` that counts elements of type `T`.
2. Why does this not compile?
```kotlin
fun <T> typeName() = T::class.simpleName
```

**Solution**
```kotlin
inline fun <reified T> List<*>.countOf(): Int = count { it is T }
// listOf(1, "a", 2).countOf<Int>() == 2

// 2: T is erased at runtime. Make it inline + reified:
inline fun <reified T : Any> typeName() = T::class.simpleName
```

## Connects to
- Previous: [Scope functions](assets/scope_functions.md)
- Next: [Lists](assets/collections_list.md)
- Related: [Generics](assets/generics_kotlin.md), [Higher-order functions](assets/higher_order_functions.md)

## Reference
- Kotlin docs, *Inline functions*: https://kotlinlang.org/docs/inline-functions.html
- Kotlin docs, *Inline value classes*: https://kotlinlang.org/docs/inline-classes.html
