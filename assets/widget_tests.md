# Widget Tests

> **In one line:** a widget test builds a widget in a fake environment with `tester.pumpWidget`, finds things with `find`, interacts (`tap`, `enterText`) and checks the UI with `expect` – no device needed.

**Module 2 · Tests** · ⏱ 11 min · After: Unit Tests, StatefulWidget

## Why it matters
Widget tests check that screens actually show the right thing and react to taps – far faster than clicking through the app by hand after every change. (This app has widget tests for its course map, paywall and splash screen.)

## A counter test
```dart
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:my_app/counter.dart';

void main() {
  testWidgets('tapping + increments the counter', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: Counter()));  // arrange

    expect(find.text('Count: 0'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.add));                     // act
    await tester.pump();                                          // rebuild

    expect(find.text('Count: 1'), findsOneWidget);                // assert
    expect(find.text('Count: 0'), findsNothing);
  });
}
```
Wrap the widget in `MaterialApp` (theme, directionality, navigator).

## Finders and matchers
```dart
find.text('Save');
find.byType(ElevatedButton);
find.byIcon(Icons.delete);
find.byKey(const ValueKey('email-field'));
find.widgetWithText(ListTile, 'Streams');

expect(finder, findsOneWidget);   // findsNothing · findsNWidgets(3) · findsWidgets
```
Give important widgets a `Key` so tests don't depend on text that changes.

## Interacting
```dart
await tester.enterText(find.byKey(const ValueKey('email')), 'a@b.com');
await tester.tap(find.text('Sign in'));
await tester.drag(find.byType(ListView), const Offset(0, -500));
await tester.pump(const Duration(milliseconds: 300)); // advance time
await tester.pumpAndSettle();                         // until animations end
```
`pumpAndSettle` never finishes with infinite animations (spinners) – use `pump(duration)` then.

## Dependencies
Inject fakes through constructors or providers:
```dart
await tester.pumpWidget(
  ChangeNotifierProvider(
    create: (_) => LessonsViewModel(FakeLessonRepository())..load(),
    child: const MaterialApp(home: LessonsScreen()),
  ),
);
await tester.pump();     // let the fake future complete
expect(find.text('Dart'), findsOneWidget);
```
Mock plugins with test helpers, e.g. `SharedPreferences.setMockInitialValues({})`.

## Golden tests (bonus)
`await expectLater(find.byType(Badge), matchesGoldenFile('badge.png'));` compares pixels with a saved image to catch visual regressions.

## Common mistakes
- **Forgetting `await tester.pump()`** after a tap – the UI hasn't rebuilt yet.
- **`pumpAndSettle` with a looping animation** → timeout.
- **Real HTTP in widget tests** – all network calls return 400 in tests; use fakes.

## Remember it
> **"Pump it, find it, tap it, pump again, expect it."**

## Mind map
```text
Widget tests
├── testWidgets((tester) async { … })
├── Build: pumpWidget(MaterialApp(home: …))
├── Find: text · byType · byIcon · byKey · widgetWithText
├── Act: tap · enterText · drag → pump / pumpAndSettle
├── Expect: findsOneWidget · findsNothing · findsNWidgets
├── Fakes: constructor injection · providers · mock initial values
└── Goldens: matchesGoldenFile
```

## Practice
Test that the Save button is disabled while the email field is empty.

**Solution**
```dart
testWidgets('save disabled when empty', (tester) async {
  await tester.pumpWidget(const MaterialApp(home: EmailForm()));
  final button = tester.widget<FilledButton>(find.byType(FilledButton));
  expect(button.onPressed, isNull);
});
```

## Connects to
- Next: [Integration Tests](assets/integration_tests.md)
- Before: [Accessibility](assets/accessibility.md) (guideline matchers).

## Reference
- Flutter docs, *Widget testing intro*: https://docs.flutter.dev/cookbook/testing/widget/introduction
