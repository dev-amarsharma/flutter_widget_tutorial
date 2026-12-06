# Images, Icons and Assets

> **In one line:** declare files under `assets:` in `pubspec.yaml`, then show them with `Image.asset`; load web images with `Image.network`; use `Icon` for vector icons.

**Module 4 · Content** · ⏱ 8 min · After: Container

## Why it matters
Logos, illustrations, avatars and dice faces are images. Wrong paths and missing pubspec entries are the #1 beginner error ("Unable to load asset").

## 1. Add files and declare them
```text
assets/
└── images/
    ├── dice-1.png
    └── logo.png
```
```yaml
flutter:
  assets:
    - assets/images/      # trailing slash = every file in the folder
```
Then **stop and re-run** the app (hot reload does not bundle new assets).

## 2. Show them
```dart
Image.asset(
  'assets/images/dice-1.png',
  width: 120,
  height: 120,
  fit: BoxFit.contain,          // cover · fill · fitWidth …
);

Image.network(
  'https://picsum.photos/400/200',
  loadingBuilder: (context, child, progress) =>
      progress == null ? child : const CircularProgressIndicator(),
  errorBuilder: (context, error, stack) => const Icon(Icons.broken_image),
);

const CircleAvatar(
  radius: 32,
  backgroundImage: AssetImage('assets/images/logo.png'),
);
```

## Resolution-aware images
Provide `2.0x/` and `3.0x/` sub-folders with the same file name; Flutter picks the best one for the device's pixel ratio.

## Icons
```dart
const Icon(Icons.favorite, color: Colors.pink, size: 28);
const Icon(Icons.school_outlined);          // Material icons
const Icon(CupertinoIcons.heart);           // iOS style (cupertino_icons)
```
Icons are fonts: they scale crisply and take a colour.

## Other assets
Read bundled text/JSON with `rootBundle.loadString('assets/data.json')` (this app loads its lessons that way). SVGs need the `flutter_svg` package.

## Common mistakes
- **Path mismatch**: `assets/image/` vs `assets/images/`, or wrong case on Linux/Android.
- **Indentation errors** under `assets:` in YAML.
- **Huge images** (4000px) shown at 100px – resize them or use `cacheWidth` to save memory.

## Remember it
> **"Folder → pubspec → restart → Image.asset."**

## Mind map
```text
Images
├── Assets: folder · pubspec assets: · full restart
├── Image.asset · Image.network (loading/error builders) · Image.file
├── fit: contain · cover · fill
├── AssetImage / NetworkImage for avatars & decorations
├── 2.0x / 3.0x variants
└── Icons: Icon(Icons.x) · CupertinoIcons
```

## Practice
Show the dice face for a value `n` (1–6) from `assets/images/dice-n.png`, 150px wide.

**Solution**
```dart
Image.asset('assets/images/dice-$n.png', width: 150);
```

## Connects to
- Next: [Buttons and Gestures](assets/buttons_gestures.md)
- Project: [Dice Roller](assets/project_dice_roller.md).

## Reference
- Flutter docs, *Adding assets and images*: https://docs.flutter.dev/ui/assets/assets-and-images
