# Buttons and Gestures

> **In one line:** Material buttons (`FilledButton`, `ElevatedButton`, `OutlinedButton`, `TextButton`, `IconButton`) handle taps with feedback; `GestureDetector` and `InkWell` add taps, long presses, drags and more to any widget.

**Module 4 · Content** · ⏱ 9 min · After: StatefulWidget

## Why it matters
Interaction is what makes an app an app. Picking the right button shows importance; gestures let cards, images and custom shapes respond to touch.

## Buttons by importance
```dart
FilledButton(onPressed: _start, child: const Text('Start lesson'));   // main action
ElevatedButton(onPressed: _save, child: const Text('Save'));
OutlinedButton(onPressed: _skip, child: const Text('Skip'));
TextButton(onPressed: _later, child: const Text('Later'));            // least emphasis
IconButton(onPressed: _share, icon: const Icon(Icons.share), tooltip: 'Share');
FilledButton.icon(onPressed: _play, icon: const Icon(Icons.play_arrow), label: const Text('Play'));
```
`onPressed: null` **disables** the button (greyed out) – use it while a form is invalid or a request is running.

## Styling
```dart
ElevatedButton(
  style: ElevatedButton.styleFrom(
    backgroundColor: Colors.teal,
    foregroundColor: Colors.white,
    minimumSize: const Size(160, 48),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
  ),
  onPressed: _roll,
  child: const Text('Roll'),
);
```

## Gestures on anything
```dart
GestureDetector(
  onTap: () => print('tap'),
  onDoubleTap: () => print('double'),
  onLongPress: () => print('long press'),
  onPanUpdate: (d) => setState(() => _offset += d.delta), // drag
  child: const FlutterLogo(size: 80),
);

InkWell(                                      // tap + Material ripple
  onTap: _open,
  borderRadius: BorderRadius.circular(12),
  child: const Padding(padding: EdgeInsets.all(16), child: Text('Open')),
);
```
`InkWell` needs a `Material` ancestor (a `Card` or `Scaffold` provides one) to show the ripple.

## Gesture arena (short)
When several detectors overlap, Flutter's **gesture arena** decides the winner (e.g. a vertical drag beats a tap once the finger moves). Specialised widgets – `Dismissible`, `Draggable`, `InteractiveViewer` – handle common swipe/drag/zoom cases for you.

## Common mistakes
- **Tiny tap targets.** Keep at least 48×48 logical pixels.
- **IconButton without `tooltip`** – screen readers announce nothing useful.
- **`onPressed: _submit()`** – calls it during build. Pass `_submit`.

## Remember it
> **"Filled for the main thing, Text for the small thing, null to disable."**

## Mind map
```text
Interaction
├── Buttons: Filled · Elevated · Outlined · Text · Icon · FAB
│   ├── onPressed (null = disabled)
│   └── styleFrom(...)
├── GestureDetector: tap · doubleTap · longPress · pan · scale
├── InkWell: tap + ripple (needs Material)
└── Ready-made: Dismissible · Draggable · InteractiveViewer
```

## Practice
Make a card that counts long presses and shows the count.

**Solution**
```dart
int _presses = 0;

Card(
  child: InkWell(
    onLongPress: () => setState(() => _presses++),
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Text('Long-pressed $_presses times'),
    ),
  ),
);
```

## Connects to
- Next track: [How Layout Works: Constraints](assets/layout_constraints.md)
- Before: [Closures and Higher-Order Functions](assets/closures_higher_order.md). Later: [Accessibility](assets/accessibility.md).

## Reference
- Flutter docs, *Gestures*: https://docs.flutter.dev/ui/interactivity/gestures
- Material 3 buttons: https://m3.material.io/components/all-buttons
