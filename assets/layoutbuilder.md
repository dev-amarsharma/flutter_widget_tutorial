# LayoutBuilder

> **In one line:** `LayoutBuilder` gives you the parent's `BoxConstraints`, so a widget can choose a different layout depending on how much space *it* actually has.

**Module 1 · Responsive** · ⏱ 8 min · After: Constraints

## Why it matters
The same card might sit full-width on a phone, in a narrow sidebar on a tablet, or in a grid cell on desktop. Deciding by the widget's own space – not the screen – makes truly reusable components.

## Basic use
```dart
LayoutBuilder(
  builder: (context, constraints) {
    if (constraints.maxWidth >= 500) {
      return Row(children: const [
        Expanded(child: LessonImage()),
        SizedBox(width: 16),
        Expanded(child: LessonText()),
      ]);
    }
    return const Column(children: [LessonImage(), SizedBox(height: 12), LessonText()]);
  },
);
```

## What you get
| `constraints.` | Meaning |
|---|---|
| `maxWidth` / `maxHeight` | space available (may be `double.infinity`) |
| `minWidth` / `minHeight` | minimum the parent requires |
| `hasBoundedWidth` / `hasBoundedHeight` | false inside scrolling directions |
| `biggest` / `smallest` | as `Size` |

Inside a vertical `ListView`, `maxHeight` is infinite – check `hasBoundedHeight` before using it.

## LayoutBuilder vs MediaQuery
| Question | Use |
|---|---|
| How big is the whole window? Is the keyboard open? | MediaQuery |
| How much room does *this widget* have? | LayoutBuilder |

## Sizing children proportionally
```dart
LayoutBuilder(builder: (context, c) {
  final tile = (c.maxWidth - 3 * 12) / 4;     // 4 tiles, 3 gaps
  return Wrap(spacing: 12, runSpacing: 12, children: [
    for (final icon in icons) SizedBox.square(dimension: tile, child: Icon(icon)),
  ]);
});
```

## Common mistakes
- **Using `maxHeight` inside a scroll view** – it's infinite.
- **Heavy work in the builder** – it runs on every layout change (e.g. resizing a window).
- **Using it just to read screen size** – MediaQuery is simpler for that.

## Remember it
> **"Ask your box, not the screen."**

## Mind map
```text
LayoutBuilder
├── builder(context, BoxConstraints)
├── maxWidth/maxHeight · bounded? · biggest
├── Choose layout by space (Row vs Column, columns count)
├── vs MediaQuery: own box vs whole window
└── Related: OrientationBuilder · FractionallySizedBox · AspectRatio
```

## Practice
Show 1, 2 or 3 columns of cards for widths < 400, < 800 and ≥ 800.

**Solution**
```dart
LayoutBuilder(builder: (context, c) {
  final cols = c.maxWidth < 400 ? 1 : c.maxWidth < 800 ? 2 : 3;
  return GridView.count(crossAxisCount: cols, children: cards);
});
```

## Connects to
- Next: [Responsive and Adaptive Design](assets/responsive_design_basics.md)
- Before: [How Layout Works: Constraints](assets/layout_constraints.md).

## Reference
- API: LayoutBuilder – https://api.flutter.dev/flutter/widgets/LayoutBuilder-class.html
