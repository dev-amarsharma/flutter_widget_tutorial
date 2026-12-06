# Clean Architecture Basics

> **In one line:** split the app into layers – **UI**, **logic/state**, **domain** (optional) and **data** – where each layer only talks to the one below through simple interfaces, so code is easy to change and test.

**Module 3 · Structure** · ⏱ 14 min · After: Provider, REST API Integration

## Why it matters
Small apps survive with everything in widgets. Real apps change: a new backend, offline caching, a redesign. Layers let you swap one part without rewriting the others – and test logic without a phone.

## The layers (Flutter's recommended shape)
```text
┌ UI layer ───────────────────────────────┐
│ Views (widgets)  ◀── watch ── ViewModel │  presentation state, user actions
└──────────────────────────────┬──────────┘
                               ▼ calls
┌ Domain (optional) ──────────────────────┐
│ Use cases: AddLessonToFavourites        │  business rules shared by screens
└──────────────────────────────┬──────────┘
                               ▼ calls
┌ Data layer ─────────────────────────────┐
│ Repositories (single source of truth)   │  combine, cache, map to models
│   └─ Services: API client · DB · prefs  │  raw access
└─────────────────────────────────────────┘
```
**Dependency rule:** arrows point down. The data layer never imports widgets.

## Folder structure (feature-first)
```text
lib/
├── data/
│   ├── services/       api_client.dart · lesson_dao.dart
│   └── repositories/   lesson_repository.dart
├── domain/models/      lesson.dart
├── ui/
│   ├── lessons/        lessons_view_model.dart · lessons_screen.dart
│   └── core/           theme.dart · widgets/
└── main.dart           ← wires everything (dependency injection)
```

## Code sketch
```dart
// data: contract + implementation
abstract interface class LessonRepository {
  Future<List<Lesson>> lessons();
  Future<void> toggleFavourite(String id);
}

class LessonRepositoryImpl implements LessonRepository {
  LessonRepositoryImpl(this._api, this._dao);
  final ApiClient _api;
  final LessonDao _dao;

  @override
  Future<List<Lesson>> lessons() async {
    try {
      final fresh = await _api.fetchLessons();
      await _dao.saveAll(fresh);              // cache
      return fresh;
    } on ApiFailure {
      return _dao.all();                      // offline fallback
    }
  }

  @override
  Future<void> toggleFavourite(String id) => _dao.toggleFavourite(id);
}

// UI: view model holds UI state
class LessonsViewModel extends ChangeNotifier {
  LessonsViewModel(this._repo);
  final LessonRepository _repo;               // depends on the interface

  List<Lesson> lessons = [];
  bool loading = false;

  Future<void> load() async {
    loading = true; notifyListeners();
    lessons = await _repo.lessons();
    loading = false; notifyListeners();
  }
}

// main.dart: wiring
MultiProvider(providers: [
  Provider<LessonRepository>(create: (_) => LessonRepositoryImpl(ApiClient(), LessonDao(db))),
  ChangeNotifierProvider(create: (c) => LessonsViewModel(c.read<LessonRepository>())..load()),
], child: const App());
```

## Why it pays off
- Tests give `LessonsViewModel` a `FakeLessonRepository` – no network.
- Switching REST → Firestore touches one class.
- Widgets stay dumb: render state, forward taps.

## Don't over-engineer
A 3-screen app doesn't need use cases for every call. Start with **UI + ViewModel + Repository**; add a domain layer when logic is shared or complex.

## Common mistakes
- **Widgets calling services directly** (skipping the repository).
- **Repositories returning DTOs/JSON maps** to the UI.
- **Circular imports** between layers.

## Remember it
> **"Views draw, ViewModels decide, Repositories remember, Services fetch."**

## Mind map
```text
Clean architecture
├── UI: View (widgets) + ViewModel (state, commands)
├── Domain (optional): use cases · models
├── Data: Repository (source of truth, cache) → Services (API, DB)
├── Dependency rule: only downward, via interfaces
├── DI: Provider / Riverpod / get_it wiring in main
└── Payoff: testable · swappable · readable
```

## Practice
Write a `FakeLessonRepository` for tests that returns two lessons.

**Solution**
```dart
class FakeLessonRepository implements LessonRepository {
  final favs = <String>{};
  @override
  Future<List<Lesson>> lessons() async =>
      const [Lesson(id: 'a', title: 'Dart'), Lesson(id: 'b', title: 'Widgets')];
  @override
  Future<void> toggleFavourite(String id) async {
    if (!favs.remove(id)) favs.add(id);
  }
}
```

## Connects to
- Next: [Platform Channels](assets/platform_channels.md)
- Later: [Unit Tests](assets/unit_tests.md).

## Reference
- Flutter docs, *App architecture guide*: https://docs.flutter.dev/app-architecture/guide
