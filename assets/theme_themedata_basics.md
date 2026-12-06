# Theme and ThemeData (Material 3)

> **In one line:** `ThemeData` defines colours, typography and component styles once; widgets read it with `Theme.of(context)` so the whole app stays consistent.

**Module 3 · App shell** · ⏱ 9 min · After: MaterialApp

## Why it matters
Hard-coded colours and font sizes scattered across screens make redesigns and dark mode painful. A theme gives you one place to change the look, and Material 3 can generate a full accessible palette from a single seed colour.

## Build a theme
```dart
final theme = ThemeData(
  colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF7C4DFF)),
  textTheme: const TextTheme(
    headlineMedium: TextStyle(fontWeight: FontWeight.w700),
  ),
  cardTheme: const CardThemeData(margin: EdgeInsets.all(8)),
  elevatedButtonTheme: ElevatedButtonThemeData(
    style: ElevatedButton.styleFrom(minimumSize: const Size.fromHeight(48)),
  ),
);
```

## Use it in widgets
```dart
@override
Widget build(BuildContext context) {
  final theme = Theme.of(context);
  final colors = theme.colorScheme;
  return Container(
    color: colors.primaryContainer,
    padding: const EdgeInsets.all(16),
    child: Text(
      'Level 3',
      style: theme.textTheme.titleLarge?.copyWith(color: colors.onPrimaryContainer),
    ),
  );
}
```
Pair colours: text on `primary` uses `onPrimary`, on `surface` uses `onSurface` – that keeps contrast right in light and dark mode.

## Local overrides
```dart
Theme(
  data: Theme.of(context).copyWith(
    colorScheme: Theme.of(context).colorScheme.copyWith(primary: Colors.orange),
  ),
  child: const ElevatedButton(onPressed: null, child: Text('Special')),
);
```

## Dark mode
Give `MaterialApp` both `theme` and `darkTheme` (seeded with `brightness: Brightness.dark`) and `themeMode: ThemeMode.system`.

## Common mistakes
- **`Colors.blue` everywhere.** Use `colorScheme.primary` etc.
- **Copying `TextStyle(fontSize: 22)`** into each screen instead of `textTheme.titleLarge`.
- **Using M2 names** like `accentColor` or `primarySwatch` – use `colorScheme` in Material 3.

## Remember it
> **"Seed once, read everywhere: `Theme.of(context)`."**

## Mind map
```text
ThemeData
├── colorScheme (fromSeed) → primary/onPrimary · surface/onSurface · …
├── textTheme → display · headline · title · body · label
├── component themes → card · elevatedButton · inputDecoration …
├── Read: Theme.of(context)
├── Override: Theme(data: copyWith(...))
└── Light + dark: theme · darkTheme · themeMode
```

## Practice
Give all `ElevatedButton`s rounded 12px corners via the theme.

**Solution**
```dart
ThemeData(
  elevatedButtonTheme: ElevatedButtonThemeData(
    style: ElevatedButton.styleFrom(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ),
  ),
);
```

## Connects to
- Next: [Text and Text Styles](assets/text.md)
- Later: [Responsive and Adaptive Design](assets/responsive_design_basics.md), [Accessibility](assets/accessibility.md) (contrast).

## Reference
- Flutter docs, *Themes*: https://docs.flutter.dev/cookbook/design/themes
- API: ColorScheme – https://api.flutter.dev/flutter/material/ColorScheme-class.html
