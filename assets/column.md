# Column

> **In one line:** `Column` stacks children vertically; the main axis is vertical, the cross axis horizontal – the mirror image of `Row`.

**Module 2 · Lines & layers** · ⏱ 7 min · After: Constraints

## Why it matters
Forms, cards, profile headers and most screens are columns. Knowing when a Column must scroll (or must not contain an unbounded list) avoids the two most common layout crashes.

## Basics
```dart
Column(
  crossAxisAlignment: CrossAxisAlignment.start, // left-align children
  mainAxisSize: MainAxisSize.min,               // only as tall as needed
  children: [
    Text('Dart Foundations', style: Theme.of(context).textTheme.titleLarge),
    const SizedBox(height: 4),
    const Text('16 lessons · beginner'),
    const SizedBox(height: 12),
    FilledButton(onPressed: () {}, child: const Text('Continue')),
  ],
);
```

## Axes
```text
Column: main axis ▼ (vertical)
        cross axis ──▶ (horizontal)
```
`CrossAxisAlignment.stretch` makes every child full width – handy for buttons in a form.

## Column vs ListView
| Column | ListView |
|---|---|
| doesn't scroll | scrolls |
| builds all children | can build lazily (`ListView.builder`) |
| for a few fixed items | for long or unknown-length content |

Need a short form that might not fit on small phones? Wrap the Column in `SingleChildScrollView`:
```dart
SingleChildScrollView(
  padding: const EdgeInsets.all(16),
  child: Column(children: formFields),
);
```

## Column inside Column / with lists
- A `ListView` (or any scrollable) inside a `Column` needs bounds: `Expanded(child: ListView(...))`.
- An `Expanded` inside a Column inside a `SingleChildScrollView` doesn't work – there's no finite height to expand into.

## Common mistakes
- **"Bottom overflowed by N pixels"** when the keyboard opens → make it scrollable.
- **ListView in Column without `Expanded`** → unbounded height error.
- **Centering children with `Center` each** instead of `crossAxisAlignment: CrossAxisAlignment.center`.

## Remember it
> **"Column climbs down; if it might not fit, let it scroll."**

## Mind map
```text
Column
├── children (top → bottom)
├── mainAxisAlignment (vertical) · crossAxisAlignment (horizontal)
├── mainAxisSize: max · min
├── Not scrollable → SingleChildScrollView or ListView
└── Lists inside → Expanded(child: ListView)
```

## Practice
A login screen with two text fields and a full-width button must not overflow when the keyboard opens. Sketch the structure.

**Solution**
```dart
Scaffold(
  body: SingleChildScrollView(
    padding: const EdgeInsets.all(24),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: const [
        TextField(decoration: InputDecoration(labelText: 'Email')),
        SizedBox(height: 12),
        TextField(obscureText: true, decoration: InputDecoration(labelText: 'Password')),
        SizedBox(height: 24),
        FilledButton(onPressed: null, child: Text('Sign in')),
      ],
    ),
  ),
);
```

## Connects to
- Next: [Expanded, Flexible and Spacer](assets/expanded_flexible.md)
- Later: [ListView](assets/listview.md).

## Reference
- API: Column – https://api.flutter.dev/flutter/widgets/Column-class.html
