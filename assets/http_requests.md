# HTTP Requests

> **In one line:** the `http` package sends GET/POST/PUT/DELETE requests and returns a `Response` with a status code and body – always awaited, always checked.

**Module 3 · Network** · ⏱ 10 min · After: Futures

## Why it matters
Most apps talk to a server: news, weather, lessons, payments. Making requests correctly – with status checks, timeouts and headers – is the base of every API integration.

## Setup
```yaml
dependencies:
  http: ^1.2.0
```
Android needs `<uses-permission android:name="android.permission.INTERNET"/>` in the main `AndroidManifest.xml` (Flutter adds it only for debug builds). macOS needs the network client entitlement.

## GET
```dart
import 'package:http/http.dart' as http;

Future<String> fetchPost() async {
  final uri = Uri.https('jsonplaceholder.typicode.com', '/posts/1');
  final response = await http
      .get(uri, headers: {'Accept': 'application/json'})
      .timeout(const Duration(seconds: 10));

  if (response.statusCode == 200) {
    return response.body;                 // a JSON string
  }
  throw Exception('Request failed: ${response.statusCode}');
}
```

## POST with a JSON body
```dart
final response = await http.post(
  Uri.https('api.example.com', '/lessons'),
  headers: {'Content-Type': 'application/json', 'Authorization': 'Bearer $token'},
  body: jsonEncode({'title': 'Streams', 'minutes': 11}),
);
if (response.statusCode == 201) print('created');
```

## Query parameters
```dart
final uri = Uri.https('api.example.com', '/search', {'q': 'list view', 'page': '2'});
// https://api.example.com/search?q=list%20view&page=2  (encoded for you)
```

## Status codes to know
| Code | Meaning |
|---|---|
| 200 / 201 / 204 | OK / Created / No content |
| 400 / 422 | bad request / validation error |
| 401 / 403 | not signed in / not allowed |
| 404 | not found |
| 429 | too many requests |
| 5xx | server problem – maybe retry |

## Reuse a client
For many requests create one `http.Client()` and `close()` it when done; it reuses connections. Popular alternatives: `dio` (interceptors, cancel tokens) and generated clients.

## Common mistakes
- **Not checking `statusCode`** – a 404 HTML page then fails as "FormatException" when parsing.
- **Building URLs by string concatenation** – spaces and `&` break. Use `Uri.https` with query maps.
- **Calling the API from `build`**.
- **Secrets in the app** – API keys shipped in an app can be extracted. Keep real secrets on a server.

## Remember it
> **"Uri in, await, check status, then parse."**

## Mind map
```text
HTTP
├── package:http as http
├── Verbs: get · post · put · patch · delete
├── Request: Uri.https(host, path, query) · headers · body (jsonEncode)
├── Response: statusCode · body · headers
├── Safety: timeout · status check · INTERNET permission
└── Scale: one Client · dio · interceptors
```

## Practice
GET `https://jsonplaceholder.typicode.com/todos?userId=1` and print how many todos came back.

**Solution**
```dart
final uri = Uri.https('jsonplaceholder.typicode.com', '/todos', {'userId': '1'});
final res = await http.get(uri);
if (res.statusCode == 200) {
  final list = jsonDecode(res.body) as List<dynamic>;
  print(list.length); // 20
}
```

## Connects to
- Next: [JSON and Model Classes](assets/json_parsing.md)
- Later: [API Error Handling](assets/api_error_handling.md).

## Reference
- Flutter docs, *Fetch data from the internet*: https://docs.flutter.dev/cookbook/networking/fetch-data
- Package: http – https://pub.dev/packages/http
