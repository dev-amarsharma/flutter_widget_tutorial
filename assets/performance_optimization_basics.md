# Performance Basics

> **In one line:** keep each frame under ~16 ms (60 fps) by doing less work in `build`, rebuilding less, building lists lazily, keeping images small and moving heavy work off the UI thread – and always measure in profile mode first.

**Module 3 · Performance & release** · ⏱ 11 min · After: Debugging and DevTools, ListView

## Why it matters
Jank – stutter while scrolling or animating – makes an app feel cheap. Most Flutter performance problems come from a few common causes that are easy to fix once you can see them.

## Measure first
1. `flutter run --profile` on a **real device** (emulators and debug mode lie).
2. DevTools → **Performance**: red frames > 16 ms. Look at the **UI thread** (your Dart code: build/layout) vs **Raster thread** (GPU: painting, effects).
3. Turn on the performance overlay or the repaint rainbow to spot culprits.

## Top fixes
| Problem | Fix |
|---|---|
| Whole screen rebuilds on every tap | push state down; split widgets; `const` constructors |
| Large lists built at once | `ListView.builder` / slivers; `itemExtent` |
| Expensive work in `build` (sorting, parsing, formatting) | compute once in state/`initState` or a model; cache |
| Rebuilding on every `MediaQuery` change | `MediaQuery.sizeOf(context)` etc. |
| Big images decoded at full size | `cacheWidth`/`cacheHeight`, right-sized assets |
| `Opacity`/`ClipPath`/shadows animated every frame | `FadeTransition`, `AnimatedOpacity`; fewer save layers; `RepaintBoundary` |
| Heavy JSON / image processing | `Isolate.run` / `compute` |
| `setState` in an animation listener rebuilding a page | `AnimatedBuilder` with `child` |

## const and rebuild scope
```dart
// ❌ the whole page rebuilds every second
class Page extends StatefulWidget { … setState(() => _seconds++) … build: whole page }

// ✅ only the clock rebuilds
class Page extends StatelessWidget {
  const Page({super.key});
  @override
  Widget build(BuildContext context) => const Column(children: [Header(), Clock(), LessonList()]);
}
```

## Startup time
- Defer non-critical work (ads, analytics) until after the first frame.
- Avoid awaiting many plugins before `runApp`; show a lightweight first screen.
- Use deferred imports on the web for big features.

## App size
`flutter build appbundle --analyze-size`; shrink images (WebP), remove unused packages, and ship App Bundles so stores deliver only what each device needs.

## Common mistakes
- **Optimising without measuring.**
- **`shrinkWrap: true` + `NeverScrollableScrollPhysics` lists inside lists** – builds everything.
- **Using `GlobalKey`s everywhere** – costly; use them only when needed.

## Remember it
> **"Profile, then: less build, smaller rebuilds, lazy lists, small images, heavy work elsewhere."**

## Mind map
```text
Performance
├── Measure: profile mode · real device · DevTools Performance · overlay
├── Build: const · small widgets · no heavy work · xxxOf lookups
├── Lists: builder · slivers · itemExtent
├── Paint: avoid animated Opacity/clip · RepaintBoundary
├── Images: cacheWidth · right size · WebP
├── CPU: Isolate.run / compute
└── Startup & size: defer work · analyze-size · app bundles
```

## Practice
A list of 2,000 contacts sorts itself inside `build` on every keystroke of a search box. Name two fixes.

**Solution**
```text
1. Sort once when the data loads (store the sorted list in state) and only
   filter on keystrokes.
2. Use ListView.builder so only visible rows are built (and debounce the
   search input for ~250 ms).
```

## Connects to
- Next: [RepaintBoundary and Isolates](assets/repaintboundary.md)
- Before: [Pagination](assets/pagination_infinite_scroll.md).

## Reference
- Flutter docs, *Performance best practices*: https://docs.flutter.dev/perf/best-practices
