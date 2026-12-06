# Exceptions and Error Handling

> **In one line:** `throw` signals a problem, `try/catch/finally` handles it; catch specific types and let programming errors surface.

**Module 7 · Errors** · ⏱ 8 min · After: Classes and Objects

## Why it matters
Networks fail, files are missing, users type letters into number fields. Good apps catch the *expected* failures and show a friendly message instead of a red screen.

## throw, try, catch, finally
```dart
int parseAge(String input) {
  final age = int.tryParse(input);
  if (age == null || age < 0) {
    throw FormatException('Not a valid age: $input');
  }
  return age;
}

void main() {
  try {
    parseAge('abc');
  } on FormatException catch (e) {   // catch a specific type
    print('Bad input: ${e.message}');
  } catch (e, stack) {               // anything else (+ stack trace)
    print('Unexpected: $e');
    rethrow;                         // pass it on
  } finally {
    print('Always runs');            // close files, hide spinners
  }
}
```

## Exception vs Error
| | `Exception` | `Error` |
|---|---|---|
| Meaning | expected failure you can handle | bug in the program |
| Examples | `FormatException`, `SocketException`, `TimeoutException` | `RangeError`, `StateError`, `TypeError` |
| Catch it? | yes, show a message / retry | usually no – fix the code |

## Your own exceptions
```dart
class NetworkException implements Exception {
  const NetworkException(this.message, {this.statusCode});
  final String message;
  final int? statusCode;
  @override
  String toString() => 'NetworkException($statusCode): $message';
}
```

## Async errors
```dart
Future<void> load() async {
  try {
    final data = await fetchLessons();   // errors from await land here
    print(data);
  } on NetworkException catch (e) {
    print('Offline? ${e.message}');
  }
}
```
Without `await`, a failing `Future` is **not** caught by the surrounding `try`.

## In Flutter
Uncaught errors in build show the red error screen in debug. In release, report them with `FlutterError.onError` and `PlatformDispatcher.instance.onError` (e.g. to Crashlytics).

## Common mistakes
- **`catch (e) {}` with an empty body.** Errors vanish silently; at least log them.
- **Catching `Error`s** like `RangeError` instead of fixing the bug.
- **Throwing strings** (`throw 'oops'`). Throw typed exceptions so callers can `on` them.

## Remember it
> **"Throw what you mean, catch what you expect, finally clean up."**

## Mind map
```text
Errors
├── throw: Exception (expected) · Error (bug)
├── try
│   ├── on Type catch (e, stack)
│   ├── catch (e) · rethrow
│   └── finally: always runs
├── Custom: class X implements Exception
└── Async: await inside try · Future.catchError
```

## Practice
1. Write `double divide(int a, int b)` that throws a `DivideByZeroException` (your own type) when `b == 0`, then call it safely.
2. Why should you *not* wrap `list[10]` in `try/catch` to handle a short list?

**Solution**
```dart
class DivideByZeroException implements Exception {
  @override
  String toString() => 'Cannot divide by zero';
}

double divide(int a, int b) {
  if (b == 0) throw DivideByZeroException();
  return a / b;
}

try {
  divide(1, 0);
} on DivideByZeroException catch (e) {
  print(e); // Cannot divide by zero
}

// 2: RangeError is an Error (a bug). Check `index < list.length` instead.
```

## Connects to
- Next track: [Flutter Basics](assets/flutter_project_structure.md)
- Later: [API Error Handling](assets/api_error_handling.md) turns HTTP failures into typed exceptions.

## Reference
- Dart docs, *Error handling*: https://dart.dev/language/error-handling
