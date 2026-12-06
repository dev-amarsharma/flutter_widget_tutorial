# Container, Padding and Decoration

> **In one line:** `Container` is a convenience box that combines padding, margin, size, alignment and decoration (colour, border, radius, shadow, gradient) around one child.

**Module 4 · Content** · ⏱ 8 min · After: Text

## Why it matters
Cards, chips, badges and coloured panels are boxes. Knowing `Container` – and the smaller single-purpose widgets it is made of – lets you build any box shape cleanly.

## Container in one example
```dart
Container(
  width: 220,
  margin: const EdgeInsets.all(12),               // space outside
  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12), // inside
  alignment: Alignment.centerLeft,
  decoration: BoxDecoration(
    color: Colors.indigo.shade50,
    borderRadius: BorderRadius.circular(16),
    border: Border.all(color: Colors.indigo),
    boxShadow: const [BoxShadow(blurRadius: 8, color: Colors.black26)],
  ),
  child: const Text('Lesson 1'),
);
```
Give `color` **or** `decoration.color`, never both (assertion error).

## EdgeInsets
```dart
EdgeInsets.all(8)
EdgeInsets.symmetric(horizontal: 16, vertical: 8)
EdgeInsets.only(left: 8, top: 4)
EdgeInsets.fromLTRB(16, 8, 16, 0)
```

## Gradients and shapes
```dart
BoxDecoration(
  gradient: const LinearGradient(colors: [Colors.purple, Colors.blue]),
  shape: BoxShape.circle,       // or borderRadius for rounded rectangles
);
```
To clip a child (e.g. an image) to rounded corners use `ClipRRect(borderRadius: ..., child: ...)`.

## Smaller widgets are often better
| Need only… | Use |
|---|---|
| spacing | `Padding` |
| fixed size / gap | `SizedBox(width: 8)` |
| centring | `Center` / `Align` |
| background + border | `DecoratedBox` |
| material surface with elevation & ink | `Card`, `Material` |

`const SizedBox(height: 12)` between widgets is the idiomatic gap.

## How Container sizes itself
No child and no size → as big as allowed. With a child → wraps the child (plus padding). `width`/`height` are requests the parent's constraints may override – see [Constraints](assets/layout_constraints.md).

## Common mistakes
- **`color` and `decoration` together** → assertion error.
- **Using a Container just for spacing** – `SizedBox`/`Padding` are clearer and can be `const`.
- **Expecting `width: 300` to win inside a tight parent** – constraints decide.

## Remember it
> **"Margin outside, padding inside, decoration paints the box."**

## Mind map
```text
Container
├── margin (outside) · padding (inside)
├── width · height · constraints · alignment
├── decoration: BoxDecoration
│   ├── color · gradient · image
│   ├── border · borderRadius · shape
│   └── boxShadow
└── Lighter: Padding · SizedBox · Align · DecoratedBox · Card
```

## Practice
Make a circular avatar placeholder: 64×64, purple gradient, white initial "A" centred.

**Solution**
```dart
Container(
  width: 64,
  height: 64,
  alignment: Alignment.center,
  decoration: const BoxDecoration(
    shape: BoxShape.circle,
    gradient: LinearGradient(colors: [Colors.deepPurple, Colors.purpleAccent]),
  ),
  child: const Text('A', style: TextStyle(color: Colors.white, fontSize: 24)),
);
```

## Connects to
- Next: [Images, Icons and Assets](assets/images_assets.md)
- Then: [How Layout Works: Constraints](assets/layout_constraints.md).

## Reference
- API: Container – https://api.flutter.dev/flutter/widgets/Container-class.html
