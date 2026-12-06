# JSON and Model Classes

> **In one line:** `jsonDecode` turns a JSON string into `Map`/`List`; a model class with `fromJson`/`toJson` turns those maps into typed Dart objects.

**Module 3 · Network** · ⏱ 10 min · After: HTTP Requests, Collections

## Why it matters
Raw maps spread `json['titel']` typos and casts across your UI. One model class per API object puts all parsing in one place and gives you autocomplete and null safety everywhere else.

## Decode and encode
```dart
import 'dart:convert';

final map = jsonDecode('{"id": 1, "title": "Streams"}') as Map<String, dynamic>;
final text = jsonEncode({'id': 1, 'tags': ['dart']});   // '{"id":1,"tags":["dart"]}'
```
JSON → Dart: object → `Map<String, dynamic>`, array → `List<dynamic>`, number → `int`/`double`, `null` → `null`.

## A model class
```dart
class Lesson {
  const Lesson({required this.id, required this.title, this.minutes = 5, this.tags = const []});

  final int id;
  final String title;
  final int minutes;
  final List<String> tags;

  factory Lesson.fromJson(Map<String, dynamic> json) => Lesson(
        id: json['id'] as int,
        title: json['title'] as String,
        minutes: (json['minutes'] as num?)?.toInt() ?? 5,   // optional field
        tags: (json['tags'] as List<dynamic>? ?? const []).cast<String>(),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'minutes': minutes,
        'tags': tags,
      };
}

final lessons = (jsonDecode(body) as List<dynamic>)
    .map((e) => Lesson.fromJson(e as Map<String, dynamic>))
    .toList();
```

## Patterns make it safer (Dart 3)
```dart
factory Lesson.fromJson(Map<String, dynamic> json) {
  if (json case {'id': int id, 'title': String title}) {
    return Lesson(id: id, title: title);
  }
  throw FormatException('Bad lesson JSON: $json');
}
```

## Nested objects
`author: Author.fromJson(json['author'] as Map<String, dynamic>)` – each class parses its own part.

## Code generation (bigger apps)
`json_serializable` (+ `build_runner`) or `freezed` generate `fromJson`/`toJson` from annotations, avoiding hand-written mistakes. Learn the manual way first – the generated code looks the same.

## Big payloads
Decoding megabytes of JSON can drop frames. Parse in a background isolate: `final lessons = await Isolate.run(() => parseLessons(body));`.

## Common mistakes
- **`json['minutes'] as int`** when the server sends `8.0` → cast error. Read numbers as `num` and convert.
- **Assuming fields exist** – make optional fields nullable or give defaults.
- **Parsing in widgets** – keep it in models/repositories.

## Remember it
> **"Decode to maps, map to models, never let maps reach the UI."**

## Mind map
```text
JSON
├── dart:convert: jsonDecode · jsonEncode
├── Shapes: Map<String, dynamic> · List<dynamic>
├── Model: final fields · factory fromJson · toJson
├── Safety: num → toInt · nullable/default · patterns
├── Nested: Child.fromJson
└── Scale: json_serializable · freezed · Isolate.run
```

## Practice
Parse `{"name":"Asha","score":87.5,"badges":["streak"]}` into a `Player` class.

**Solution**
```dart
class Player {
  const Player(this.name, this.score, this.badges);
  final String name;
  final double score;
  final List<String> badges;

  factory Player.fromJson(Map<String, dynamic> j) => Player(
        j['name'] as String,
        (j['score'] as num).toDouble(),
        (j['badges'] as List<dynamic>).cast<String>(),
      );
}
```

## Connects to
- Next: [REST API Integration with a Repository](assets/rest_api_integration.md)
- Before: [Constructors](assets/constructors.md), [Null Safety](assets/null_safety.md).

## Reference
- Flutter docs, *JSON and serialization*: https://docs.flutter.dev/data-and-backend/serialization/json
