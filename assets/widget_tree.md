# Everything is a Widget: the Widget Tree

> **In one line:** a widget is an immutable description of part of the UI; widgets nest into a tree, and Flutter turns that tree into elements and render objects that paint the screen.

**Module 2 · Widgets & state** · ⏱ 9 min · After: main() and runApp()

## Why it matters
Layout, padding, alignment, gestures, themes – all are widgets. Once you see a screen as a tree, any design becomes "which widgets, nested how?".

## Reading a tree
```dart
MaterialApp(
  home: Scaffold(
    appBar: AppBar(title: const Text('Dice')),
    body: Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Image.asset('assets/dice-1.png', width: 120),
          ElevatedButton(onPressed: () {}, child: const Text('Roll')),
        ],
      ),
    ),
  ),
);
```
```text
MaterialApp
└── Scaffold
    ├── AppBar → Text
    └── Center → Column
                 ├── Image
                 └── ElevatedButton → Text
```
`child` takes one widget; `children` takes a list.

## Three trees
| Tree | What | Lifetime |
|---|---|---|
| **Widget** | your configuration (cheap, immutable) | rebuilt often |
| **Element** | a widget's place in the tree, holds `State` | kept across rebuilds |
| **RenderObject** | size, position, painting | kept and updated |

When you rebuild, Flutter compares new widgets with old ones (same type and key?) and only updates what changed. That's why rebuilding is cheap.

## Kinds of widgets
- **Layout**: `Row`, `Column`, `Stack`, `Padding`, `Center`, `Expanded`.
- **Visible**: `Text`, `Image`, `Icon`, `Container`.
- **Interaction**: `GestureDetector`, `ElevatedButton`, `TextField`.
- **Platform style**: Material (`MaterialApp`) and Cupertino (`CupertinoApp`).
- **State holders**: `StatelessWidget`, `StatefulWidget`, `InheritedWidget`.

## Extract widgets
Huge `build` methods are hard to read. Move a sub-tree into its own `StatelessWidget` – it can then be `const` and rebuild on its own. Prefer widget classes over helper methods returning widgets.

## Common mistakes
- **One 300-line `build` method.** Split it into named widgets.
- **Thinking rebuilding is expensive.** Creating widgets is cheap; avoid heavy *work* in `build` instead.
- **Forgetting commas** after each child: the formatter (`dart format`) then can't lay out the tree.

## Remember it
> **"Widgets are blueprints, elements are the building site, render objects are the bricks."**

## Mind map
```text
Widget tree
├── Widget = immutable config
├── child (one) · children (many)
├── Three trees: Widget → Element → RenderObject
├── Kinds: layout · visible · interaction · state holders
└── Tip: extract small widgets, add trailing commas
```

## Practice
Draw the tree (text) for: a screen with an AppBar titled "Profile" and a body showing a centred column with a circle avatar and a name.

**Solution**
```text
Scaffold
├── AppBar → Text('Profile')
└── Center → Column
             ├── CircleAvatar
             └── Text(name)
```

## Connects to
- Next: [StatelessWidget](assets/statelesswidget.md) → [StatefulWidget](assets/statefulwidget.md)
- Later: [BuildContext](assets/buildcontext_basics.md) is your element's handle in the tree.

## Reference
- Flutter docs, *Introduction to widgets*: https://docs.flutter.dev/ui
- Flutter docs, *Inside Flutter*: https://docs.flutter.dev/resources/inside-flutter
