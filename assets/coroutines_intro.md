# Coroutines: Introduction

> **In one line:** a coroutine is a lightweight, cancellable task that can **pause without blocking a thread**; you start one with a builder like `launch` inside a `CoroutineScope`.

**Module 7 · Errors & concurrency** · ⏱ 12 min · ⭐ Key lesson

## Why it matters
Android's main thread must never block, or the app freezes ("Application Not Responding"). Coroutines let you write network and database code top-to-bottom, like normal code, while the thread stays free.

## Blocking vs suspending
```kotlin
Thread.sleep(1000)   // blocks the thread — nobody else can use it
delay(1000)          // suspends the coroutine — the thread runs other work meanwhile
```
Thousands of coroutines can share a few threads:
```kotlin
runBlocking {
    repeat(50_000) {
        launch { delay(5_000); print(".") }   // 50k threads would crash; coroutines are fine
    }
}
```

## Builders: how coroutines start
| Builder | Returns | Use |
|---|---|---|
| `launch { }` | `Job` | fire-and-forget work (update UI, save) |
| `async { }` | `Deferred<T>` → `await()` | compute a value, often in parallel |
| `runBlocking { }` | the block's value | bridge from blocking code: `main()`, tests — **never** in Android UI code |
| `coroutineScope { }` | the block's value | group child coroutines inside a suspend function |

```kotlin
import kotlinx.coroutines.*

fun main() = runBlocking {
    val job = launch {
        delay(500)
        println("World")
    }
    println("Hello")
    job.join()           // wait for it (runBlocking would also wait)
}
// Hello
// World
```

## Structured concurrency
Every coroutine runs in a **scope**. A scope:
- waits for all its children before it completes;
- cancels all children when it is cancelled;
- gets cancelled if a child fails (for a normal `Job`).

On Android you use ready-made scopes tied to lifecycles:
```kotlin
class LessonViewModel(private val repo: LessonRepository) : ViewModel() {
    fun refresh() {
        viewModelScope.launch {              // cancelled when the ViewModel is cleared
            _state.value = UiState.Ready(repo.loadLessons())
        }
    }
}

lifecycleScope.launch { /* in an Activity / Fragment */ }
val scope = rememberCoroutineScope()     // in Compose
```

## Why not `GlobalScope`?
Older tutorials start coroutines with `GlobalScope.launch { while (true) { … } }`. Those coroutines are tied to nothing: they keep running after the screen closes, leak memory and cannot be cancelled together. The library marks `GlobalScope` as a *delicate API*. Use a lifecycle scope or one you create and cancel yourself.

## Dispatchers — which threads?
| Dispatcher | For |
|---|---|
| `Dispatchers.Main` | UI updates (Android main thread) |
| `Dispatchers.IO` | network, disk, database (blocking I/O) |
| `Dispatchers.Default` | CPU-heavy work: sorting, parsing, image processing |

Switch with `withContext` (details in [Dispatchers & context](assets/dispatcher_context.md)):
```kotlin
suspend fun loadAvatar(url: String): Bitmap = withContext(Dispatchers.IO) {
    URL(url).openStream().use(BitmapFactory::decodeStream)
}
```

## Parallel vs sequential
```kotlin
suspend fun longCompute(n: Long): Long { delay(n * 100); return n * 100 }

// Sequential: ~1000 + 2000 + 3000 = 6 s
val total1 = longCompute(10) + longCompute(20) + longCompute(30)

// Parallel: ~3 s — all three run at the same time
val total2 = coroutineScope {
    val a = async { longCompute(10) }
    val b = async { longCompute(20) }
    val c = async { longCompute(30) }
    a.await() + b.await() + c.await()
}
```

## Cancellation is cooperative
```kotlin
val job = scope.launch {
    while (isActive) { /* work */ }      // or call suspend functions like delay()
}
job.cancel()
```
Suspending functions from kotlinx.coroutines check for cancellation automatically; tight CPU loops must check `isActive` or call `ensureActive()`.

## Common mistakes
- `runBlocking` on the main thread → freezes the UI.
- `GlobalScope` for app work.
- Blocking calls (`Thread.sleep`, plain JDBC) inside `Dispatchers.Main`.
- Creating custom thread pools (`Executors.newFixedThreadPool(...).asCoroutineDispatcher()`) and forgetting to close them — the built-in dispatchers cover almost every case.

## Remember it
> **"Launch to do, Async to get, Scope to own, Dispatcher to place."**

## Mind map
```text
Coroutines
├── Suspend ≠ block (delay vs Thread.sleep)
├── Builders
│   ├── launch → Job
│   ├── async → Deferred.await()
│   ├── runBlocking → main/tests only
│   └── coroutineScope → group children
├── Scopes (structured concurrency)
│   ├── viewModelScope · lifecycleScope · rememberCoroutineScope
│   └── ❌ GlobalScope
├── Dispatchers: Main · IO · Default · withContext
├── Parallel with async · sequential by default
└── Cancellation: cooperative · isActive · CancellationException
```

## Practice
1. Print `"A"`, then after 1 s `"B"`, using `runBlocking`, `launch` and `delay`.
2. Load a user and their lessons **in parallel** inside a suspend function.

**Solution**
```kotlin
fun main() = runBlocking {
    launch { delay(1000); println("B") }
    println("A")
}

suspend fun loadHome(): Home = coroutineScope {
    val user = async { api.user() }
    val lessons = async { api.lessons() }
    Home(user.await(), lessons.await())
}
```

## Connects to
- Previous: [Exception handling](assets/exception_handling.md)
- Next: [Suspend functions](assets/suspend_functions.md)
- Later: [Coroutines (deep dive)](assets/coroutines.md), [Dispatchers & context](assets/dispatcher_context.md), [Flow](assets/flow.md)

## Reference
- Kotlin docs, *Coroutines basics*: https://kotlinlang.org/docs/coroutines-basics.html
- Android Developers, *Kotlin coroutines on Android*: https://developer.android.com/kotlin/coroutines
