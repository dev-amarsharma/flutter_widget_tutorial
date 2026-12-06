# Expanded, Flexible and Spacer

> **In one line:** inside a `Row`, `Column` or `Flex`, `Expanded` makes a child fill its share of the leftover space, `Flexible` lets it be *up to* that share, and `Spacer` is empty space that expands.

**Module 2 · Lines & layers** · ⏱ 8 min · After: Row, Column

## Why it matters
This is the fix for most overflow errors and the tool for proportional layouts (sidebar 1/3, content 2/3) without hard-coding pixel sizes.

## Expanded and flex
```dart
Row(
  children: [
    Expanded(flex: 1, child: Container(color: Colors.indigo, height: 80)), // 1/3
    Expanded(flex: 2, child: Container(color: Colors.teal, height: 80)),   // 2/3
  ],
);
```
Leftover space is split by `flex` (default 1).

## Flexible: may be smaller
```dart
Row(
  children: [
    Flexible(child: Text(longTitle, overflow: TextOverflow.ellipsis)),
    const Icon(Icons.verified, size: 16),   // stays right next to the text
  ],
);
```
| | Expanded | Flexible (default) |
|---|---|---|
| `fit` | `FlexFit.tight` – must fill | `FlexFit.loose` – may be smaller |
| Short text | stretched space after it | as wide as the text |

`Expanded(child: x)` is exactly `Flexible(fit: FlexFit.tight, child: x)`.

## Spacer
```dart
Row(children: [
  const Text('Lessons'),
  const Spacer(),                 // pushes the next child to the end
  TextButton(onPressed: () {}, child: const Text('See all')),
]);
```

## Rules
- Only use them as **direct children** of `Row`, `Column` or `Flex`.
- They need a **bounded** main axis: an `Expanded` in a Column inside a `SingleChildScrollView` fails.
- `Wrap` is the alternative when items should flow onto the next line instead of shrinking.

## Common mistakes
- **`Expanded` inside a `Container` inside the Row** – it must be the direct child ("Incorrect use of ParentDataWidget").
- **Two `Expanded` text widgets** when one should stay compact – use `Flexible` for it.
- **Expecting `Spacer` in a `ListView`** – ListView is not a Flex.

## Remember it
> **"Expanded must fill, Flexible may fill, Spacer fills with nothing."**

## Mind map
```text
Flex children
├── Expanded → tight, fills share (flex)
├── Flexible → loose, up to share
├── Spacer → empty Expanded
├── flex: proportion of leftover space
└── Must be direct child of Row/Column/Flex with bounded main axis
```

## Practice
Make a 3-part progress bar: done (green) 3 parts, current (amber) 1 part, remaining (grey) 6 parts.

**Solution**
```dart
SizedBox(
  height: 8,
  child: Row(children: [
    Expanded(flex: 3, child: Container(color: Colors.green)),
    Expanded(flex: 1, child: Container(color: Colors.amber)),
    Expanded(flex: 6, child: Container(color: Colors.grey.shade300)),
  ]),
);
```

## Connects to
- Next: [Stack and Positioned](assets/stack_positioned.md)
- Later: [Responsive and Adaptive Design](assets/responsive_design_basics.md).

## Reference
- API: Expanded – https://api.flutter.dev/flutter/widgets/Expanded-class.html
- API: Flexible – https://api.flutter.dev/flutter/widgets/Flexible-class.html
