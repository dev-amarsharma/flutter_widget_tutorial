# BuildContext Basics

> **In one line:** `BuildContext` is a widget's location in the tree; you use it to look *up* the tree for themes, media info, navigators and providers.

**Module 2 · Widgets & state** · ⏱ 9 min · After: Widget Tree

## Why it matters
`Theme.of(context)`, `Navigator.of(context)`, `MediaQuery.sizeOf(context)`, `ScaffoldMessenger.of(context)` – all start from a context. Using the *wrong* context is behind many "No Scaffold found" or "Navigator operation requested with a context that does not include a Navigator" errors.

## What it is
Every widget's `build(BuildContext context)` receives its own context (actually its `Element`). Lookups go **upward** from that point:
```dart
@override
Widget build(BuildContext context) {
  final colors = Theme.of(context).colorScheme;   // nearest Theme above
  final width = MediaQuery.sizeOf(context).width; // screen size
  return TextButton(
    onPressed: () => Navigator.of(context).pop(),  // nearest Navigator
    child: Text('Back', style: TextStyle(color: colors.primary)),
  );
}
```

## The classic trap
```dart
Scaffold(
  body: ElevatedButton(
    // ❌ this `context` belongs to the widget that *created* the Scaffold,
    //    which is above it, so Scaffold.of(context) finds nothing.
    onPressed: () => Scaffold.of(context).openDrawer(),
    child: const Text('Menu'),
  ),
);
```
Fix with a `Builder` (gives a context *below* the Scaffold) or extract a widget:
```dart
body: Builder(
  builder: (innerContext) => ElevatedButton(
    onPressed: () => Scaffold.of(innerContext).openDrawer(),
    child: const Text('Menu'),
  ),
),
```

## Context after await
A context may be gone after an `await` (the user left the screen):
```dart
await saveLesson();
if (!context.mounted) return;   // State: if (!mounted) return;
Navigator.of(context).pop();
```

## of vs maybeOf
`Theme.of(context)` throws (in debug) if nothing is found; `maybeOf` returns `null`. Use `maybeOf` when the ancestor is optional.

## Common mistakes
- **Using the parent's context** to find something created in the same `build`.
- **Using a context after `await`** without checking `mounted`.
- **Storing a context in a global** to use later – it may be stale.

## Remember it
> **"Context is your address; `.of(context)` asks the neighbours above you."**

## Mind map
```text
BuildContext
├── = Element = position in the tree
├── Looks upward: Theme.of · MediaQuery · Navigator · ScaffoldMessenger · Provider
├── Wrong level? → Builder or extract a widget
├── After await → if (!context.mounted) return
└── of (must exist) vs maybeOf (nullable)
```

## Practice
Show a SnackBar from a button inside a Scaffold's body. Which context and which API?

**Solution**
```dart
ElevatedButton(
  onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
    const SnackBar(content: Text('Saved')),
  ),
  child: const Text('Save'),
);
// ScaffoldMessenger lives in MaterialApp, above any Scaffold, so the
// page's own context works here.
```

## Connects to
- Next: [MaterialApp](assets/materialapp.md)
- Later: [Navigator](assets/navigator_push_pop.md), [InheritedWidget](assets/inheritedwidget.md), [MediaQuery](assets/mediaquery.md).

## Reference
- API: BuildContext – https://api.flutter.dev/flutter/widgets/BuildContext-class.html
