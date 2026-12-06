# Responsive and Adaptive Design

> **In one line:** *responsive* = the layout reflows for the available space; *adaptive* = the app adjusts to the device type and input (touch, mouse, keyboard, platform conventions).

**Module 1 · Responsive** · ⏱ 10 min · After: MediaQuery, LayoutBuilder

## Why it matters
Flutter runs on phones, tablets, foldables, web and desktop from one codebase. A layout that only works on a 390-px-wide phone wastes all of that.

## Breakpoints (Material 3 window size classes)
| Class | Width | Typical navigation |
|---|---|---|
| Compact | < 600 | `NavigationBar` at the bottom |
| Medium | 600–839 | `NavigationRail` on the side |
| Expanded | ≥ 840 | rail or drawer + two panes |

```dart
enum WindowSize { compact, medium, expanded }

WindowSize windowSizeOf(BuildContext context) {
  final w = MediaQuery.sizeOf(context).width;
  return w < 600 ? WindowSize.compact : w < 840 ? WindowSize.medium : WindowSize.expanded;
}
```

## Adaptive navigation shell
```dart
@override
Widget build(BuildContext context) {
  final size = windowSizeOf(context);
  const destinations = [
    (Icons.school, 'Learn'),
    (Icons.bar_chart, 'Progress'),
  ];
  final body = pages[_index];

  if (size == WindowSize.compact) {
    return Scaffold(
      body: body,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: [for (final (icon, label) in destinations) NavigationDestination(icon: Icon(icon), label: label)],
      ),
    );
  }
  return Scaffold(
    body: Row(children: [
      NavigationRail(
        selectedIndex: _index,
        extended: size == WindowSize.expanded,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: [for (final (icon, label) in destinations) NavigationRailDestination(icon: Icon(icon), label: Text(label))],
      ),
      const VerticalDivider(width: 1),
      Expanded(child: body),
    ]),
  );
}
```

## Responsive building blocks
- `Expanded`/`Flexible`, `Wrap`, max-extent grids → reflow without `if`s.
- `ConstrainedBox(constraints: BoxConstraints(maxWidth: 720))` → readable line length on big screens.
- `LayoutBuilder` → per-component decisions.
- `AspectRatio`, `FittedBox` → keep proportions.

## Adaptive touches
- `Switch.adaptive`, `Slider.adaptive`, `AlertDialog.adaptive`, `CircularProgressIndicator.adaptive` look native on iOS.
- Mouse/keyboard: hover states, `Tooltip`s, `Shortcuts`/`Actions`, visible scrollbars, `SelectionArea`.
- Check platform with `Theme.of(context).platform`, not `dart:io Platform` (which doesn't work on web).

## Common mistakes
- **Scaling everything by screen width** (fonts at `width * 0.05`) – breaks accessibility and looks huge on tablets.
- **Locking to portrait** to avoid the work – hurts tablet/foldable users (and large-screen app quality ratings).
- **Stretching text across a 1440-px window** – cap the content width.

## Remember it
> **"Reflow for space, adapt for device, cap the width."**

## Mind map
```text
Responsive & adaptive
├── Size classes: compact <600 · medium <840 · expanded
├── Navigation: NavigationBar → NavigationRail → two panes
├── Tools: Expanded · Wrap · grids · LayoutBuilder · max width
├── Adaptive widgets: .adaptive · hover · shortcuts · scrollbars
└── Avoid: width-scaled fonts · portrait lock · edge-to-edge text
```

## Practice
Centre a form and limit it to 480 px wide on big screens.

**Solution**
```dart
Center(
  child: ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 480),
    child: const SignUpForm(),
  ),
);
```

## Connects to
- Next: [Implicit Animations and Hero](assets/implicit_animations.md)
- Project: [Weather App](assets/project_weather_app.md).

## Reference
- Flutter docs, *Adaptive and responsive design*: https://docs.flutter.dev/ui/adaptive-responsive
- Material 3 window size classes: https://m3.material.io/foundations/layout/applying-layout/window-size-classes
