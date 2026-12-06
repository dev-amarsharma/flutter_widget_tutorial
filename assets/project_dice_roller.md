# Project: Dice Roller

> **In one line:** build a two-dice app that rolls on tap – your first full app using `StatefulWidget`, `setState`, `Random` and `Image.asset`.

**Module 1 · Boss levels** · ⏱ 20 min · After: setState, Images and Assets, Row

## Why it matters
Small projects turn separate lessons into skill. This one combines state, assets, layout and gestures in about 60 lines – and you can extend it as far as you like.

## What you'll build
- Two dice side by side on a coloured background.
- Tap either die (or a button) to roll both.
- A running total and a "doubles!" message.

## Step 1 – assets
Add six images `dice1.png` … `dice6.png` to `assets/images/` and register them:
```yaml
flutter:
  assets:
    - assets/images/
```
No images? Draw the face with `Text('⚀⚁⚂⚃⚄⚅'[n - 1], style: TextStyle(fontSize: 120))` instead.

## Step 2 – state
```dart
import 'dart:math';
import 'package:flutter/material.dart';

class DicePage extends StatefulWidget {
  const DicePage({super.key});
  @override
  State<DicePage> createState() => _DicePageState();
}

class _DicePageState extends State<DicePage> {
  final _random = Random();
  int _left = 1;
  int _right = 1;

  void _roll() {
    setState(() {
      _left = _random.nextInt(6) + 1;   // nextInt(6) gives 0..5
      _right = _random.nextInt(6) + 1;
    });
  }
```

## Step 3 – UI
```dart
  Widget _die(int value) => Expanded(
        child: GestureDetector(
          onTap: _roll,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Image.asset('assets/images/dice$value.png'),
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final doubles = _left == _right;
    return Scaffold(
      appBar: AppBar(title: const Text('Dice Roller')),
      body: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Row(children: [_die(_left), _die(_right)]),
          const SizedBox(height: 24),
          Text('Total: ${_left + _right}', style: Theme.of(context).textTheme.headlineMedium),
          if (doubles) const Text('Doubles! 🎉'),
          const SizedBox(height: 24),
          FilledButton.icon(onPressed: _roll, icon: const Icon(Icons.casino), label: const Text('Roll')),
        ],
      ),
    );
  }
}
```

## Level ups
1. Animate the roll with `AnimatedRotation` or `AnimatedSwitcher`.
2. Keep a history list of the last 10 totals.
3. Choose 1–5 dice with a `Slider`.
4. Save the best streak of doubles with `shared_preferences`.

## Common mistakes
- **Forgetting the `assets:` entry** → "Unable to load asset".
- **`nextInt(6)` without `+ 1`** → a die showing 0.
- **Changing `_left` outside `setState`** → the screen doesn't update.

## Remember it
> **"State in fields, change in setState, UI reads state."**

## Mind map
```text
Dice Roller
├── Assets: pubspec assets · Image.asset
├── State: two ints · Random().nextInt(6) + 1
├── Event: GestureDetector / button → _roll → setState
├── Layout: Column → Row → Expanded dice
└── Level ups: animation · history · Slider · saved best
```

## Practice
Add a counter that shows how many times the user has rolled.

**Solution**
```dart
int _rolls = 0;
void _roll() => setState(() {
      _left = _random.nextInt(6) + 1;
      _right = _random.nextInt(6) + 1;
      _rolls++;
    });
// in build: Text('Rolls: $_rolls')
```

## Connects to
- Next: [Project: To-Do App](assets/project_todo_app.md)
- Uses: [setState](assets/setstate_basics.md), [Images and Assets](assets/images_assets.md), [Expanded and Flexible](assets/expanded_flexible.md).

## Reference
- Flutter docs, *Adding assets and images*: https://docs.flutter.dev/ui/assets/assets-and-images
- Dart API: Random – https://api.dart.dev/stable/dart-math/Random-class.html
