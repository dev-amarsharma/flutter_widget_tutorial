# Lifting State Up

> **In one line:** when two widgets need the same data, move that state to their closest common parent and pass the value down and callbacks up.

**Module 1 · Built in** · ⏱ 8 min · After: setState Basics

## Why it matters
A cart badge in the AppBar and an "Add" button in the list both care about the cart. If each keeps its own copy they drift apart. One owner, one source of truth.

## Before: two copies
```text
AppBar badge  (count = 2)    ← out of sync
ProductList   (count = 3)
```

## After: one owner
```dart
class ShopScreen extends StatefulWidget {
  const ShopScreen({super.key});
  @override
  State<ShopScreen> createState() => _ShopScreenState();
}

class _ShopScreenState extends State<ShopScreen> {
  final List<String> _cart = [];                     // the single source of truth

  void _add(String item) => setState(() => _cart.add(item));

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(actions: [CartBadge(count: _cart.length)]), // data down
      body: ProductList(onAdd: _add),                            // events up
    );
  }
}

class CartBadge extends StatelessWidget {
  const CartBadge({super.key, required this.count});
  final int count;
  @override
  Widget build(BuildContext context) =>
      Badge(label: Text('$count'), child: const Icon(Icons.shopping_cart));
}

class ProductList extends StatelessWidget {
  const ProductList({super.key, required this.onAdd});
  final ValueChanged<String> onAdd;                  // callback type
  @override
  Widget build(BuildContext context) => ListView(children: [
        for (final p in ['Book', 'Pen'])
          ListTile(title: Text(p), trailing: IconButton(icon: const Icon(Icons.add), onPressed: () => onAdd(p))),
      ]);
}
```
The children become **stateless** and reusable; they don't know where data comes from.

## Data down, events up
```text
        ShopScreen (state)
        ▼ count      ▲ onAdd(item)
   CartBadge      ProductList
```
Callback types you'll use: `VoidCallback`, `ValueChanged<T>`, `ValueSetter<T>`, or your own `typedef`.

## When it starts to hurt
If the state must travel through 4–5 widgets that don't use it ("prop drilling"), switch to [InheritedWidget](assets/inheritedwidget.md), [ValueNotifier](assets/valuenotifier.md) or [Provider](assets/provider_basics.md).

## Common mistakes
- **Duplicating state in children** and trying to sync with `didUpdateWidget`.
- **Lifting too high** – the whole app rebuilds on every tap. Lift to the *closest* common parent.
- **Calling the callback during build** (`onAdd(p)` without `() =>`).

## Remember it
> **"One owner. Data flows down, events bubble up."**

## Mind map
```text
Lifting state up
├── Problem: two widgets, two copies
├── Fix: closest common parent owns state
├── Down: constructor values
├── Up: callbacks (VoidCallback · ValueChanged<T>)
├── Children become stateless & reusable
└── Too deep? → InheritedWidget · notifiers · Provider
```

## Practice
A `TemperatureInput` (TextField) and a `TemperatureLabel` ("Too hot!" above 30) are siblings. Where does the temperature live?

**Solution**
```text
In their parent's State: it passes `celsius` to TemperatureLabel and
`onChanged: (v) => setState(() => celsius = v)` to TemperatureInput.
```

## Connects to
- Next: [InheritedWidget](assets/inheritedwidget.md) → [ValueNotifier and ChangeNotifier](assets/valuenotifier.md)

## Reference
- Flutter docs, *State management – simple app state*: https://docs.flutter.dev/data-and-backend/state-mgmt/simple
