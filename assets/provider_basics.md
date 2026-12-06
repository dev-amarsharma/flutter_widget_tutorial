# Provider

> **In one line:** `provider` puts objects (often `ChangeNotifier` models) into the widget tree; widgets read them with `context.watch` (rebuild on change), `context.read` (no rebuild) or `context.select` (rebuild on one field).

**Module 2 · Packages** · ⏱ 12 min · After: InheritedWidget, ValueNotifier

## Why it matters
Provider is the long-standing, officially recommended way to share app state simply. It wraps InheritedWidget with creation, disposal and easy reading.

## Setup
```yaml
dependencies:
  provider: ^6.1.0
```

## Provide a model
```dart
void main() {
  runApp(
    ChangeNotifierProvider(
      create: (_) => CartModel(),      // created lazily, disposed for you
      child: const ShopApp(),
    ),
  );
}
```
Several at once:
```dart
MultiProvider(
  providers: [
    Provider(create: (_) => ApiClient()),                          // plain object
    ChangeNotifierProvider(create: (_) => CartModel()),
    ProxyProvider<ApiClient, PostRepository>(update: (_, api, __) => PostRepository(api)),
  ],
  child: const ShopApp(),
);
```

## Read it
```dart
class CartBadge extends StatelessWidget {
  const CartBadge({super.key});
  @override
  Widget build(BuildContext context) {
    final count = context.select<CartModel, int>((c) => c.count); // rebuild only when count changes
    return Badge(label: Text('$count'), child: const Icon(Icons.shopping_cart));
  }
}

class AddButton extends StatelessWidget {
  const AddButton({super.key, required this.item});
  final String item;
  @override
  Widget build(BuildContext context) => IconButton(
        icon: const Icon(Icons.add),
        onPressed: () => context.read<CartModel>().add(item), // no rebuild
      );
}
```
| Method | Rebuilds? | Use in |
|---|---|---|
| `context.watch<T>()` | yes, on any change | `build` |
| `context.select<T, R>(fn)` | when `R` changes | `build` |
| `context.read<T>()` | no | callbacks |
| `Consumer<T>(builder: …)` | yes, only its builder | small parts of a big build |

## Rules
- Use `read` in callbacks, never `watch` (it throws outside build).
- Provide **above** every widget that reads it – a pushed route can only see providers above `MaterialApp` or above that route.
- `create` runs once; don't create models in `build`.

## Common mistakes
- **ProviderNotFoundException** – the provider is below the reader, or in another route.
- **`context.watch` in `onPressed`** – use `read`.
- **One giant model** – split by feature so fewer widgets rebuild.

## Remember it
> **"watch to show, read to do, select to save rebuilds."**

## Mind map
```text
Provider
├── Provide: Provider · ChangeNotifierProvider · MultiProvider · ProxyProvider
├── Read: watch · read · select · Consumer
├── Lifecycle: create (lazy) · dispose (automatic)
├── Scope: must be above readers (and above MaterialApp for all routes)
└── Built on: InheritedWidget + Listenable
```

## Practice
Provide a `ThemeModel extends ChangeNotifier` with `bool dark` and `toggle()`, and use it in `MaterialApp.themeMode`.

**Solution**
```dart
class ThemeModel extends ChangeNotifier {
  bool dark = false;
  void toggle() { dark = !dark; notifyListeners(); }
}

ChangeNotifierProvider(
  create: (_) => ThemeModel(),
  child: Builder(
    builder: (context) => MaterialApp(
      themeMode: context.watch<ThemeModel>().dark ? ThemeMode.dark : ThemeMode.light,
      theme: ThemeData(), darkTheme: ThemeData.dark(),
      home: const HomeScreen(),
    ),
  ),
);
```

## Connects to
- Next: [Riverpod](assets/riverpod_basics.md) → [BLoC and Cubit](assets/bloc_pattern.md)
- Later: [Clean Architecture](assets/clean_architecture_basics.md), [Todo App project](assets/project_todo_app.md).

## Reference
- Flutter docs, *Simple app state management*: https://docs.flutter.dev/data-and-backend/state-mgmt/simple
- Package: provider – https://pub.dev/packages/provider
