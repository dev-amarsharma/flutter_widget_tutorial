# Streams

> **In one line:** a `Stream<T>` delivers many values over time (plus errors and a "done" signal); you listen to it, or loop over it with `await for`.

**Module 1 · Async Dart** · ⏱ 11 min · After: Futures

## Why it matters
A Future is one value; many things are sequences: a timer, live Firestore data, a user's login state, text typed into a search box, BLoC states. Streams model them all.

## Listening
```dart
final ticks = Stream.periodic(const Duration(seconds: 1), (i) => i).take(5);

final sub = ticks.listen(
  (value) => print('tick $value'),
  onError: (e) => print('error $e'),
  onDone: () => print('done'),
);
// later: sub.cancel();   ← always cancel when you no longer need it
```

## await for
```dart
Future<int> sumOf(Stream<int> numbers) async {
  var sum = 0;
  await for (final n in numbers) {   // waits for each value
    sum += n;
  }
  return sum;                        // after the stream is done
}
```

## Creating streams
```dart
// async* generator
Stream<int> countdown(int from) async* {
  for (var i = from; i >= 0; i--) {
    await Future.delayed(const Duration(seconds: 1));
    yield i;                         // emit a value
  }
}

// StreamController – push values from anywhere
final controller = StreamController<String>.broadcast();
controller.stream.listen(print);
controller.add('hello');
await controller.close();            // close it when done
```

## Transforming
```dart
final evenSquares = Stream.fromIterable([1, 2, 3, 4])
    .where((n) => n.isEven)
    .map((n) => n * n);              // 4, 16
```
Also: `distinct()`, `take()`, `skip()`, `asyncMap()`, `expand()`.

## Single vs broadcast
| Single-subscription (default) | Broadcast |
|---|---|
| one listener, buffers until listened | many listeners, no buffering |
| file reads, HTTP bodies | events, UI notifications |

## Common mistakes
- **Never cancelling subscriptions** → memory leaks and `setState after dispose`. Cancel in `dispose`.
- **Listening twice to a single-subscription stream** → "Stream has already been listened to".
- **Forgetting to `close()` a StreamController**.

## Remember it
> **"Future = one parcel; Stream = a conveyor belt."**

## Mind map
```text
Stream<T>
├── Consume: listen(onData, onError, onDone) · await for
├── Subscription: pause · resume · cancel
├── Create: async* + yield · StreamController · Stream.periodic · fromIterable
├── Transform: map · where · distinct · asyncMap · take
└── Kinds: single-subscription · broadcast
```

## Practice
Write `Stream<String> typing(String word)` that emits the word letter by letter every 200 ms ("F", "Fl", "Flu"…).

**Solution**
```dart
Stream<String> typing(String word) async* {
  for (var i = 1; i <= word.length; i++) {
    await Future.delayed(const Duration(milliseconds: 200));
    yield word.substring(0, i);
  }
}
```

## Connects to
- Next: [FutureBuilder](assets/futurebuilder.md) → [StreamBuilder](assets/streambuilder.md)
- Later: [BLoC](assets/bloc_pattern.md), [Cloud Firestore](assets/cloud_firestore.md).

## Reference
- Dart docs, *Streams*: https://dart.dev/libraries/async/using-streams
