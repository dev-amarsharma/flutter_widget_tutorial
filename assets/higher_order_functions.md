# Higher-Order Functions

> **In one line:** a higher-order function takes a function as a parameter, returns one, or both — it lets you pass *behaviour* around like data.

**Module 4 · Functions** · ⏱ 10 min

## Why it matters
`filter`, `map`, `forEach`, `launch`, `remember`, `LazyColumn`… are all higher-order functions. Writing your own removes duplicated "wrapper" code such as timing, retrying, logging or loading states.

## Taking a function as a parameter
```kotlin
fun calculate(a: Int, b: Int, operation: (Int, Int) -> Int): Int {
    return operation(a, b)
}

calculate(6, 3) { x, y -> x + y }   // 9
calculate(6, 3) { x, y -> x * y }   // 18
calculate(6, 3, Math::max)          // 6 — function reference
```

## A practical wrapper
```kotlin
fun <T> measure(label: String, block: () -> T): T {
    val start = System.nanoTime()
    val result = block()
    println("$label took ${(System.nanoTime() - start) / 1_000_000} ms")
    return result
}

val lessons = measure("load lessons") { repository.loadAll() }
```
The same idea gives you `retry(times = 3) { api.fetch() }`, `withLoading { }`, `runCatching { }`.

## Returning a function
```kotlin
fun multiplier(factor: Int): (Int) -> Int = { value -> value * factor }

val double = multiplier(2)
val triple = multiplier(3)
println(double(5))   // 10
println(triple(5))   // 15
```
The returned lambda **captures** `factor` — a closure.

## Passing member functions
```kotlin
class Greeter {
    fun greet(name: String) = println("Hi $name!")

    fun greetAll(names: List<String>) = names.forEach(this::greet)
}
```

## Function types with receivers
`T.() -> Unit` lets the lambda use `this` as a `T` — the trick behind DSLs like `buildString`, `apply` and Compose:
```kotlin
fun html(build: StringBuilder.() -> Unit): String {
    val sb = StringBuilder()
    sb.build()              // the lambda runs with sb as `this`
    return sb.toString()
}

val page = html {
    append("<h1>")          // calling StringBuilder.append on `this`
    append("Kotlin")
    append("</h1>")
}
```

## Standard library highlights
| Function | Purpose |
|---|---|
| `forEach { }` | do something for each item |
| `map { }` | transform each item |
| `filter { }` | keep matching items |
| `fold(initial) { acc, x -> }` | combine into one value |
| `sortedBy { }` / `maxByOrNull { }` | order / pick by a key |
| `let`, `run`, `apply`, `also`, `with` | scope functions |
| `repeat(n) { }`, `runCatching { }` | control helpers |

## Performance note
Each lambda passed to a normal function may create an object. Marking a higher-order function `inline` copies the lambda body into the call site — see [Inline functions](assets/inline_functions.md). Most standard-library HOFs are inline already.

## Common mistakes
- A parameter list like `(String, Int, Int) -> Int` with no names: readers cannot tell what each argument means. Add names: `(label: String, a: Int, b: Int) -> Int`, or use a small interface.
- Nullable function parameters invoked directly: use `onDone?.invoke()`.
- Deep nesting of HOFs — extract named functions.

## Remember it
> **"Functions in, functions out — behaviour as a parameter."**

## Mind map
```text
Higher-order functions
├── Take a function: op: (A, B) -> C
│   └── call: op(a, b) · op?.invoke()
├── Return a function: fun f(): (Int) -> Int
│   └── closures capture params
├── Pass: lambda · ::topLevel · this::member · Type::member
├── Receivers: T.() -> Unit → DSLs, apply, Compose
├── Stdlib: map · filter · fold · forEach · let/apply
└── inline → no lambda allocation
```

## Practice
1. Write `fun repeatUntilSuccess(times: Int, action: () -> Boolean): Boolean` that calls `action` up to `times` times and returns `true` on the first success.
2. Write `fun adder(n: Int): (Int) -> Int` and use it to add 10 to every item of a list.

**Solution**
```kotlin
fun repeatUntilSuccess(times: Int, action: () -> Boolean): Boolean {
    repeat(times) { if (action()) return true }   // repeat is inline → return works
    return false
}

fun adder(n: Int): (Int) -> Int = { it + n }
val plusTen = listOf(1, 2, 3).map(adder(10))   // [11, 12, 13]
```

## Connects to
- Previous: [Lambdas](assets/lambdas.md)
- Next: [Extensions](assets/extensions.md)
- Related: [Inline functions](assets/inline_functions.md), [Scope functions](assets/scope_functions.md)

## Reference
- Kotlin docs, *Higher-order functions and lambdas*: https://kotlinlang.org/docs/lambdas.html
- Kotlin docs, *Type-safe builders*: https://kotlinlang.org/docs/type-safe-builders.html
