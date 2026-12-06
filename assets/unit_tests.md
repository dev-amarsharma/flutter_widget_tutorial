# Unit Tests

> **In one line:** a unit test runs one function or class in isolation – no UI, no network – and checks results with `expect`; dependencies are replaced with fakes or mocks.

**Module 2 · Tests** · ⏱ 10 min · After: Classes, Futures

## Why it matters
Tests catch regressions the moment you change code, document how things should behave, and let you refactor without fear. Unit tests are the fastest and cheapest kind – you can run hundreds in seconds.

## The testing pyramid
```text
        /\   Integration tests   few, slow, real device
       /  \  Widget tests        some, fast, one widget/screen
      /____\ Unit tests          many, fastest, pure logic
```

## First test
```dart
// lib/xp.dart
int levelFor(int xp) => xp ~/ 100 + 1;
```
```dart
// test/xp_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:my_app/xp.dart';

void main() {
  group('levelFor', () {
    test('starts at level 1', () {
      expect(levelFor(0), 1);
    });

    test('adds a level every 100 XP', () {
      expect(levelFor(99), 1);
      expect(levelFor(100), 2);
      expect(levelFor(250), 3);
    });
  });
}
```
Run with `flutter test` (or the ▶ icon in your IDE). Structure each test as **Arrange → Act → Assert**.

## Matchers
```dart
expect(list, hasLength(3));
expect(list, contains('dart'));
expect(name, startsWith('As'));
expect(() => parseAge('x'), throwsA(isA<FormatException>()));
expect(value, closeTo(3.14, 0.01));
await expectLater(fetch(), completion(isNotEmpty));
```

## Testing async code with a fake dependency
```dart
class FakeLessonRepository implements LessonRepository {
  @override
  Future<List<Lesson>> lessons() async => const [Lesson(id: 'a', title: 'Dart')];
  @override
  Future<void> toggleFavourite(String id) async {}
}

test('ViewModel loads lessons', () async {
  final vm = LessonsViewModel(FakeLessonRepository());
  await vm.load();
  expect(vm.loading, isFalse);
  expect(vm.lessons.single.title, 'Dart');
});
```
For HTTP, pass `MockClient((request) async => http.Response('[...]', 200))` from `package:http/testing.dart`. For call verification, use `mocktail`.

## setUp and tearDown
`setUp(() { ... })` runs before each test – create fresh objects there so tests don't affect each other.

## Common mistakes
- **Testing private details** instead of behaviour – tests break on every refactor.
- **Real network calls in unit tests** – slow and flaky.
- **One giant test** – when it fails you don't know why. One behaviour per test.

## Remember it
> **"Arrange, act, assert – one behaviour per test, no network."**

## Mind map
```text
Unit tests
├── test() · group() · setUp() · tearDown()
├── expect(actual, matcher): equals · hasLength · contains · throwsA · closeTo
├── Async: async tests · expectLater · completion
├── Fakes & mocks: implement interfaces · MockClient · mocktail
├── Run: flutter test · coverage (--coverage)
└── Pyramid: many unit · some widget · few integration
```

## Practice
Write a test for `String initials(String name)` that returns `'AR'` for `'Asha Rao'` and `''` for `''`.

**Solution**
```dart
test('initials', () {
  expect(initials('Asha Rao'), 'AR');
  expect(initials(''), '');
});
```

## Connects to
- Next: [Widget Tests](assets/widget_tests.md)
- Before: [Clean Architecture Basics](assets/clean_architecture_basics.md) (fakes need interfaces).

## Reference
- Flutter docs, *Testing*: https://docs.flutter.dev/testing/overview
- Flutter docs, *Unit testing intro*: https://docs.flutter.dev/cookbook/testing/unit/introduction
