# ListView

> **In one line:** `ListView` is a scrolling list; use `ListView.builder` to build only the visible rows, which keeps long lists fast.

**Module 3 · Scrolling** · ⏱ 9 min · After: Column

## Why it matters
Feeds, chats, settings, lesson lists – scrolling lists are the backbone of mobile UIs. The builder pattern is what lets a list of 10,000 items scroll at 60 fps.

## Three ways to build
```dart
// 1. Few fixed children
ListView(
  padding: const EdgeInsets.all(16),
  children: const [Text('One'), Text('Two'), Text('Three')],
);

// 2. Long or dynamic data – lazy
ListView.builder(
  itemCount: lessons.length,
  itemBuilder: (context, index) {
    final lesson = lessons[index];
    return ListTile(
      leading: CircleAvatar(child: Text('${index + 1}')),
      title: Text(lesson.title),
      subtitle: Text('${lesson.minutes} min'),
      trailing: const Icon(Icons.chevron_right),
      onTap: () => open(lesson),
    );
  },
);

// 3. With dividers
ListView.separated(
  itemCount: lessons.length,
  separatorBuilder: (_, __) => const Divider(height: 1),
  itemBuilder: (context, i) => ListTile(title: Text(lessons[i].title)),
);
```

## Options worth knowing
| Property | Use |
|---|---|
| `scrollDirection: Axis.horizontal` | carousels (give it a fixed height) |
| `controller: ScrollController()` | read/jump scroll position |
| `itemExtent` / `prototypeItem` | faster when all rows have the same height |
| `shrinkWrap: true` | size to content – only for short lists, it disables laziness |
| `physics` | `BouncingScrollPhysics`, `NeverScrollableScrollPhysics` |

## Keys in lists
When items can be reordered, removed or inserted, give each row a stable key so state (checkboxes, animations) sticks to the right item:
```dart
ListTile(key: ValueKey(lesson.id), title: Text(lesson.title));
```

## Pull to refresh
```dart
RefreshIndicator(onRefresh: _reload, child: ListView.builder(...));
```

## Common mistakes
- **`ListView(children: bigList.map(...).toList())`** for hundreds of items – builds everything. Use `.builder`.
- **ListView inside Column** without `Expanded` → unbounded height error.
- **`shrinkWrap: true` everywhere** to silence errors – it kills performance on long lists.

## Remember it
> **"Builder builds what you see."**

## Mind map
```text
ListView
├── ListView(children) – few items
├── ListView.builder(itemCount, itemBuilder) – lazy
├── ListView.separated – dividers
├── Options: scrollDirection · controller · itemExtent · physics
├── Keys for changing lists (ValueKey(id))
└── Pitfalls: inside Column → Expanded · avoid shrinkWrap on long lists
```

## Practice
Build a horizontal list of 10 coloured 120×120 squares with 12px gaps.

**Solution**
```dart
SizedBox(
  height: 120,
  child: ListView.separated(
    scrollDirection: Axis.horizontal,
    itemCount: 10,
    separatorBuilder: (_, __) => const SizedBox(width: 12),
    itemBuilder: (_, i) => Container(
      width: 120,
      color: Colors.primaries[i % Colors.primaries.length],
    ),
  ),
);
```

## Connects to
- Next: [GridView](assets/gridview.md)
- Later: [Pagination and Infinite Scroll](assets/pagination_infinite_scroll.md), [CustomScrollView and Slivers](assets/customscrollview_slivers.md).

## Reference
- Flutter docs, *Work with long lists*: https://docs.flutter.dev/cookbook/lists/long-lists
