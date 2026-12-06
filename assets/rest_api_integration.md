# REST API Integration with a Repository

> **In one line:** put HTTP and JSON code in a *repository* class that returns models; screens call the repository and only deal with loading, data and error states.

**Module 3 · Network** · ⏱ 12 min · After: JSON, FutureBuilder

## Why it matters
When widgets call `http.get` directly, URLs, parsing and error handling end up copied across screens and impossible to test. A repository is the first step to a clean architecture – and makes swapping in a fake for tests trivial.

## The layers
```text
UI (widgets) ──calls──▶ Repository ──uses──▶ ApiClient (http)
     ▲                       │
     └──── models / errors ──┘
```

## ApiClient: the only place that knows HTTP
```dart
class ApiClient {
  ApiClient({http.Client? client, this.baseHost = 'jsonplaceholder.typicode.com'})
      : _client = client ?? http.Client();

  final http.Client _client;
  final String baseHost;

  Future<dynamic> getJson(String path, [Map<String, String>? query]) async {
    final res = await _client
        .get(Uri.https(baseHost, path, query))
        .timeout(const Duration(seconds: 10));
    if (res.statusCode != 200) {
      throw ApiException('GET $path failed', statusCode: res.statusCode);
    }
    return jsonDecode(res.body);
  }
}

class ApiException implements Exception {
  const ApiException(this.message, {this.statusCode});
  final String message;
  final int? statusCode;
  @override
  String toString() => message;
}
```

## Repository: speaks in models
```dart
class Post {
  const Post({required this.id, required this.title});
  final int id;
  final String title;
  factory Post.fromJson(Map<String, dynamic> j) =>
      Post(id: j['id'] as int, title: j['title'] as String);
}

class PostRepository {
  PostRepository(this._api);
  final ApiClient _api;

  Future<List<Post>> fetchPosts({int page = 1}) async {
    final data = await _api.getJson('/posts', {'_page': '$page', '_limit': '20'});
    return (data as List<dynamic>)
        .map((e) => Post.fromJson(e as Map<String, dynamic>))
        .toList();
  }
}
```

## UI: just states
```dart
late Future<List<Post>> _posts = widget.repository.fetchPosts();

FutureBuilder<List<Post>>(
  future: _posts,
  builder: (context, s) => switch (s) {
    AsyncSnapshot(hasError: true) => Center(child: Text('${s.error}')),
    AsyncSnapshot(:final data?) => RefreshIndicator(
        onRefresh: () async {
          final next = widget.repository.fetchPosts();
          setState(() => _posts = next);
          await next;
        },
        child: ListView(children: [for (final p in data) ListTile(title: Text(p.title))]),
      ),
    _ => const Center(child: CircularProgressIndicator()),
  },
);
```

## Testability for free
Because the repository receives its `ApiClient` (and the client an `http.Client`), a test can pass `MockClient` from `package:http/testing.dart` – no network needed. See [Unit Tests](assets/unit_tests.md).

## Common mistakes
- **`http.get` inside widgets.**
- **Returning raw `Map`s from the repository.**
- **Creating a new repository in every `build`** – create it once and pass it down (or provide it, see [Provider](assets/provider_basics.md)).

## Remember it
> **"Widgets ask, repositories fetch, models travel."**

## Mind map
```text
REST integration
├── ApiClient: base URL · headers · timeout · status → ApiException
├── Repository: methods return models (fetchPosts)
├── Models: fromJson / toJson
├── UI: FutureBuilder · loading/data/error/empty · refresh
└── Tests: inject http.Client → MockClient
```

## Practice
Add `Future<Post> fetchPost(int id)` to the repository.

**Solution**
```dart
Future<Post> fetchPost(int id) async {
  final data = await _api.getJson('/posts/$id');
  return Post.fromJson(data as Map<String, dynamic>);
}
```

## Connects to
- Next: [API Error Handling](assets/api_error_handling.md)
- Later: [Clean Architecture Basics](assets/clean_architecture_basics.md), [Weather App project](assets/project_weather_app.md).

## Reference
- Flutter docs, *App architecture guide*: https://docs.flutter.dev/app-architecture/guide
