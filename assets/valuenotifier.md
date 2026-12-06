# ValueNotifier and ChangeNotifier

> **In one line:** `ValueNotifier<T>` holds one value and notifies listeners when it changes; `ChangeNotifier` is the base for richer models that call `notifyListeners()`. Widgets rebuild with `ValueListenableBuilder` / `ListenableBuilder`.

**Module 1 · Built in** · ⏱ 9 min · After: Lifting State Up

## Why it matters
They let state live **outside** widgets (in a model or service) and update only the widgets that listen – no packages needed. This app's Pro status is a `ValueNotifier<bool>`.

## ValueNotifier
```dart
final counter = ValueNotifier<int>(0);

ValueListenableBuilder<int>(
  valueListenable: counter,
  builder: (context, value, child) => Text('Count: $value'),
);

FilledButton(onPressed: () => counter.value++, child: const Text('+1'));
```
Setting `.value` to a **different** value notifies listeners. Mutating a list inside (`notifier.value.add(x)`) does *not* – assign a new list.

## ChangeNotifier for models
```dart
class CartModel extends ChangeNotifier {
  final List<String> _items = [];
  List<String> get items => List.unmodifiable(_items);
  int get count => _items.length;

  void add(String item) {
    _items.add(item);
    notifyListeners();           // tell listeners something changed
  }
}

final cart = CartModel();

ListenableBuilder(
  listenable: cart,
  builder: (context, _) => Text('${cart.count} items'),
);
```

## The `child` optimisation
```dart
ValueListenableBuilder<bool>(
  valueListenable: isPro,
  child: const ExpensiveHeader(),                 // built once
  builder: (context, pro, child) => Column(children: [child!, if (pro) const ProBadge()]),
);
```

## Lifecycle
- Listen manually with `addListener` / `removeListener` (in `initState` / `dispose`).
- Call `dispose()` on notifiers you created when their owner goes away.

## When to move on
These are great for a few shared values. For app-wide models with dependency injection, scoping and testing, use [Provider](assets/provider_basics.md) (which is built on ChangeNotifier) or [Riverpod](assets/riverpod_basics.md).

## Common mistakes
- **Mutating inside a ValueNotifier** (`list.value.add`) and expecting a rebuild.
- **Forgetting `notifyListeners()`** in a ChangeNotifier method.
- **Leaking listeners** – remove them in `dispose`.

## Remember it
> **"Change the value, ring the bell; builders answer the door."**

## Mind map
```text
Listenables
├── ValueNotifier<T>: .value (new value → notify)
├── ChangeNotifier: custom model · notifyListeners()
├── UI: ValueListenableBuilder · ListenableBuilder · AnimatedBuilder
├── child param → skip rebuilding static parts
└── Cleanup: removeListener · dispose
```

## Practice
Create a `ValueNotifier<bool> darkMode` and a `Switch` + `Text` that react to it.

**Solution**
```dart
final darkMode = ValueNotifier(false);

ValueListenableBuilder<bool>(
  valueListenable: darkMode,
  builder: (context, dark, _) => SwitchListTile(
    title: Text(dark ? 'Dark' : 'Light'),
    value: dark,
    onChanged: (v) => darkMode.value = v,
  ),
);
```

## Connects to
- Next: [Provider](assets/provider_basics.md)
- Later: [Explicit Animations](assets/explicit_animations.md) – AnimationController is a Listenable too.

## Reference
- API: ValueNotifier – https://api.flutter.dev/flutter/foundation/ValueNotifier-class.html
- API: ListenableBuilder – https://api.flutter.dev/flutter/widgets/ListenableBuilder-class.html
