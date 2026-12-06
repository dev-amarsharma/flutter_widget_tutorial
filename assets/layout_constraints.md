# How Layout Works: Constraints

> **In one line:** constraints go down, sizes go up, the parent sets the position. A widget can only choose a size *within* the min/max its parent allows.

**Module 1 · Rules** · ⏱ 10 min · After: Container

## Why it matters
"Why is my Container not 300 wide?", "RenderFlex overflowed by 42 pixels", "Vertical viewport was given unbounded height" – every one of these is explained by this single rule. Learn it once and layout stops being guesswork.

## The rule
```text
Parent ──(BoxConstraints: min/max width & height)──▶ Child
Parent ◀──────────────(chosen Size)────────────────── Child
Parent decides the child's position (Offset)
```
1. The parent tells each child: "be between *minW–maxW* and *minH–maxH*".
2. The child picks a size inside that range (and lays out its own children the same way).
3. The parent positions the child. **A child doesn't know where it is.**

## Tight vs loose
| | Meaning | Example |
|---|---|---|
| **Tight** | min == max, size is forced | the screen forces the root to fill it; `SizedBox.expand` |
| **Loose** | min = 0, child may be smaller | `Center` loosens: child can be any size up to the max |
| **Unbounded** | max = infinity | children of `Row` (width) / `Column` and `ListView` (main axis) |

## Examples
```dart
// The screen gives tight constraints → this fills the screen, 100 is ignored.
Container(width: 100, height: 100, color: Colors.red);

// Center loosens them → now it really is 100×100.
Center(child: Container(width: 100, height: 100, color: Colors.red));

// ConstrainedBox can only tighten within what the parent allows.
ConstrainedBox(
  constraints: const BoxConstraints(maxWidth: 400),
  child: const TextField(),
);
```

## Classic errors decoded
- **"RenderFlex overflowed"**: Row/Column children want more than the available space → use `Expanded`/`Flexible`, wrap text, or scroll.
- **"Vertical viewport was given unbounded height"**: a `ListView` inside a `Column` gets infinite height → wrap it in `Expanded` (or give it a fixed height).
- **"BoxConstraints forces an infinite width"**: something like `TextField` inside a `Row` with no width limit → wrap it in `Expanded`.

## See constraints live
`LayoutBuilder` hands you the constraints: `LayoutBuilder(builder: (context, c) => Text('${c.maxWidth}'))`. Flutter DevTools' Layout Explorer shows them visually.

## Common mistakes
- **Thinking `width:` is a command.** It's a wish; the parent's constraints win.
- **Putting scrollables inside scrollables** without bounding them.
- **Using `double.infinity` for size** inside an unbounded parent – there's no maximum to fill.

## Remember it
> **"Constraints go down. Sizes go up. Parent sets position."**

## Mind map
```text
Layout
├── Constraints down: min/max width & height
├── Sizes up: child picks within range
├── Parent positions child
├── Kinds: tight · loose · unbounded
└── Errors: overflow → Expanded/scroll · unbounded viewport → Expanded/height
```

## Practice
Why does this crash, and how do you fix it?
```dart
Column(children: [const Text('Lessons'), ListView(children: items)]);
```

**Solution**
```dart
// The Column gives its children unbounded height; ListView wants to be
// as tall as possible → infinite. Give it the remaining space:
Column(children: [
  const Text('Lessons'),
  Expanded(child: ListView(children: items)),
]);
```

## Connects to
- Next: [Row](assets/row.md) and [Column](assets/column.md)
- Later: [LayoutBuilder](assets/layoutbuilder.md) reads these constraints for responsive UI.

## Reference
- Flutter docs, *Understanding constraints*: https://docs.flutter.dev/ui/layout/constraints
