# GridView

> **In one line:** `GridView` scrolls items in a 2D grid; a *delegate* decides the columns, either a fixed count or a maximum tile width.

**Module 3 · Scrolling** · ⏱ 8 min · After: ListView

## Why it matters
Photo galleries, product catalogs, dashboards and category tiles are grids. Using a max-extent delegate makes the grid responsive for free.

## Fixed number of columns
```dart
GridView.count(
  crossAxisCount: 2,           // 2 columns
  mainAxisSpacing: 12,
  crossAxisSpacing: 12,
  padding: const EdgeInsets.all(12),
  childAspectRatio: 3 / 2,     // width / height of each tile
  children: [for (final c in categories) CategoryTile(c)],
);
```

## Lazy and responsive
```dart
GridView.builder(
  padding: const EdgeInsets.all(12),
  gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
    maxCrossAxisExtent: 180,   // as many 180px-ish columns as fit
    mainAxisSpacing: 12,
    crossAxisSpacing: 12,
    childAspectRatio: 1,
  ),
  itemCount: photos.length,
  itemBuilder: (context, i) => ClipRRect(
    borderRadius: BorderRadius.circular(12),
    child: Image.network(photos[i], fit: BoxFit.cover),
  ),
);
```
A phone gets 2 columns, a tablet 4–5, without any `if`.

## Delegates
| Delegate | Columns |
|---|---|
| `SliverGridDelegateWithFixedCrossAxisCount` | exactly `crossAxisCount` |
| `SliverGridDelegateWithMaxCrossAxisExtent` | as many as fit `maxCrossAxisExtent` |

`GridView.count` and `GridView.extent` are shortcuts for these with a fixed children list.

## Uneven tiles
Tiles in a standard grid all share one size. For "staggered"/masonry layouts use a package such as `flutter_staggered_grid_view`, or `Wrap` for a few non-scrolling chips.

## Common mistakes
- **Content overflowing inside tiles** – tune `childAspectRatio`, or use `mainAxisExtent` for a fixed tile height.
- **GridView inside a Column** without `Expanded` → unbounded height.
- **Fixed `crossAxisCount: 2` on tablets** – tiles become huge; use max extent.

## Remember it
> **"Count for fixed columns, extent for flexible ones."**

## Mind map
```text
GridView
├── GridView.count (fixed columns) · GridView.extent (max width)
├── GridView.builder + gridDelegate (lazy)
├── spacing: mainAxisSpacing · crossAxisSpacing
├── tile shape: childAspectRatio · mainAxisExtent
└── Alternatives: Wrap · staggered grid packages · SliverGrid
```

## Practice
Show 20 numbered tiles, 3 columns, square tiles with 8px spacing.

**Solution**
```dart
GridView.builder(
  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
    crossAxisCount: 3, mainAxisSpacing: 8, crossAxisSpacing: 8,
  ),
  itemCount: 20,
  itemBuilder: (_, i) => Container(
    alignment: Alignment.center,
    color: Colors.indigo.shade100,
    child: Text('${i + 1}'),
  ),
);
```

## Connects to
- Next track: [TextField and Controllers](assets/textfield.md)
- Later: [CustomScrollView and Slivers](assets/customscrollview_slivers.md) (`SliverGrid`), [Responsive Design](assets/responsive_design_basics.md).

## Reference
- API: GridView – https://api.flutter.dev/flutter/widgets/GridView-class.html
