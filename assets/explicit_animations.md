# Explicit Animations with AnimationController

> **In one line:** an `AnimationController` produces values from 0 to 1 on every frame; you control it (forward, reverse, repeat) and turn its value into motion with tweens, curves and transition widgets.

**Module 2 · Motion** · ⏱ 12 min · After: Implicit Animations, State Lifecycle

## Why it matters
Looping spinners, pulsing buttons, staggered entrances, gesture-driven motion – anything that repeats, chains or is controlled by the user needs an explicit animation.

## The pieces
```text
Ticker (one tick per frame, via vsync)
   ↓
AnimationController (0.0 → 1.0 over a duration)
   ↓ .drive(CurveTween) / .drive(Tween)
Animation<T> (e.g. 0.8 → 1.2 scale, Colors, Offsets)
   ↓
ScaleTransition / FadeTransition / AnimatedBuilder → widgets
```

## A pulsing heart
```dart
class PulsingHeart extends StatefulWidget {
  const PulsingHeart({super.key});
  @override
  State<PulsingHeart> createState() => _PulsingHeartState();
}

class _PulsingHeartState extends State<PulsingHeart>
    with SingleTickerProviderStateMixin {            // provides vsync
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 800),
  )..repeat(reverse: true);                          // start looping

  late final Animation<double> _scale = Tween(begin: 0.85, end: 1.15)
      .chain(CurveTween(curve: Curves.easeInOut))
      .animate(_controller);

  @override
  void dispose() {
    _controller.dispose();                           // stop the ticker
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ScaleTransition(
      scale: _scale,
      child: const Icon(Icons.favorite, color: Colors.pink, size: 64),
    );
  }
}
```
`vsync` pauses the ticker when the widget is off screen, saving battery. Use `TickerProviderStateMixin` if you have several controllers.

## Controlling it
```dart
_controller.forward();          // play to 1.0
_controller.reverse();          // back to 0.0
_controller.repeat();           // loop
_controller.stop();
_controller.value = 0.5;        // jump (e.g. from a drag gesture)
_controller.animateTo(1, curve: Curves.easeOut);
_controller.addStatusListener((s) { if (s.isCompleted) print('done'); });
```

## AnimatedBuilder for anything
```dart
AnimatedBuilder(
  animation: _controller,
  child: const FlutterLogo(size: 80),          // not rebuilt each frame
  builder: (context, child) => Transform.rotate(
    angle: _controller.value * 2 * 3.14159,
    child: child,
  ),
);
```

## Staggered animations
Use `Interval` curves so parts start at different times on one controller:
```dart
final fadeTitle = CurvedAnimation(parent: _controller, curve: const Interval(0.0, 0.5));
final slideButton = Tween(begin: const Offset(0, 0.3), end: Offset.zero)
    .animate(CurvedAnimation(parent: _controller, curve: const Interval(0.4, 1.0, curve: Curves.easeOut)));
```

## Implicit or explicit?
| Need | Use |
|---|---|
| value changes → animate once | implicit (`Animated…`) |
| loop, sequence, scrub, react to gestures | explicit (controller) |
| physics (fling, spring) | controller + `SpringSimulation` / `animateWith` |

Packages: `flutter_animate` (declarative effects), Rive / Lottie (designer-made animations).

## Common mistakes
- **Forgetting `dispose()`** → "Ticker was not disposed" error and leaks.
- **Creating the controller in `build`.**
- **Calling `setState` in a listener every frame** – use transition widgets or `AnimatedBuilder` instead.

## Remember it
> **"Controller counts 0→1, tween maps it, transition shows it, dispose ends it."**

## Mind map
```text
Explicit animation
├── vsync: SingleTickerProviderStateMixin
├── AnimationController(duration) · forward · reverse · repeat · value
├── Tween / CurveTween / Interval → Animation<T>
├── Show: ScaleTransition · FadeTransition · SlideTransition · AnimatedBuilder
├── Status listeners
└── dispose()!
```

## Practice
Make a "Shake" effect: when `shake()` is called, move a widget left-right quickly once.

**Solution**
```dart
late final _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 400));
void shake() => _c.forward(from: 0);

AnimatedBuilder(
  animation: _c,
  child: widget.child,
  builder: (context, child) => Transform.translate(
    offset: Offset(math.sin(_c.value * math.pi * 4) * 8, 0),  // import 'dart:math' as math;
    child: child,
  ),
);
```

## Connects to
- Next: [Internationalization](assets/internationalization.md)
- Before: [Abstract Classes, Interfaces and Mixins](assets/abstract_interfaces_mixins.md). Later: [RepaintBoundary](assets/repaintboundary.md).

## Reference
- Flutter docs, *Animations tutorial*: https://docs.flutter.dev/ui/animations/tutorial
