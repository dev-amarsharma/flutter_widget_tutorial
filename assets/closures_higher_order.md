# Arrow Functions, Closures and Higher-Order Functions

> **In one line:** functions are values: store them, pass them, return them; a closure remembers variables from where it was created.

**Module 4 · Functions** · ⏱ 10 min · After: Functions

## Why it matters
Every Flutter callback is a function value: `onPressed: () {...}`, `itemBuilder: (context, i) => ...`. Collections are transformed with `map`, `where` and `fold`. This is the lesson that makes Flutter code "click".

## Functions are first-class
```dart
int add(int a, int b) => a + b;
int multiply(int a, int b) => a * b;

void printResult(int a, int b, int Function(int, int) op) {
  print('Result: ${op(a, b)}');   // op is a parameter of function type
}

void main() {
  var op = add;          // store a function in a variable
  printResult(4, 2, op); // 6
  op = multiply;
  printResult(4, 2, op); // 8
}
```

## Anonymous functions (lambdas)
```dart
final nums = [1, 2, 3, 4];
nums.forEach((n) { print(n); });          // block body
final doubled = nums.map((n) => n * 2).toList();   // [2, 4, 6, 8]
final evens = nums.where((n) => n.isEven).toList(); // [2, 4]
final sum = nums.fold(0, (total, n) => total + n);  // 10
```
`=>` is shorthand for `{ return expr; }`. Don't use it for a body with several statements.

## Closures
```dart
int Function(int) makeAdder(int base) {
  return (int i) => base + i;   // captures `base`
}

void main() {
  final addFrom2 = makeAdder(2);
  print(addFrom2(10)); // 12 – base is still alive after makeAdder returned
}
```
Variables are **lexically scoped**: a function sees variables of the blocks around it where it was *written*.

## typedef for readability
```dart
typedef Validator = String? Function(String? value);
Validator notEmpty = (v) => (v == null || v.isEmpty) ? 'Required' : null;
```
You'll meet exactly this shape in [Form Validation](assets/form_validation.md).

## Common mistakes
- **Calling instead of passing:** `onPressed: save()` runs `save` during build. Pass `onPressed: save` or `() => save()`.
- **Forgetting `.toList()`** after `map`/`where`: they return a lazy `Iterable`.
- **Heavy work inside `map` that runs again** each time you iterate a lazy Iterable.

## Remember it
> **"Pass the recipe, not the cake."** `save` is the recipe, `save()` is the cake.

## Mind map
```text
Functions as values
├── Store: var op = add
├── Pass: higher-order (map · where · fold · forEach)
├── Return: makeAdder → closure
├── Anonymous: (x) { … } · (x) => expr
├── Closure: captures surrounding variables (lexical scope)
└── typedef: name a function type
```

## Practice
1. From `['dart', 'flutter']` produce `['DART', 'FLUTTER']`.
2. Write `makeCounter()` that returns a function increasing and returning a private count.
3. What's wrong? `ElevatedButton(onPressed: submit(), child: ...)`

**Solution**
```dart
final upper = ['dart', 'flutter'].map((s) => s.toUpperCase()).toList();

int Function() makeCounter() {
  var count = 0;
  return () => ++count;
}

// 3: submit() is called while building; pass `onPressed: submit`.
```

## Connects to
- Next: [Lists, Sets and Maps](assets/collections.md)
- Later: [Buttons and Gestures](assets/buttons_gestures.md), [ListView](assets/listview.md) builders, [Futures](assets/futures_async_await.md).

## Reference
- Dart docs, *Functions as first-class objects*: https://dart.dev/language/functions#functions-as-first-class-objects
- Dart docs, *Lexical closures*: https://dart.dev/language/functions#lexical-closures
