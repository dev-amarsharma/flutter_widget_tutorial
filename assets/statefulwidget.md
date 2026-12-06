# StatefulWidget

> **In one line:** a `StatefulWidget` is split in two: an immutable widget and a long-lived `State` object that holds data which changes while the widget is on screen.

**Module 2 · Widgets & state** · ⏱ 10 min · After: StatelessWidget

## Why it matters
Classic beginner bug (from the "Roll dice" example): the button's callback runs, the variable changes… but the image on screen doesn't. The UI only updates when Flutter is told to rebuild – that's what `State` and `setState` are for.

## Anatomy
```dart
class Counter extends StatefulWidget {
  const Counter({super.key, this.start = 0});
  final int start;                          // config from the parent

  @override
  State<Counter> createState() => _CounterState();
}

class _CounterState extends State<Counter> {
  late int _count = widget.start;           // state lives here

  void _increment() {
    setState(() => _count++);               // change + ask for rebuild
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text('Count: $_count'),
        ElevatedButton(onPressed: _increment, child: const Text('+1')),
      ],
    );
  }
}
```
- The widget creates its `State` via `createState()`.
- Inside `State`, read the widget's config with `widget.start`.
- The `State` object **survives** rebuilds of its parent; the widget object doesn't.

## Why two classes?
Widgets are immutable and recreated constantly. The `State` is attached to the element in the tree and kept, so your data isn't lost every time the parent rebuilds.

## Choosing
| Use Stateless when… | Use Stateful when… |
|---|---|
| it only shows inputs | it owns changing data (counter, toggle, form text) |
| the parent decides what to show | it needs `initState`/`dispose` (controllers, timers, streams) |

## Common mistakes
- **Changing a variable without `setState`** – the data changes but the screen doesn't.
- **Keeping state in the widget class** (`int count` on `Counter`) – it's lost on every rebuild and the field must be final anyway.
- **Making everything stateful.** Keep state as low and small as possible; see [Lifting State Up](assets/lifting_state_up.md).

## Remember it
> **"The widget is the label, the State is the box."** The label can be reprinted; the box keeps its contents.

## Mind map
```text
StatefulWidget
├── Widget part: immutable config · createState()
├── State<T> part: mutable fields · build() · widget.x
├── setState → mark dirty → build again
└── Lifecycle: initState · didUpdateWidget · dispose
```

## Practice
Build a `LikeButton` that toggles between an outlined and a filled heart.

**Solution**
```dart
class LikeButton extends StatefulWidget {
  const LikeButton({super.key});
  @override
  State<LikeButton> createState() => _LikeButtonState();
}

class _LikeButtonState extends State<LikeButton> {
  bool _liked = false;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      icon: Icon(_liked ? Icons.favorite : Icons.favorite_border),
      color: Colors.pink,
      onPressed: () => setState(() => _liked = !_liked),
    );
  }
}
```

## Connects to
- Next: [setState Basics](assets/setstate_basics.md) → [The State Lifecycle](assets/widget_lifecycle.md)
- Project: [Dice Roller](assets/project_dice_roller.md) uses exactly this pattern.

## Reference
- API: StatefulWidget – https://api.flutter.dev/flutter/widgets/StatefulWidget-class.html
