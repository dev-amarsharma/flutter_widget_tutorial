# Pagination and Infinite Scroll

> **In one line:** load data a page at a time, and fetch the next page when the user scrolls near the end – while guarding against duplicate requests and showing loading, error and "end" states.

**Module 2 · Navigation & lists** · ⏱ 12 min · After: ListView, REST API Integration

## Why it matters
Feeds and search results can have thousands of items. Loading them all is slow and wastes data; loading pages keeps the app fast and the server happy.

## State to keep
```dart
final _items = <Post>[];
int _page = 1;
bool _loading = false;
bool _hasMore = true;
Object? _error;
```

## Load the next page (guarded)
```dart
Future<void> _loadMore() async {
  if (_loading || !_hasMore) return;          // no double requests
  setState(() { _loading = true; _error = null; });
  try {
    final next = await repo.fetchPosts(page: _page);   // e.g. 20 per page
    if (!mounted) return;
    setState(() {
      _items.addAll(next);
      _page++;
      _hasMore = next.length == 20;            // short page → no more
    });
  } catch (e) {
    if (mounted) setState(() => _error = e);
  } finally {
    if (mounted) setState(() => _loading = false);
  }
}
```

## Trigger near the end
```dart
final _scroll = ScrollController();

@override
void initState() {
  super.initState();
  _scroll.addListener(() {
    if (_scroll.position.extentAfter < 500) _loadMore(); // 500 px before the end
  });
  _loadMore();
}

@override
void dispose() {
  _scroll.dispose();
  super.dispose();
}

ListView.builder(
  controller: _scroll,
  itemCount: _items.length + 1,                 // +1 footer row
  itemBuilder: (context, i) {
    if (i < _items.length) return ListTile(title: Text(_items[i].title));
    if (_error != null) {
      return TextButton(onPressed: _loadMore, child: const Text('Retry'));
    }
    if (_hasMore) {
      return const Padding(
        padding: EdgeInsets.all(16),
        child: Center(child: CircularProgressIndicator()),
      );
    }
    return const Padding(padding: EdgeInsets.all(16), child: Center(child: Text('You reached the end')));
  },
);
```
Don't call `_loadMore()` straight from `itemBuilder`: its first `setState` would run *during* build and throw. A scroll listener (or `addPostFrameCallback`) runs outside build.

## Pages vs cursors
| Offset/page (`?page=3`) | Cursor (`?after=abc123`) |
|---|---|
| simple, jump to page N | stable when new items are inserted |
| duplicates/misses if data changes | needs the server to return `nextCursor` |

## Refresh
`RefreshIndicator(onRefresh: () async { _items.clear(); _page = 1; _hasMore = true; await _loadMore(); })`.

## Packages
`infinite_scroll_pagination` packages this pattern with built-in indicators.

## Common mistakes
- **No `_loading` guard** → the same page loads 5 times.
- **No end state** → spinner forever.
- **Replacing the list instead of appending** → the scroll jumps to top.
- **Starting a load from `itemBuilder`** → "setState() called during build".

## Remember it
> **"Guard, append, prefetch, show the end."**

## Mind map
```text
Pagination
├── State: items · page/cursor · loading · hasMore · error
├── Trigger: ScrollController listener (extentAfter) – never setState in build
├── Footer row: spinner · retry · end message
├── Refresh: reset + load page 1
└── API style: offset pages vs cursors
```

## Practice
Change `_hasMore` logic for an API that returns `{items: [...], nextCursor: "..." | null}`.

**Solution**
```dart
final res = await repo.fetch(after: _cursor);
setState(() {
  _items.addAll(res.items);
  _cursor = res.nextCursor;
  _hasMore = res.nextCursor != null;
});
```

## Connects to
- Next: [Clean Architecture Basics](assets/clean_architecture_basics.md)
- Later: [Performance Basics](assets/performance_optimization_basics.md).

## Reference
- Package: infinite_scroll_pagination – https://pub.dev/packages/infinite_scroll_pagination
