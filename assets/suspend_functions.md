# Suspend Functions

> **In one line:** a `suspend fun` can pause and resume without blocking its thread; it can only be called from a coroutine or from another suspend function.

**Module 7 · Errors & concurrency** · ⏱ 10 min

## Why it matters
Retrofit, Room, DataStore and Flow all expose `suspend` APIs. Writing your own suspend functions lets the repository and ViewModel layers read like simple sequential code while staying non-blocking.

## Declaring and calling
```kotlin
suspend fun fetchLessons(): List<Lesson> {
    delay(300)                       // another suspend function
    return api.lessons()             // Retrofit suspend call
}

viewModelScope.launch {
    val lessons = fetchLessons()     // ✅ inside a coroutine
}

// fun onClick() { fetchLessons() } // ❌ Suspend function should be called only from a coroutine…
```

## What "suspend" really means
At each **suspension point** (calls like `delay`, `withContext`, `await`, a Retrofit call), the function can save its local state and give the thread back. Later it **resumes** — possibly on another thread of the same dispatcher. The compiler turns it into a state machine with a hidden `Continuation` parameter; you never write callbacks.

`suspend` does **not** by itself move work off the main thread:
```kotlin
suspend fun parseHuge(json: String): Data = Json.decodeFromString(json)  // still runs on caller's thread!
```

## Main-safety with `withContext`
Make each suspend function safe to call from the main thread by choosing its dispatcher inside:
```kotlin
class LessonRepository(private val dao: LessonDao, private val io: CoroutineDispatcher = Dispatchers.IO) {
    suspend fun importFile(file: File): Int = withContext(io) {
        val lessons = file.readLines().map(::parseLesson)   // blocking I/O → IO dispatcher
        dao.insertAll(lessons)
        lessons.size
    }
}
```
Injecting the dispatcher (`io` parameter) makes the class easy to test.

## Sequential by default
```kotlin
suspend fun loadProfile(): Profile {
    val user = api.user()          // waits
    val stats = api.stats(user.id) // then this
    return Profile(user, stats)
}
```
Use `coroutineScope { async { } }` when calls are independent — see [Coroutines intro](assets/coroutines_intro.md).

## Errors in suspend functions
Exceptions propagate like normal code, so `try/catch` works:
```kotlin
suspend fun safeLessons(): Result<List<Lesson>> =
    try {
        Result.success(api.lessons())
    } catch (e: CancellationException) {
        throw e
    } catch (e: IOException) {
        Result.failure(e)
    }
```

## Timeouts and cancellation
```kotlin
val lessons = withTimeoutOrNull(5_000) { api.lessons() } ?: emptyList()
```
When the calling scope is cancelled, the suspend function is cancelled at its next suspension point.

## Converting callbacks to suspend
```kotlin
suspend fun Task<Location>.awaitLocation(): Location =
    suspendCancellableCoroutine { cont ->
        addOnSuccessListener { cont.resume(it) }
        addOnFailureListener { cont.resumeWithException(it) }
    }
```
(Real projects use `kotlinx-coroutines-play-services`' `await()`.)

## Suspend lambdas and function types
```kotlin
suspend fun retry(times: Int, block: suspend () -> Unit) {
    repeat(times) {
        try { return block() } catch (e: IOException) { delay(1_000) }
    }
}
```

## Common mistakes
- Marking a function `suspend` when it never suspends (the IDE warns "redundant suspend modifier").
- Assuming `suspend` = background thread.
- Wrapping a blocking call without `withContext(Dispatchers.IO)`.
- Catching `Exception` and swallowing `CancellationException`.
- Calling `runBlocking` to "get rid of" suspend in Android code.

## Remember it
> **"Suspend = Pause, not Push to background. `withContext` decides *where*."**

## Mind map
```text
Suspend functions
├── suspend fun f(): T
├── Callable from: coroutine · other suspend fun
├── Suspension points: delay · await · withContext · Retrofit/Room
├── Compiler: state machine + Continuation
├── Main-safety: withContext(Dispatchers.IO / Default)
│   └── inject dispatcher for tests
├── Sequential by default · async for parallel
├── Errors: try/catch · rethrow CancellationException
├── Timeouts: withTimeout · withTimeoutOrNull
└── Callbacks → suspendCancellableCoroutine
```

## Practice
1. Write `suspend fun countWords(file: File): Int` that is safe to call from the main thread.
2. Return an empty list if `api.lessons()` takes longer than 3 seconds.

**Solution**
```kotlin
suspend fun countWords(file: File): Int = withContext(Dispatchers.IO) {
    file.readText().split(Regex("\\s+")).count { it.isNotBlank() }
}

val lessons = withTimeoutOrNull(3_000) { api.lessons() } ?: emptyList()
```

## Connects to
- Previous: [Coroutines intro](assets/coroutines_intro.md)
- Next track: [Jetpack Compose basics](assets/compose_intro.md) — and later [Coroutines deep dive](assets/coroutines.md), [Flow](assets/flow.md)
- Related: [Exception handling](assets/exception_handling.md), [Coroutines testing](assets/coroutines_testing.md)

## Reference
- Kotlin docs, *Composing suspending functions*: https://kotlinlang.org/docs/composing-suspending-functions.html
- Android Developers, *Coroutines best practices*: https://developer.android.com/kotlin/coroutines/coroutines-best-practices
