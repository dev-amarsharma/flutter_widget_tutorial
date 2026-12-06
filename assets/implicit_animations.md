# Implicit Animations and Hero

> **In one line:** implicit animations (`AnimatedContainer`, `AnimatedOpacity`, `AnimatedSwitcher`, `TweenAnimationBuilder`…) animate automatically whenever you change a property; `Hero` flies a widget between two screens.

**Module 2 · Motion** · ⏱ 9 min · After: setState Basics

## Why it matters
Small motion explains what changed: a card expanding, a button fading in, an image flying into its detail page. Implicit animations give you that with one extra word and a `duration`.

## AnimatedContainer
```dart
bool _selected = false;

GestureDetector(
  onTap: () => setState(() => _selected = !_selected),
  child: AnimatedContainer(
    duration: const Duration(milliseconds: 300),
    curve: Curves.easeOutCubic,
    width: _selected ? 200 : 120,
    height: 120,
    decoration: BoxDecoration(
      color: _selected ? Colors.teal : Colors.grey,
      borderRadius: BorderRadius.circular(_selected ? 32 : 12),
    ),
  ),
);
```
Change the values in `setState`; Flutter tweens from old to new.

## The family
| Widget | Animates |
|---|---|
| `AnimatedOpacity` | fade in/out |
| `AnimatedAlign` / `AnimatedPositioned` | position (in `Stack` for Positioned) |
| `AnimatedPadding`, `AnimatedScale`, `AnimatedRotation`, `AnimatedSlide` | the obvious |
| `AnimatedDefaultTextStyle` | text style |
| `AnimatedCrossFade` | between two children |
| `AnimatedSwitcher` | when its child changes (give each child a different `key`) |

```dart
AnimatedSwitcher(
  duration: const Duration(milliseconds: 250),
  transitionBuilder: (child, anim) => ScaleTransition(scale: anim, child: child),
  child: Text('$_score', key: ValueKey(_score)),   // new key → animate
);
```

## TweenAnimationBuilder – animate any value
```dart
TweenAnimationBuilder<double>(
  tween: Tween(begin: 0, end: progress),           // animates when `end` changes
  duration: const Duration(milliseconds: 600),
  builder: (context, value, _) => LinearProgressIndicator(value: value),
);
```

## Hero transitions
```dart
// list screen
Hero(tag: 'lesson-${lesson.id}', child: Image.asset(lesson.image));
// detail screen
Hero(tag: 'lesson-${lesson.id}', child: Image.asset(lesson.image, height: 240));
```
Same `tag` on both screens; push with `Navigator` and the image flies.

## Good motion
- 150–300 ms for small changes, ~400 ms for big ones.
- Ease-out (`Curves.easeOutCubic`) for things entering; ease-in for leaving.
- Respect `MediaQuery.disableAnimationsOf(context)` (reduce motion).

## Common mistakes
- **AnimatedSwitcher without changing keys** – same type and key means no animation.
- **Duplicate Hero tags** on one screen → assertion error.
- **Animating layout every frame in long lists** – keep animations local.

## Remember it
> **"Change the value, Flutter fills the frames."**

## Mind map
```text
Implicit animations
├── Animated*: Container · Opacity · Align · Positioned · Padding · Scale · Rotation
├── AnimatedSwitcher (keys!) · AnimatedCrossFade
├── TweenAnimationBuilder<T> (any value)
├── duration + curve
├── Hero(tag) between routes
└── Respect reduce-motion
```

## Practice
Fade a "Saved ✓" label in for 2 seconds after saving.

**Solution**
```dart
bool _showSaved = false;

Future<void> _save() async {
  await repo.save();
  if (!mounted) return;
  setState(() => _showSaved = true);
  await Future.delayed(const Duration(seconds: 2));
  if (mounted) setState(() => _showSaved = false);
}

AnimatedOpacity(
  opacity: _showSaved ? 1 : 0,
  duration: const Duration(milliseconds: 250),
  child: const Text('Saved ✓'),
);
```

## Connects to
- Next: [Explicit Animations with AnimationController](assets/explicit_animations.md)
- Before: [Stack and Positioned](assets/stack_positioned.md).

## Reference
- Flutter docs, *Implicit animations*: https://docs.flutter.dev/ui/animations/implicit-animations
- Flutter docs, *Hero animations*: https://docs.flutter.dev/ui/animations/hero-animations
