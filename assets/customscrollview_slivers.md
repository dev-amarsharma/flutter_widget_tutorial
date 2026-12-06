# CustomScrollView and Slivers

> **In one line:** a `CustomScrollView` combines several *slivers* – scrollable pieces like a collapsing app bar, a list and a grid – into one smooth scroll.

**Module 2 · Navigation & lists** · ⏱ 12 min · After: GridView, LayoutBuilder

## Why it matters
Profile pages, store fronts and dashboards mix headers, lists and grids that scroll together, often with an app bar that shrinks. Nesting `ListView`s can't do this well; slivers can, and stay lazy.

## A full example
```dart
CustomScrollView(
  slivers: [
    SliverAppBar.large(                       // collapses as you scroll
      title: const Text('Flutter Basics'),
      pinned: true,
    ),
    const SliverToBoxAdapter(                 // any normal widget
      child: Padding(padding: EdgeInsets.all(16), child: Text('15 lessons')),
    ),
    SliverList.builder(                       // lazy list
      itemCount: lessons.length,
      itemBuilder: (context, i) => ListTile(title: Text(lessons[i].title)),
    ),
    SliverPadding(
      padding: const EdgeInsets.all(16),
      sliver: SliverGrid.builder(             // lazy grid
        gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
          maxCrossAxisExtent: 160, mainAxisSpacing: 12, crossAxisSpacing: 12,
        ),
        itemCount: badges.length,
        itemBuilder: (context, i) => BadgeTile(badges[i]),
      ),
    ),
    const SliverFillRemaining(                // fill the leftover space
      hasScrollBody: false,
      child: Center(child: Text('The end')),
    ),
  ],
);
```

## Sliver cheatsheet
| Sliver | Use |
|---|---|
| `SliverAppBar` (`.medium`, `.large`) | collapsing / floating / pinned header |
| `SliverList` / `SliverList.builder` | list |
| `SliverGrid` | grid |
| `SliverToBoxAdapter` | one ordinary widget |
| `SliverPadding` | padding around a sliver |
| `SliverPersistentHeader` / `PinnedHeaderSliver` | sticky section headers |
| `SliverFillRemaining` | fill the rest of the viewport |
| `SliverMainAxisGroup` | group slivers (e.g. sticky header per section) |

`ListView` and `GridView` are actually `CustomScrollView`s with one sliver.

## SliverAppBar options
- `pinned: true` – stays visible when collapsed.
- `floating: true` – reappears as soon as you scroll up; add `snap: true` to show fully.
- `expandedHeight` + `flexibleSpace: FlexibleSpaceBar(background: Image...)` – image headers.

## Common mistakes
- **Putting a `ListView` inside a `SliverToBoxAdapter`** – loses laziness (and needs `shrinkWrap`). Use `SliverList`.
- **Normal widgets directly in `slivers:`** → "A RenderViewport expected a child of type RenderSliver". Wrap with `SliverToBoxAdapter`.
- **Nested scroll views** for tabs under a collapsing header – use `NestedScrollView`.

## Remember it
> **"One scroll, many slices – wrap plain widgets in a box adapter."**

## Mind map
```text
CustomScrollView(slivers: [...])
├── Headers: SliverAppBar (pinned · floating · large) · persistent headers
├── Content: SliverList · SliverGrid · SliverToBoxAdapter
├── Layout: SliverPadding · SliverFillRemaining · SliverMainAxisGroup
└── Pitfalls: plain widgets → adapter · no ListView inside · NestedScrollView for tabs
```

## Practice
Make a page with a pinned app bar titled "Badges" and a 3-column grid of 30 icons.

**Solution**
```dart
CustomScrollView(slivers: [
  const SliverAppBar(pinned: true, title: Text('Badges')),
  SliverGrid.count(
    crossAxisCount: 3,
    children: [for (var i = 0; i < 30; i++) const Icon(Icons.emoji_events, size: 40)],
  ),
]);
```

## Connects to
- Next: [Pagination and Infinite Scroll](assets/pagination_infinite_scroll.md)
- Before: [ListView](assets/listview.md), [GridView](assets/gridview.md).

## Reference
- Flutter docs, *Using slivers*: https://docs.flutter.dev/ui/layout/scrolling/slivers
