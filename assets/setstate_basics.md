# setState Basics

> **In one line:** `setState(() { ... })` runs your change and marks the State dirty, so Flutter calls `build` again on the next frame.

**Module 2 · Widgets & state** · ⏱ 8 min · After: StatefulWidget

## Why it matters
`setState` is the simplest and most common way to update the UI. Using it correctly – small, synchronous, only when mounted – avoids flicker, lost updates and "setState() called after dispose()" errors.

## How it works
```dart
void _roll() {
  setState(() {
    _diceValue = Random().nextInt(6) + 1; // 1. change the data
  });                                     // 2. mark dirty → 3. rebuild
}
```
The callback must be **synchronous**. Do slow work first, then call `setState` with the result:
```dart
Future<void> _load() async {
  setState(() => _loading = true);
  final lessons = await api.fetchLessons();  // async work outside
  if (!mounted) return;                      // widget may be gone
  setState(() {
    _lessons = lessons;
    _loading = false;
  });
}
```

## What gets rebuilt?
Only this `State`'s `build` and the widgets it returns. Keep stateful widgets **small and low** in the tree so a tap doesn't rebuild the whole screen.

## Rules of thumb
- Never call `setState` inside `build` (infinite rebuild loop).
- Never pass an `async` function to `setState`.
- Check `mounted` after any `await` before calling `setState`.
- Changing a list in place still needs `setState`: `setState(() => _items.add(x));`

## When setState is not enough
When two distant widgets need the same data, passing callbacks around gets painful. That's when you lift state up, use `InheritedWidget`, `ValueNotifier`, or a package like Provider – see the State Management track.

## Common mistakes
- **`setState(() async { ... })`** – Flutter throws: the callback returned a Future.
- **Calling `setState` after `dispose`** (e.g. a timer or response arrives late). Cancel timers in `dispose` and check `mounted`.
- **Putting the whole page in one State** so every keystroke rebuilds everything.

## Remember it
> **"Change, then shout."** setState is you shouting "I changed!" to Flutter.

## Mind map
```text
setState
├── setState(() { change }) → dirty → build next frame
├── Sync callback only; await outside
├── if (!mounted) return; after await
├── Scope: rebuilds this State's subtree
└── Outgrown? → lift state · ValueNotifier · Provider
```

## Practice
1. A stopwatch increments `_seconds` every second with `Timer.periodic`. Where do you cancel the timer?
2. What's wrong? `setState(() async { _data = await load(); });`

**Solution**
```dart
late final Timer _timer;

@override
void initState() {
  super.initState();
  _timer = Timer.periodic(const Duration(seconds: 1),
      (_) => setState(() => _seconds++));
}

@override
void dispose() {
  _timer.cancel();     // 1: here
  super.dispose();
}

// 2: the callback is async. Await first, then setState(() => _data = result).
```

## Connects to
- Next: [The State Lifecycle](assets/widget_lifecycle.md)
- Later: [Lifting State Up](assets/lifting_state_up.md), [ValueNotifier](assets/valuenotifier.md).

## Reference
- API: State.setState – https://api.flutter.dev/flutter/widgets/State/setState.html
