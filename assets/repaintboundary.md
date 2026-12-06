# RepaintBoundary and Isolates

> **In one line:** `RepaintBoundary` gives a subtree its own layer so it repaints separately; isolates run heavy Dart code in parallel so the UI thread stays free.

**Module 3 · Performance & release** · ⏱ 9 min · After: Performance Basics

## Why it matters
Two classic jank sources: something animating causes a big static area to repaint every frame, and CPU-heavy Dart code blocks frames. These two tools target exactly those.

## RepaintBoundary
```dart
Stack(children: [
  const RepaintBoundary(child: ComplexBackground()), // static & expensive: painted once
  RepaintBoundary(child: SpinningLoader(controller: _c)), // animates on its own layer
]);
```
- Without a boundary, a repaint of one child can repaint its siblings and parents in the same layer.
- Check with `debugRepaintRainbowEnabled = true` – areas that flash every frame are repainting.
- Flutter already adds boundaries around list items, routes and some widgets.

**Use it when** a frequently animating widget sits next to expensive static painting (charts, `CustomPaint`, blurred backgrounds). **Don't** sprinkle it everywhere – each layer costs memory and compositing time.

### Bonus: capture a widget as an image
```dart
final key = GlobalKey();
RepaintBoundary(key: key, child: const ShareCard());

final boundary = key.currentContext!.findRenderObject() as RenderRepaintBoundary;
final image = await boundary.toImage(pixelRatio: 3);   // e.g. to share a certificate
```

## Isolates: real parallel Dart
Dart code runs on one thread per **isolate**, and isolates don't share memory (no locks needed). `async/await` does **not** create a new thread.
```dart
// One-off heavy work (Dart 2.19+)
final lessons = await Isolate.run(() => parseLessons(hugeJsonString));

// Flutter helper (also works on web, where it runs on the main thread)
final sorted = await compute(sortContacts, contacts);
```
The function and its arguments are copied to the new isolate, so pass plain data, not widgets or `BuildContext`.

| Use isolates for | Don't bother for |
|---|---|
| parsing MBs of JSON, image filters, encryption, big sorts | a normal HTTP call (already async I/O) |
| anything that takes > ~16 ms of CPU | small JSON, simple maps |

Long-lived background workers: `Isolate.spawn` with `SendPort`/`ReceivePort` messaging.

## Common mistakes
- **Wrapping every widget** in `RepaintBoundary`.
- **Expecting `async` alone to remove jank** from CPU-heavy code.
- **Passing objects that can't be sent** (open sockets, UI objects) to an isolate.

## Remember it
> **"Boundaries split painting; isolates split thinking."**

## Mind map
```text
Advanced performance
├── RepaintBoundary: own layer · isolate animated parts · check with repaint rainbow
│   └── toImage() for screenshots/sharing
├── Isolates: separate memory · true parallelism
│   ├── Isolate.run · compute
│   └── Isolate.spawn + ports for long-lived workers
└── async ≠ parallel
```

## Practice
Move this to a background isolate: `final stats = computeStats(allQuizResults);` (takes ~200 ms).

**Solution**
```dart
final stats = await Isolate.run(() => computeStats(allQuizResults));
// computeStats must be a top-level/static function or a closure
// that only captures sendable data.
```

## Connects to
- Next: [Build, Sign and Release](assets/build_release_deploy.md)
- Before: [Explicit Animations](assets/explicit_animations.md).

## Reference
- API: RepaintBoundary – https://api.flutter.dev/flutter/widgets/RepaintBoundary-class.html
- Dart docs, *Isolates*: https://dart.dev/language/isolates
