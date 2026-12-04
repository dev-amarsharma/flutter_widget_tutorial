# Generics

> **In one line:** generics let one class or function work with many types safely — `Box<T>` — and **variance** (`out`, `in`) says whether a `Box<Cat>` can be used where a `Box<Animal>` is expected.

**Module 6 · Classes & objects** · ⏱ 12 min · Advanced

## Why it matters
`List<T>`, `StateFlow<T>`, `Result<T>`, `Outcome<T>`, `LazyColumn items<T>` — generic types are everywhere. Writing your own removes copy-pasted "StringBox / IntBox" classes while keeping type safety.

## Generic classes
```kotlin
class Box<T>(private val value: T) {
    fun get(): T = value
}

val a = Box(302.33)          // Box<Double> — T inferred
val b = Box<String>("hi")    // explicit
```
`Box` is a *class*; `Box<Int>`, `Box<List<String>>` are *types* produced from it.

## Generic functions
```kotlin
fun <T> firstOrDefault(list: List<T>, default: T): T = list.firstOrNull() ?: default

fun <T> List<T>.secondOrNull(): T? = getOrNull(1)   // generic extension
```
The type parameter list `<T>` goes before the function name.

## Constraints (upper bounds)
```kotlin
fun <T : Comparable<T>> maxOf3(a: T, b: T, c: T): T = maxOf(a, maxOf(b, c))

fun <T> describe(x: T) where T : CharSequence, T : Comparable<T> =
    "$x has ${x.length} chars"
```
Default bound is `Any?` — so `T` may be nullable. Use `<T : Any>` to forbid null.

## Variance: `out` and `in`
| Kind | Keyword | Meaning | Rule | Example |
|---|---|---|---|---|
| Covariant | `out T` | **produces** T | T only in *return* positions | `List<out E>`, `Flow<out T>` |
| Contravariant | `in T` | **consumes** T | T only in *parameter* positions | `Comparable<in T>`, `Comparator<in T>` |
| Invariant | `T` | both | anywhere | `MutableList<T>` |

```kotlin
class Producer<out T>(private val value: T) { fun get(): T = value }
class Consumer<in T> { fun describe(value: T) = value.toString() }

val numbers: Producer<Number> = Producer(302.33)   // Producer<Double> → Producer<Number> ✅
val doubles: Consumer<Double> = Consumer<Number>() // Consumer<Number> → Consumer<Double> ✅
```
Memory aid: **Producer `out`, Consumer `in`** (PECS).

That's why this compiles:
```kotlin
val cats: List<Cat> = listOf(Cat())
val animals: List<Animal> = cats          // List is covariant (out)
// val m: MutableList<Animal> = mutableListOf<Cat>()   // ❌ invariant
```

## Use-site variance and star projection
```kotlin
fun copy(from: Array<out Any>, to: Array<Any>) { /* read from, write to */ }
fun printAll(list: List<*>) = list.forEach { println(it) }   // unknown type, read-only
```

## Type erasure and `reified`
Generic types disappear at runtime on the JVM, so `x is List<String>` is impossible. Inline functions with `reified` keep the type:
```kotlin
inline fun <reified T> List<*>.only(): List<T> = filterIsInstance<T>()
```
See [Inline functions](assets/inline_functions.md).

## Definitely non-null types
`T & Any` means "T, but not null" — useful when overriding Java generics:
```kotlin
fun <T> elvisLike(x: T, y: T & Any): T & Any = x ?: y
```

## A real Android example
```kotlin
sealed interface Resource<out T> {
    data object Loading : Resource<Nothing>
    data class Data<T>(val value: T) : Resource<T>
    data class Error(val message: String) : Resource<Nothing>
}

fun <T> Flow<T>.asResource(): Flow<Resource<T>> =
    map<T, Resource<T>> { Resource.Data(it) }
        .onStart { emit(Resource.Loading) }
        .catch { emit(Resource.Error(it.message ?: "Unknown")) }
```
`Resource<Nothing>` fits every `Resource<T>` because of `out` and because `Nothing` is a subtype of everything.

## Correcting a common confusion
An older cookbook defines `data class T(val id: Int, …)` and then writes `fun genFun(t: T)` inside a non-generic class — there `T` is that **data class**, not a type parameter. Never name classes `T`, `E`, `K`, `V`; reserve single letters for type parameters.

## Common mistakes
- Using `Any` and casting instead of a type parameter.
- Forgetting `out` on read-only wrapper types, causing "type mismatch" between `Box<Cat>` and `Box<Animal>`.
- Expecting `is T` / `T::class` without `reified`.

## Remember it
> **"Out comes out (return), In goes in (parameter)."**

## Mind map
```text
Generics
├── class Box<T> · fun <T> f(x: T): T
├── Bounds: <T : Comparable<T>> · where … · <T : Any>
├── Variance
│   ├── out T → producer (List, Flow) → covariant
│   ├── in T → consumer (Comparator) → contravariant
│   └── T → invariant (MutableList)
├── Use-site: Array<out T> · star List<*>
├── Erasure → reified in inline funs
├── T & Any → definitely non-null
└── Nothing as subtype: Resource<Nothing>
```

## Practice
1. Write `fun <T : Comparable<T>> List<T>.isSorted(): Boolean`.
2. Why does `val a: MutableList<Any> = mutableListOf<String>()` fail while `val b: List<Any> = listOf<String>()` works?

**Solution**
```kotlin
fun <T : Comparable<T>> List<T>.isSorted(): Boolean =
    zipWithNext().all { (a, b) -> a <= b }

// 2: MutableList<T> is invariant (you could add an Int to a list of Strings).
//    List<out E> is covariant because it only produces values.
```

## Connects to
- Previous: [Delegation](assets/delegation.md)
- Next: [Exception handling](assets/exception_handling.md)
- Related: [Sealed classes](assets/sealed_classes.md), [Inline functions](assets/inline_functions.md), [Flow basics](assets/flow.md)

## Reference
- Kotlin docs, *Generics: in, out, where*: https://kotlinlang.org/docs/generics.html
