# Stack and Positioned

> **In one line:** `Stack` paints children on top of each other; `Positioned` pins a child to the stack's edges; `Align` places one by alignment.

**Module 2 · Lines & layers** · ⏱ 8 min · After: Expanded and Flexible

## Why it matters
Badges on icons, text over images, floating "PRO" labels, progress rings with a number in the middle – all overlaps are Stacks.

## Basics
```dart
Stack(
  clipBehavior: Clip.none,                // allow the badge to stick out
  children: [
    const CircleAvatar(radius: 32, backgroundImage: AssetImage('assets/images/me.png')),
    Positioned(
      right: -4,
      top: -4,
      child: Container(
        padding: const EdgeInsets.all(4),
        decoration: const BoxDecoration(color: Colors.red, shape: BoxShape.circle),
        child: const Text('3', style: TextStyle(color: Colors.white, fontSize: 12)),
      ),
    ),
  ],
);
```
Children are painted **in order**: the last one is on top.

## Text over an image
```dart
Stack(
  children: [
    Image.asset('assets/images/cover.jpg', fit: BoxFit.cover),
    const Positioned.fill(                          // covers the whole stack
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter, end: Alignment.bottomCenter,
            colors: [Colors.transparent, Colors.black54],
          ),
        ),
      ),
    ),
    const Positioned(
      left: 16, bottom: 16,
      child: Text('Flutter Basics', style: TextStyle(color: Colors.white, fontSize: 22)),
    ),
  ],
);
```

## How a Stack sizes itself
- **Non-positioned** children decide the stack's size (it's as big as the biggest one).
- **Positioned** children don't affect the size.
- `alignment:` places the non-positioned children (default top-left / `AlignmentDirectional.topStart`).
- `fit: StackFit.expand` makes non-positioned children fill the stack.

## Related widgets
- `Align(alignment: Alignment.bottomRight, child: ...)` – position by fraction.
- `IndexedStack` – shows only one child at a time but keeps all alive (tab bodies).
- `AnimatedPositioned` – animates position changes (see [Implicit Animations](assets/implicit_animations.md)).

## Common mistakes
- **A Stack with only Positioned children** and no size → it collapses. Give it a size or one non-positioned child.
- **Badge cut off** at the edge → `clipBehavior: Clip.none`.
- **Positioned outside a Stack** → "Incorrect use of ParentDataWidget".

## Remember it
> **"Stack = layers of paper; the last sheet is on top; Positioned pins it."**

## Mind map
```text
Stack
├── children painted in order (last on top)
├── Size from non-positioned children
├── Positioned(left/top/right/bottom/width/height) · Positioned.fill
├── alignment · fit · clipBehavior
└── Relatives: Align · IndexedStack · AnimatedPositioned
```

## Practice
Put a "PRO" label in the top-right corner of a 160×100 card.

**Solution**
```dart
SizedBox(
  width: 160,
  height: 100,
  child: Stack(children: [
    const Positioned.fill(child: Card()),
    Positioned(
      top: 8,
      right: 8,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        color: Colors.amber,
        child: const Text('PRO'),
      ),
    ),
  ]),
);
```

## Connects to
- Next: [ListView](assets/listview.md)
- Later: [Implicit Animations](assets/implicit_animations.md) (`AnimatedPositioned`).

## Reference
- API: Stack – https://api.flutter.dev/flutter/widgets/Stack-class.html
