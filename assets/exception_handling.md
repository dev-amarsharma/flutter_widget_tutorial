# Exception Handling

> **In one line:** `try`/`catch`/`finally` handles failures, `try` is an expression that returns a value, Kotlin has **no checked exceptions**, and `runCatching`/`Result` turn failures into values.

**Module 7 · Errors & concurrency** · ⏱ 10 min

## Why it matters
Networks drop, files go missing, users type nonsense. Handling those cases deliberately — and only those cases — keeps apps from crashing *and* from hiding real bugs.

## try / catch / finally
```kotlin
fun readLevel(text: String): Int {
    try {
        return text.toInt()
    } catch (e: NumberFormatException) {
        println("Not a number: $text")
        return 1
    } finally {
        println("Always runs")          // cleanup: close, hide spinner…
    }
}
```
Catch the **most specific** exception first; catching `Exception` everywhere hides bugs.

## `try` is an expression
```kotlin
val level = try { text.toInt() } catch (e: NumberFormatException) { 1 }
```
The value is the last expression of `try` or of the `catch` that ran; `finally` does not affect it.

## Throwing
```kotlin
fun withdraw(amount: Int) {
    if (amount <= 0) throw IllegalArgumentException("amount must be > 0")
}
```
`throw` is an expression of type `Nothing`, so it works with Elvis:
```kotlin
val user = repository.find(id) ?: throw NoSuchElementException("User $id")
```

## Preconditions — shorter and clearer
| Function | Throws | Use for |
|---|---|---|
| `require(cond) { msg }` | `IllegalArgumentException` | bad **arguments** |
| `requireNotNull(x)` | `IllegalArgumentException` | null argument |
| `check(cond) { msg }` | `IllegalStateException` | wrong **state** |
| `checkNotNull(x)` | `IllegalStateException` | unexpected null |
| `error(msg)` | `IllegalStateException` | unreachable code |
| `TODO()` | `NotImplementedError` | placeholders |

```kotlin
fun startQuiz(questions: List<Question>) {
    require(questions.isNotEmpty()) { "No questions" }
    check(!isRunning) { "Quiz already running" }
}
```

## No checked exceptions
Kotlin never forces you to catch. For Java callers, document with `@Throws(IOException::class)`.

## `runCatching` and `Result`
```kotlin
val result: Result<Int> = runCatching { text.toInt() }

result
    .onSuccess { println("Level $it") }
    .onFailure { println("Failed: ${it.message}") }

val level = result.getOrDefault(1)
val doubled = result.map { it * 2 }.getOrElse { 0 }
```
⚠️ `runCatching` catches **everything**, including `CancellationException` from coroutines. In `suspend` code, rethrow it (see below).

## Resources: `use`
Closes a `Closeable`/`AutoCloseable` even if an exception happens:
```kotlin
File("notes.txt").bufferedReader().use { reader ->
    println(reader.readLine())
}
```
This replaces long `finally { stmt?.close() }` blocks — like the ones in older JDBC examples.

## Custom exceptions
```kotlin
class QuizLockedException(val levelNeeded: Int) :
    Exception("Unlock at level $levelNeeded")
```
For expected business outcomes (e.g. "wrong answer"), prefer a [sealed result type](assets/sealed_classes.md) over exceptions.

## Exceptions and coroutines
```kotlin
viewModelScope.launch {
    try {
        _state.value = UiState.Ready(api.lessons())
    } catch (e: CancellationException) {
        throw e                                  // never swallow cancellation
    } catch (e: IOException) {
        _state.value = UiState.Error("Check your connection")
    }
}
```

## Security note on older examples
Some older Kotlin tutorials build SQL by concatenating strings, hard-code `root`/`root` passwords, and call `e.printStackTrace()` as "error handling". In real apps: use parameterised queries (Room does this for you), keep secrets out of source code, and log errors to a crash reporter.

## Common mistakes
- `catch (e: Exception) { }` — empty catch blocks hide bugs.
- Using exceptions for normal control flow.
- Swallowing `CancellationException`.
- `printStackTrace()` in production.

## Remember it
> **"Try the risky thing, Catch what you expect, Finally clean up — and let the unexpected crash loudly in development."**

## Mind map
```text
Exceptions
├── try { } catch (e: Specific) { } finally { }
├── try is an expression → val x = try … catch …
├── throw → type Nothing → works with ?:
├── Preconditions: require · check · requireNotNull · error · TODO
├── No checked exceptions · @Throws for Java
├── Result: runCatching · onSuccess/onFailure · getOrDefault · map
├── use { } → auto-close resources
├── Custom exceptions · sealed results for expected outcomes
└── Coroutines: rethrow CancellationException
```

## Practice
1. Write `fun safeDivide(a: Int, b: Int): Int?` returning `null` on division by zero, using `try` as an expression.
2. Validate a username: throw `IllegalArgumentException` if it is blank, using one line.

**Solution**
```kotlin
fun safeDivide(a: Int, b: Int): Int? =
    try { a / b } catch (e: ArithmeticException) { null }

fun setName(name: String) { require(name.isNotBlank()) { "Name required" } }
```

## Connects to
- Previous: [Generics](assets/generics_kotlin.md)
- Next: [Coroutines intro](assets/coroutines_intro.md)
- Related: [Null safety](assets/null_safety.md), [Error handling in Flow](assets/error_handling_flow.md)

## Reference
- Kotlin docs, *Exceptions*: https://kotlinlang.org/docs/exceptions.html
- Kotlin API, *Result*: https://kotlinlang.org/api/core/kotlin-stdlib/kotlin/-result/
