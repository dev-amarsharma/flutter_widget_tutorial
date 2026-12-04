# Lambdas

> **In one line:** a lambda is a function without a name, written in braces `{ params -> body }`, that you can store in a variable or pass to another function.

**Module 4 · Functions** · ⏱ 10 min · ⭐ Key lesson

## Why it matters
Lambdas power collection operations (`filter { }`), click handlers (`onClick = { }`), coroutines (`launch { }`) and every Compose layout (`Column { }`). Reading them fluently is essential for modern Android.

## Syntax
```kotlin
val add: (Int, Int) -> Int = { a, b -> a + b }
//        └ function type ┘   └ params ┘ └ body ┘

println(add(2, 3))          // 5
println(add.invoke(2, 3))   // same thing
```
- Parameters go before `->`; their types can be inferred from the function type.
- The **last expression** is the return value — no `return` keyword.
- Without a declared type, annotate parameters: `val add = { a: Int, b: Int -> a + b }`.

## Function types
| Type | Meaning |
|---|---|
| `() -> Unit` | no input, no result (e.g. `onClick`) |
| `(String) -> Int` | takes a String, returns an Int |
| `(Int, Int) -> Boolean` | two Ints → Boolean |
| `((Int) -> Unit)?` | a nullable function |
| `String.() -> Unit` | function with a **receiver** (see `apply`, `buildString`) |

## `it` — the implicit single parameter
```kotlin
val isEven: (Int) -> Boolean = { it % 2 == 0 }
listOf(1, 2, 3).filter { it > 1 }    // [2, 3]
```
Use a real name when the lambda is long or nested: `users.forEach { user -> … }`.

## Trailing lambda syntax
If the last parameter is a function, the lambda goes **outside** the parentheses; if it is the only argument, drop the parentheses:
```kotlin
listOf(3, 1, 2).sortedBy({ it })     // works
listOf(3, 1, 2).sortedBy { it }      // idiomatic
repeat(3) { println("Hi") }

Button(onClick = { save() }) {       // Compose: content is the trailing lambda
    Text("Save")
}
```

## Unused parameters: `_`
```kotlin
map.forEach { (_, value) -> println(value) }   // destructure and ignore key
```

## Closures
A lambda can read **and modify** variables from the surrounding scope:
```kotlin
var clicks = 0
val onClick = { clicks++ }
onClick(); onClick()
println(clicks)    // 2
```

## Returning from a lambda
A bare `return` inside a lambda returns from the **enclosing function** (only allowed for inline functions). To leave just the lambda, use a label:
```kotlin
fun printPositives(numbers: List<Int>) {
    numbers.forEach {
        if (it < 0) return@forEach   // skip this item only
        println(it)
    }
}
```

## Function references `::`
Pass an existing function where a lambda is expected:
```kotlin
fun isLong(s: String) = s.length > 5
val longWords = words.filter(::isLong)
val lengths = words.map(String::length)
val printer = ::println
```

## Anonymous functions
When you need explicit `return` inside:
```kotlin
val check = fun(x: Int): Boolean {
    if (x < 0) return false
    return x % 2 == 0
}
```

## SAM conversion (Java & `fun interface`)
```kotlin
fun interface ScoreListener { fun onScore(points: Int) }
val listener = ScoreListener { points -> println("+$points") }

view.setOnClickListener { showDetails() }   // Java interface → lambda
```

## Common mistakes
- `fun f() = { 1 }` returns a lambda of type `() -> Int`, not `1`.
- Very long lambdas inline — extract a named function for readability.
- Using `it` in nested lambdas — the inner `it` shadows the outer one.
- Forgetting that the last line is the result: a trailing `println()` makes the lambda return `Unit`.

## Remember it
> **"Braces, params, arrow, body — last line pays."**

## Mind map
```text
Lambdas
├── { a, b -> a + b } · last line = result
├── Types: () -> Unit · (A) -> B · T.() -> Unit · nullable
├── it (single param) · _ (unused)
├── Trailing lambda: f(x) { } · f { }
├── Closures capture & modify outer vars
├── return@label · bare return only in inline
├── References: ::fn · Type::member
└── Interop: fun interface · SAM conversion
```

## Practice
1. Store a lambda `greet` that takes a name and returns `"Hi, <name>!"`.
2. Rewrite with a trailing lambda and `it`: `numbers.map({ n -> n * n })`.
3. Count how many words start with "K" using `count { }`.

**Solution**
```kotlin
val greet: (String) -> String = { name -> "Hi, $name!" }

numbers.map { it * it }

val kWords = words.count { it.startsWith("K") }
```

## Connects to
- Previous: [Default & named arguments](assets/default_named_args.md)
- Next: [Higher-order functions](assets/higher_order_functions.md)
- Related: [Scope functions](assets/scope_functions.md), [Collection operations](assets/collection_operations.md)

## Reference
- Kotlin docs, *Higher-order functions and lambdas*: https://kotlinlang.org/docs/lambdas.html
- Kotlin docs, *Functional (SAM) interfaces*: https://kotlinlang.org/docs/fun-interfaces.html
