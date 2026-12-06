# API Error Handling

> **In one line:** turn every failure – no internet, timeout, bad status, bad JSON – into a small set of typed errors, then show each with a clear message and a retry.

**Module 3 · Network** · ⏱ 9 min · After: REST API Integration, Exceptions

## Why it matters
Networks fail all the time: tunnels, airplane mode, server deploys. Users forgive failures; they don't forgive spinners that spin forever or "Exception: SocketException…" on screen.

## A typed failure model
```dart
sealed class ApiFailure implements Exception {
  const ApiFailure(this.message);
  final String message;
}
class NoConnection extends ApiFailure { const NoConnection() : super('You are offline.'); }
class TimedOut extends ApiFailure { const TimedOut() : super('The server took too long.'); }
class ServerError extends ApiFailure {
  const ServerError(this.statusCode) : super('Server error ($statusCode).');
  final int statusCode;
}
class BadData extends ApiFailure { const BadData() : super('Unexpected data from the server.'); }
```

## Map low-level errors in one place
```dart
Future<dynamic> getJson(Uri uri) async {
  try {
    final res = await _client.get(uri).timeout(const Duration(seconds: 10));
    if (res.statusCode != 200) throw ServerError(res.statusCode);
    return jsonDecode(res.body);
  } on SocketException {           // dart:io (not on web)
    throw const NoConnection();
  } on http.ClientException {
    throw const NoConnection();
  } on TimeoutException {
    throw const TimedOut();
  } on FormatException {
    throw const BadData();
  }
}
```

## Show it nicely
```dart
Widget errorView(Object error, VoidCallback retry) {
  final (icon, text) = switch (error) {
    NoConnection() => (Icons.wifi_off, error.message),
    TimedOut() => (Icons.timer_off, error.message),
    ApiFailure(:final message) => (Icons.cloud_off, message),
    _ => (Icons.error_outline, 'Something went wrong.'),
  };
  return Column(mainAxisSize: MainAxisSize.min, children: [
    Icon(icon, size: 48),
    Text(text, textAlign: TextAlign.center),
    FilledButton(onPressed: retry, child: const Text('Try again')),
  ]);
}
```

## Retry with backoff (for idempotent GETs)
```dart
Future<T> retry<T>(Future<T> Function() run, {int attempts = 3}) async {
  for (var i = 1; ; i++) {
    try {
      return await run();
    } on ApiFailure catch (e) {
      if (i >= attempts || e is BadData) rethrow;
      await Future.delayed(Duration(milliseconds: 300 * (1 << i))); // 600, 1200…
    }
  }
}
```

## Checklist
- Timeouts on every request.
- Status codes checked before parsing.
- Messages a person understands; technical details go to logs/crash reporting.
- Cached data shown when offline, with a small "offline" banner.

## Common mistakes
- **Catching everything and returning an empty list** – the user sees "no lessons" instead of "you're offline".
- **Retrying POSTs automatically** – may create duplicates.
- **Showing `e.toString()`** of low-level exceptions to users.

## Remember it
> **"Catch low, translate once, show kindly, offer retry."**

## Mind map
```text
API errors
├── Sources: offline · timeout · 4xx/5xx · bad JSON
├── Map once → sealed ApiFailure (NoConnection · TimedOut · ServerError · BadData)
├── UI: icon + human message + retry
├── Retry with backoff (GET only)
└── Offline: cached data + banner
```

## Practice
Make 401 responses throw a `NotSignedIn` failure so the app can open the login screen.

**Solution**
```dart
class NotSignedIn extends ApiFailure { const NotSignedIn() : super('Please sign in again.'); }

if (res.statusCode == 401) throw const NotSignedIn();
```

## Connects to
- Next: [SharedPreferences](assets/shared_preferences.md)
- Later: [Pagination](assets/pagination_infinite_scroll.md), [Weather App project](assets/project_weather_app.md).

## Reference
- Dart docs, *Error handling*: https://dart.dev/language/error-handling
