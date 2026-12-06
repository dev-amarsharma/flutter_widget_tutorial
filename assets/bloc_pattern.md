# BLoC and Cubit

> **In one line:** BLoC separates business logic from UI: the UI sends *events* (or calls Cubit methods), the logic emits immutable *states*, and widgets rebuild from the state stream.

**Module 2 · Packages** · ⏱ 14 min · After: Provider, Streams

## Why it matters
In larger teams and apps, BLoC's strict "events in, states out" flow makes behaviour predictable, easy to log and easy to test. Many enterprise Flutter apps use `flutter_bloc`.

## Setup
```yaml
dependencies:
  flutter_bloc: ^9.0.0
```

## Cubit: the simple form
```dart
class CounterCubit extends Cubit<int> {
  CounterCubit() : super(0);          // initial state
  void increment() => emit(state + 1);
}
```

## Bloc with events and sealed states
```dart
// States
sealed class LessonsState {}
final class LessonsLoading extends LessonsState {}
final class LessonsLoaded extends LessonsState { LessonsLoaded(this.items); final List<String> items; }
final class LessonsFailed extends LessonsState { LessonsFailed(this.message); final String message; }

// Events
sealed class LessonsEvent {}
final class LessonsRequested extends LessonsEvent {}

class LessonsBloc extends Bloc<LessonsEvent, LessonsState> {
  LessonsBloc(this._repo) : super(LessonsLoading()) {
    on<LessonsRequested>((event, emit) async {
      emit(LessonsLoading());
      try {
        emit(LessonsLoaded(await _repo.fetchTitles()));
      } catch (e) {
        emit(LessonsFailed('$e'));
      }
    });
  }
  final LessonRepository _repo;
}
```

## UI
```dart
BlocProvider(
  create: (context) => LessonsBloc(context.read<LessonRepository>())..add(LessonsRequested()),
  child: BlocBuilder<LessonsBloc, LessonsState>(
    builder: (context, state) => switch (state) {         // exhaustive
      LessonsLoading() => const Center(child: CircularProgressIndicator()),
      LessonsLoaded(:final items) => ListView(children: [for (final t in items) ListTile(title: Text(t))]),
      LessonsFailed(:final message) => Center(child: Text(message)),
    },
  ),
);
```
- `BlocBuilder` – rebuild UI from state.
- `BlocListener` – one-off side effects (SnackBar, navigation).
- `BlocConsumer` – both.
- `context.read<LessonsBloc>().add(LessonsRequested())` – send events.

## Which state solution?
| App size / team | Good fit |
|---|---|
| a screen or two | `setState`, `ValueNotifier` |
| small–medium | Provider |
| medium–large, lots of async | Riverpod |
| large teams, strict flow, auditing | BLoC |
All are valid; consistency inside one app matters more than the choice.

## Common mistakes
- **Mutable state objects** – emit new instances (consider `equatable` for value equality).
- **Navigation inside `BlocBuilder`** – use `BlocListener`.
- **Emitting after the bloc is closed** – await work properly, don't fire-and-forget.

## Remember it
> **"Events in, states out, UI just draws the state."**

## Mind map
```text
BLoC
├── Cubit: methods → emit(state)
├── Bloc: on<Event>(handler) → emit(state)
├── States: sealed classes · immutable · exhaustive switch
├── Widgets: BlocProvider · BlocBuilder · BlocListener · BlocConsumer
├── Send: context.read<B>().add(event)
└── Tests: bloc_test (expect states in order)
```

## Practice
Write a `ThemeCubit extends Cubit<bool>` with `toggle()`.

**Solution**
```dart
class ThemeCubit extends Cubit<bool> {
  ThemeCubit() : super(false);
  void toggle() => emit(!state);
}
```

## Connects to
- Next track: [MediaQuery](assets/mediaquery.md)
- Before: [Enums, Records and Patterns](assets/enums_records_patterns.md). Later: [Clean Architecture](assets/clean_architecture_basics.md).

## Reference
- BLoC library docs: https://bloclibrary.dev
