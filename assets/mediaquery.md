# MediaQuery

> **In one line:** `MediaQuery` describes the current screen: size, orientation, pixel density, safe-area padding, keyboard insets, text scale and accessibility settings.

**Module 1 · Responsive** · ⏱ 8 min · After: BuildContext Basics

## Why it matters
Notches, keyboards, landscape mode, giant fonts, dark mode, foldables – your layout must react to them. MediaQuery is where that information lives.

## Read only what you need
```dart
final size = MediaQuery.sizeOf(context);              // Size(width, height) in logical px
final padding = MediaQuery.paddingOf(context);        // notch / status bar
final keyboard = MediaQuery.viewInsetsOf(context).bottom; // keyboard height
final orientation = MediaQuery.orientationOf(context);
final textScaler = MediaQuery.textScalerOf(context);
final dark = MediaQuery.platformBrightnessOf(context) == Brightness.dark;
final reduceMotion = MediaQuery.disableAnimationsOf(context);
```
The `xxxOf` methods (Flutter 3.10+) make your widget rebuild **only** when that one property changes. `MediaQuery.of(context).size` rebuilds on *any* change (e.g. every keyboard animation frame).

## Logical pixels
Sizes are in **logical pixels** (dp): about 38 per centimetre on any device. Physical pixels = logical × `devicePixelRatio`. Design in logical pixels and never in physical ones.

## Examples
```dart
// Wider screens → two columns
final wide = MediaQuery.sizeOf(context).width >= 600;
return wide ? const TwoPaneLayout() : const SinglePaneLayout();

// Keep content above the keyboard
Padding(
  padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
  child: const ChatInput(),
);
```
`SafeArea(child: ...)` applies the safe padding for you.

## Screen vs available space
MediaQuery gives the **whole window**. A widget inside a side panel has less room – use [LayoutBuilder](assets/layoutbuilder.md) for *your* space.

## Common mistakes
- **`MediaQuery.of(context).size` everywhere** – causes extra rebuilds; use `sizeOf`.
- **Percentages of screen height for fonts** – breaks accessibility; respect `textScaler`.
- **Ignoring safe areas** – content under the notch or home indicator.

## Remember it
> **"MediaQuery knows the window; LayoutBuilder knows your box."**

## Mind map
```text
MediaQuery
├── sizeOf · orientationOf · devicePixelRatioOf
├── paddingOf (safe area) · viewInsetsOf (keyboard) · viewPaddingOf
├── textScalerOf · boldTextOf · disableAnimationsOf
├── platformBrightnessOf
├── Prefer xxxOf (fewer rebuilds)
└── SafeArea widget
```

## Practice
Show "Landscape" or "Portrait" and rebuild only when the orientation changes.

**Solution**
```dart
Text(MediaQuery.orientationOf(context) == Orientation.landscape ? 'Landscape' : 'Portrait');
```

## Connects to
- Next: [LayoutBuilder](assets/layoutbuilder.md) → [Responsive and Adaptive Design](assets/responsive_design_basics.md)

## Reference
- API: MediaQuery – https://api.flutter.dev/flutter/widgets/MediaQuery-class.html
