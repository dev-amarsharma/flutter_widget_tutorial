# Text and Text Styles

> **In one line:** `Text` shows a string in one style; `TextStyle` sets font, size, weight and colour; `Text.rich` mixes styles in one paragraph.

**Module 4 · Content** · ⏱ 7 min · After: StatelessWidget

## Why it matters
Text is most of any UI. Getting overflow, scaling and theming right makes apps readable on every phone and for every user.

## Basics
```dart
Text(
  'Learn Flutter one lesson at a time',
  style: Theme.of(context).textTheme.titleMedium,  // start from the theme
  textAlign: TextAlign.center,
  maxLines: 2,
  overflow: TextOverflow.ellipsis,                // … when too long
);
```

## TextStyle
```dart
const TextStyle(
  fontSize: 18,
  fontWeight: FontWeight.w600,
  fontStyle: FontStyle.italic,
  color: Colors.indigo,
  letterSpacing: 0.5,
  height: 1.4,                 // line height multiplier
  decoration: TextDecoration.underline,
);
```
Prefer `theme.textTheme.bodyLarge?.copyWith(color: ...)` over building styles from scratch.

## Mixed styles: Text.rich
```dart
Text.rich(
  TextSpan(
    text: 'You earned ',
    children: [
      TextSpan(text: '50 XP', style: TextStyle(fontWeight: FontWeight.bold)),
      TextSpan(text: ' today!'),
    ],
  ),
);
```
(`RichText` is the lower-level widget; `Text.rich` also respects the default style and text scaling.)

## Defaults and scaling
- `DefaultTextStyle` sets the style for all `Text` below it.
- Users can enlarge text in system settings; Flutter applies it through `MediaQuery.textScalerOf(context)`. Don't lock heights so tightly that larger text clips.
- Custom fonts: add files under `fonts:` in `pubspec.yaml`, or use the `google_fonts` package.

## Selectable text
`SelectableText('Copy me')` lets users select and copy.

## Common mistakes
- **Long text in a `Row` without `Expanded`** → yellow-black overflow stripes. Wrap the `Text` in `Expanded`/`Flexible`.
- **Fixed-height containers around text** that clip when the user scales fonts.
- **Hard-coded colours** that disappear in dark mode.

## Remember it
> **"Style from the theme, overflow with ellipsis, room for big fonts."**

## Mind map
```text
Text
├── Text(data, style, textAlign, maxLines, overflow)
├── TextStyle: size · weight · colour · height · spacing
├── Text.rich(TextSpan + children) – mixed styles
├── DefaultTextStyle · textTheme
└── Accessibility: text scaling · SelectableText
```

## Practice
Show "Score: 87" where only the number is bold and green.

**Solution**
```dart
Text.rich(
  TextSpan(
    text: 'Score: ',
    children: [
      TextSpan(
        text: '87',
        style: TextStyle(fontWeight: FontWeight.bold, color: Colors.green),
      ),
    ],
  ),
);
```

## Connects to
- Next: [Container, Padding and Decoration](assets/container.md)
- Before: [Strings and Interpolation](assets/strings_interpolation.md). Later: [Internationalization](assets/internationalization.md).

## Reference
- API: Text – https://api.flutter.dev/flutter/widgets/Text-class.html
