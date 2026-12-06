# Riverpod

> **In one line:** Riverpod declares state as global, compile-safe *providers* that don't depend on the widget tree; widgets `ref.watch` them, and Notifier classes hold logic.

**Module 2 · Packages** · ⏱ 13 min · After: Provider

## Why it matters
Riverpod (by Provider's author) fixes Provider's pain points: no `ProviderNotFoundException`, easy async loading states, automatic disposal, and providers that depend on each other cleanly. It's very popular in modern Flutter apps.

## Setup
```yaml
dependencies:
  flutter_riverpod: ^3.0.0
```
```dart
void main() => runApp(const ProviderScope(child: MyApp())); // stores all provider state
```

## Simple and computed providers
```dart
final greetingProvider = Provider<String>((ref) => 'Hello Riverpod');

final cartProvider = NotifierProvider<CartNotifier, List<String>>(CartNotifier.new);

final cartCountProvider = Provider<int>((ref) => ref.watch(cartProvider).length); // derived
```

## Notifier: state + logic
```dart
class CartNotifier extends Notifier<List<String>> {
  @override
  List<String> build() => [];                 // initial state

  void add(String item) => state = [...state, item];   // assign new immutable state
  void clear() => state = [];
}
```

## Async data with FutureProvider / AsyncNotifier
```dart
final postsProvider = FutureProvider<List<Post>>((ref) async {
  final repo = ref.watch(postRepositoryProvider);
  return repo.fetchPosts();
});
```

## Reading in widgets
```dart
class CartScreen extends ConsumerWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final count = ref.watch(cartCountProvider);         // rebuild on change
    final posts = ref.watch(postsProvider);             // AsyncValue<List<Post>>
    return Column(children: [
      Text('$count in cart'),
      FilledButton(
        onPressed: () => ref.read(cartProvider.notifier).add('Book'), // call logic
        child: const Text('Add'),
      ),
      Expanded(
        child: switch (posts) {
          AsyncData(:final value) => ListView(children: [for (final p in value) Text(p.title)]),
          AsyncError(:final error) => Text('Error: $error'),
          _ => const Center(child: CircularProgressIndicator()),
        },
      ),
    ]);
  }
}
```
Use `ConsumerStatefulWidget` when you also need `initState`; `ref.invalidate(postsProvider)` refetches.

## Provider vs Riverpod
| | Provider | Riverpod |
|---|---|---|
| Lives in | widget tree | `ProviderScope` (global, but testable) |
| Missing provider | runtime exception | impossible (compile-time) |
| Async states | manual | `AsyncValue` built in |
| Overrides in tests | wrap tree | `ProviderScope(overrides: [...])` |

## Common mistakes
- **Mutating state in place** (`state.add(x)`) – assign a new value.
- **`ref.watch` inside callbacks** – use `ref.read`.
- **Forgetting `ProviderScope`** at the root.

## Remember it
> **"Declare once, watch to rebuild, read to act, new state to notify."**

## Mind map
```text
Riverpod
├── ProviderScope at root
├── Providers: Provider · NotifierProvider · FutureProvider · StreamProvider · AsyncNotifierProvider
├── Notifier: build() initial · state = new value
├── Widgets: ConsumerWidget (WidgetRef) · Consumer · ConsumerStatefulWidget
├── ref: watch · read · listen · invalidate
└── AsyncValue: AsyncData · AsyncError · AsyncLoading
```

## Practice
Create a counter with `NotifierProvider<CounterNotifier, int>` and an `increment()` method.

**Solution**
```dart
class CounterNotifier extends Notifier<int> {
  @override
  int build() => 0;
  void increment() => state++;
}
final counterProvider = NotifierProvider<CounterNotifier, int>(CounterNotifier.new);

// in a ConsumerWidget:
Text('${ref.watch(counterProvider)}');
onPressed: () => ref.read(counterProvider.notifier).increment();
```

## Connects to
- Next: [BLoC and Cubit](assets/bloc_pattern.md)
- Later: [Clean Architecture](assets/clean_architecture_basics.md).

## Reference
- Riverpod docs: https://riverpod.dev
