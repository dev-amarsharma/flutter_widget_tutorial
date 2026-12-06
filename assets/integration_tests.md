# Integration Tests

> **In one line:** integration tests run the *whole app* on a real device or emulator and drive it like a user – the final check that screens, plugins and navigation work together.

**Module 2 · Tests** · ⏱ 11 min · After: Widget Tests

## Why it matters
Unit and widget tests use fakes. Only an integration test proves that the real app starts, the database opens, the plugin works on Android and a user can finish the key flow (sign in → open lesson → pass quiz).

## Setup
```yaml
dev_dependencies:
  integration_test:
    sdk: flutter
  flutter_test:
    sdk: flutter
```
```text
integration_test/
└── app_test.dart
```

## A user-flow test
```dart
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:my_app/main.dart' as app;

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('open a lesson and mark it complete', (tester) async {
    app.main();                                   // start the real app
    await tester.pumpAndSettle();

    await tester.tap(find.text('Dart Foundations'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Variables and Data Types'));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(find.text('Mark as complete'), 300);
    await tester.tap(find.text('Mark as complete'));
    await tester.pumpAndSettle();

    expect(find.textContaining('XP'), findsWidgets);
  });
}
```
Same API as widget tests – but against the real app.

## Run it
```text
flutter test integration_test                    # on a connected device/emulator
flutter test integration_test -d chrome          # web (needs chromedriver for some setups)
```
In CI, run on emulators, or on Firebase Test Lab / other device farms to cover many real phones.

## Make apps testable
- Add `Key`s to important widgets (`ValueKey('start-quiz')`).
- Use a test backend or a flag to disable ads/analytics in tests.
- Keep flows independent: each test starts from a clean state (clear storage in `setUp`).

## What to cover
Only the **critical journeys**: onboarding, sign-in, the main feature, purchase/paywall. They're slow – don't duplicate what widget tests already prove.

## Common mistakes
- **Testing every screen** end-to-end – slow, flaky suites nobody runs.
- **Depending on live production data.**
- **Fixed `Future.delayed` waits** instead of `pumpAndSettle` / `pump` with durations.

## Remember it
> **"Few, real, critical: the user's main paths on a real device."**

## Mind map
```text
Integration tests
├── package integration_test · binding.ensureInitialized()
├── Start: app.main() · pumpAndSettle
├── Drive: tap · enterText · scrollUntilVisible
├── Run: flutter test integration_test · devices · CI · device farms
├── Testable app: keys · test backend · no ads · clean state
└── Scope: critical journeys only
```

## Practice
Name three flows in this learning app that deserve an integration test.

**Solution**
```text
1. First launch → onboarding → first lesson opens.
2. Finish a lesson → mark complete → XP and streak update.
3. Open a locked Pro lesson → paywall appears → close returns to the lesson.
```

## Connects to
- Next: [Performance Basics](assets/performance_optimization_basics.md)

## Reference
- Flutter docs, *Integration testing*: https://docs.flutter.dev/testing/integration-tests
