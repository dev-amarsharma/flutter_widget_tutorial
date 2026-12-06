# Futures and async/await

> **In one line:** a `Future<T>` is a value that arrives later; `await` pauses an `async` function until it arrives, without freezing the app.

**Module 1 · Async Dart** · ⏱ 11 min · After: Closures

## Why it matters
Network calls, database reads, file access and timers all take time. Dart runs your code on one thread with an **event loop**; futures let slow work happen without blocking frames, so the UI stays smooth.

## async / await
```dart
Future<String> fetchGreeting() async {
  await Future.delayed(const Duration(seconds: 1)); // pretend network
  return 'Hello from the server';
}

Future<void> main() async {
  print('Loading…');
  final greeting = await fetchGreeting();  // waits, doesn't block the loop
  print(greeting);
}
```
- An `async` function always returns a `Future` (`Future<void>` if nothing).
- `await` only works inside `async` functions.

## Errors
```dart
try {
  final user = await api.fetchUser(42);
  print(user.name);
} on TimeoutException {
  print('Too slow');
} catch (e) {
  print('Failed: $e');
}

final data = await api.fetchUser(42).timeout(const Duration(seconds: 10));
```

## Running futures together
```dart
// Sequential: ~2 s
final a = await loadLessons();
final b = await loadProgress();

// Parallel: ~1 s – start both, then wait for both
final (lessons, progress) = await (loadLessons(), loadProgress()).wait;
// or: final results = await Future.wait([loadLessons(), loadProgress()]);
```

## The event loop in one picture
```text
main() runs → schedules futures → returns
          ↓
Event loop: microtasks first, then events (I/O done, timers, taps, frames)
          ↓
Each completed future resumes the code after its await
```
Long **CPU** work (parsing a 5 MB JSON) still blocks the loop – move it to another isolate with `Isolate.run` (see [RepaintBoundary and Isolates](assets/repaintboundary.md)).

## then() style
`fetchGreeting().then((g) => print(g)).catchError(print);` works, but `async/await` reads top-to-bottom and is preferred.

## Common mistakes
- **Forgetting `await`** – you get `Instance of 'Future<String>'` instead of the string, and errors escape your `try`.
- **`await` in a loop when the calls are independent** – use `Future.wait`.
- **`async` functions in `setState` / `build`** – do the work outside and update state with the result.
- **Unawaited futures** silently failing – enable the `unawaited_futures` lint, or wrap with `unawaited(...)` on purpose.

## Remember it
> **"A Future is a receipt; await is waiting at the counter – while the shop keeps serving others."**

## Mind map
```text
Futures
├── Future<T>: value later (or error)
├── async function → returns Future
├── await: pause this function, not the app
├── Errors: try/catch around await · timeout
├── Many: Future.wait · (f1, f2).wait
├── then/catchError (older style)
└── CPU-heavy → Isolate.run
```

## Practice
1. Write `Future<int> countLessons()` that waits 500 ms and returns 87.
2. Load a user and their settings in parallel.

**Solution**
```dart
Future<int> countLessons() async {
  await Future.delayed(const Duration(milliseconds: 500));
  return 87;
}

final (user, settings) = await (api.user(), api.settings()).wait;
```

## Connects to
- Next: [Streams](assets/streams.md) → [FutureBuilder](assets/futurebuilder.md)
- Later: [HTTP Requests](assets/http_requests.md).

## Reference
- Dart docs, *Asynchronous programming*: https://dart.dev/libraries/async/async-await
- Dart docs, *Concurrency*: https://dart.dev/language/concurrency
