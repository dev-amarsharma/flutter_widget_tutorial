# Project: To-Do App

> **In one line:** build a to-do list with add, complete, delete and persistence – using a form, `Provider` for state and `sqflite` for storage.

**Module 1 · Boss levels** · ⏱ 35 min · After: Form Validation, Provider, SQLite

## Why it matters
Almost every app is "a list of things the user can create, change and delete, saved on the device". Build it once properly and you have a template for notes, habits, shopping lists and more.

## Architecture
```text
UI (TodoPage, AddTodoSheet)
   │ watch / read
TodoStore (ChangeNotifier)        ← state + business rules
   │
TodoDatabase (sqflite)            ← storage only
```

## Step 1 – model
```dart
class Todo {
  final int? id;
  final String title;
  final bool done;
  const Todo({this.id, required this.title, this.done = false});

  Todo copyWith({bool? done}) => Todo(id: id, title: title, done: done ?? this.done);
  Map<String, Object?> toMap() => {'id': id, 'title': title, 'done': done ? 1 : 0};
  factory Todo.fromMap(Map<String, Object?> m) =>
      Todo(id: m['id'] as int, title: m['title'] as String, done: m['done'] == 1);
}
```

## Step 2 – database
```dart
class TodoDatabase {
  late final Database _db;
  Future<void> open() async {
    _db = await openDatabase(
      join(await getDatabasesPath(), 'todos.db'),
      version: 1,
      onCreate: (db, _) => db.execute(
          'CREATE TABLE todos(id INTEGER PRIMARY KEY AUTOINCREMENT, title TEXT NOT NULL, done INTEGER NOT NULL)'),
    );
  }
  Future<List<Todo>> all() async => (await _db.query('todos', orderBy: 'id DESC')).map(Todo.fromMap).toList();
  Future<int> insert(Todo t) => _db.insert('todos', t.toMap()..remove('id'));
  Future<void> update(Todo t) => _db.update('todos', t.toMap(), where: 'id = ?', whereArgs: [t.id]);
  Future<void> delete(int id) => _db.delete('todos', where: 'id = ?', whereArgs: [id]);
}
```

## Step 3 – store
```dart
class TodoStore extends ChangeNotifier {
  TodoStore(this._db);
  final TodoDatabase _db;
  List<Todo> _items = [];
  List<Todo> get items => List.unmodifiable(_items);
  int get remaining => _items.where((t) => !t.done).length;

  Future<void> load() async { _items = await _db.all(); notifyListeners(); }
  Future<void> add(String title) async {
    final id = await _db.insert(Todo(title: title.trim()));
    _items = [Todo(id: id, title: title.trim()), ..._items];
    notifyListeners();
  }
  Future<void> toggle(Todo t) async {
    final updated = t.copyWith(done: !t.done);
    await _db.update(updated);
    _items = [for (final x in _items) x.id == t.id ? updated : x];
    notifyListeners();
  }
  Future<void> remove(Todo t) async {
    await _db.delete(t.id!);
    _items = _items.where((x) => x.id != t.id).toList();
    notifyListeners();
  }
}
```

## Step 4 – wire up and UI
```dart
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final db = TodoDatabase();
  await db.open();
  runApp(ChangeNotifierProvider(create: (_) => TodoStore(db)..load(), child: const TodoApp()));
}

// in TodoPage.build
final store = context.watch<TodoStore>();
ListView.builder(
  itemCount: store.items.length,
  itemBuilder: (context, i) {
    final todo = store.items[i];
    return Dismissible(
      key: ValueKey(todo.id),
      onDismissed: (_) => context.read<TodoStore>().remove(todo),
      child: CheckboxListTile(
        value: todo.done,
        title: Text(todo.title,
            style: todo.done ? const TextStyle(decoration: TextDecoration.lineThrough) : null),
        onChanged: (_) => context.read<TodoStore>().toggle(todo),
      ),
    );
  },
);
```
The add sheet is a `Form` with one `TextFormField` (validator: not empty, max 80 chars) that calls `context.read<TodoStore>().add(text)` and pops.

## Level ups
1. Undo delete with a `SnackBarAction`.
2. Filters (All / Active / Done) with `SegmentedButton`.
3. Due dates with `showDatePicker`.
4. Unit-test `TodoStore` with a fake database.

## Common mistakes
- **`ValueKey(index)` on `Dismissible`** – use the todo's id, or the wrong row disappears.
- **Calling `context.watch` inside callbacks** – use `read` there.
- **Forgetting `WidgetsFlutterBinding.ensureInitialized()`** before opening the database.

## Remember it
> **"Model → storage → store → UI. Each layer only talks to the one below."**

## Mind map
```text
To-Do App
├── Model: Todo · copyWith · toMap/fromMap
├── Storage: sqflite · CREATE TABLE · query/insert/update/delete
├── State: TodoStore (ChangeNotifier) · notifyListeners
├── UI: Provider · watch/read · ListView.builder · Dismissible · CheckboxListTile
├── Input: Form · TextFormField validator · bottom sheet
└── Level ups: undo · filters · due dates · tests
```

## Practice
Add a "Clear completed" button to `TodoStore`.

**Solution**
```dart
Future<void> clearDone() async {
  for (final t in _items.where((t) => t.done)) {
    await _db.delete(t.id!);
  }
  _items = _items.where((t) => !t.done).toList();
  notifyListeners();
}
```

## Connects to
- Next: [Project: Weather App](assets/project_weather_app.md)
- Uses: [Form Validation](assets/form_validation.md), [Provider](assets/provider_basics.md), [SQLite](assets/local_database_sqlite.md).

## Reference
- pub.dev: sqflite – https://pub.dev/packages/sqflite
- pub.dev: provider – https://pub.dev/packages/provider
