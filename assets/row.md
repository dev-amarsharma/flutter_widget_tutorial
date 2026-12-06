# Row

> **In one line:** `Row` lays out its children horizontally; `mainAxisAlignment` controls horizontal spacing, `crossAxisAlignment` vertical alignment.

**Module 2 · Lines & layers** · ⏱ 7 min · After: Constraints

## Why it matters
Icon + label, avatar + name, buttons side by side – rows are everywhere. Most "it doesn't fit" bugs are rows without flexible children.

## Basics
```dart
Row(
  mainAxisAlignment: MainAxisAlignment.spaceBetween, // horizontal
  crossAxisAlignment: CrossAxisAlignment.center,     // vertical
  children: [
    const Icon(Icons.star, color: Colors.amber),
    const SizedBox(width: 8),
    Expanded(                                         // takes the rest
      child: Text(lesson.title, overflow: TextOverflow.ellipsis),
    ),
    Text('${lesson.minutes} min'),
  ],
);
```

## Axes
```text
Row:  main axis ───────────▶ (horizontal)
      cross axis ▼ (vertical)
```
| `mainAxisAlignment` | Effect |
|---|---|
| `start` / `end` / `center` | pack children at one place |
| `spaceBetween` | first and last at the edges, equal gaps between |
| `spaceAround` | half gaps at the edges |
| `spaceEvenly` | equal gaps everywhere |

`mainAxisSize: MainAxisSize.min` makes the row only as wide as its children (useful inside buttons).

Flutter 3.27+ adds `spacing:` for a fixed gap between all children: `Row(spacing: 8, children: [...])`.

## How Row sizes children
1. Lays out non-flexible children with **unbounded width**.
2. Splits remaining space among `Expanded`/`Flexible` children by `flex`.
That's why a long `Text` without `Expanded` overflows: it was told "infinite width is fine".

## Common mistakes
- **Overflow stripes** from long text → `Expanded`/`Flexible` around the text.
- **`TextField` directly in a Row** → unbounded width error. Wrap in `Expanded`.
- **Expecting `crossAxisAlignment.stretch`** to work without a bounded height.

## Remember it
> **"Row runs right; main is along, cross is across."**

## Mind map
```text
Row
├── children (left → right, or RTL)
├── mainAxisAlignment: start · center · end · spaceBetween/Around/Evenly
├── crossAxisAlignment: start · center · end · stretch · baseline
├── mainAxisSize: max · min
├── spacing: gap between children
└── Flex: Expanded · Flexible · Spacer
```

## Practice
Build a list row: a 40px avatar, the title taking remaining space, and a chevron icon at the end.

**Solution**
```dart
Row(
  children: [
    const CircleAvatar(radius: 20),
    const SizedBox(width: 12),
    Expanded(child: Text(title, maxLines: 1, overflow: TextOverflow.ellipsis)),
    const Icon(Icons.chevron_right),
  ],
);
```

## Connects to
- Next: [Column](assets/column.md) → [Expanded, Flexible and Spacer](assets/expanded_flexible.md)

## Reference
- API: Row – https://api.flutter.dev/flutter/widgets/Row-class.html
