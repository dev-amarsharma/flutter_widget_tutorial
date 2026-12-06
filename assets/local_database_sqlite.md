# Local Database with SQLite

> **In one line:** SQLite is a small SQL database inside your app; with `sqflite` you create tables, insert, query, update and delete rows that persist offline.

**Module 4 · Storage** · ⏱ 12 min · After: SharedPreferences, JSON

## Why it matters
Notes, todos, cached articles, offline-first data – anything with many records, sorting or searching needs a real database. SQLite is built into Android and iOS and is fast and reliable.

## Setup
```yaml
dependencies:
  sqflite: ^2.4.0
  path: ^1.9.0
```
(`sqflite` runs on Android, iOS and macOS. For desktop/web, or for type-safe queries, look at `drift`.)

## Open and create
```dart
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

Future<Database> openTodoDb() async {
  final path = p.join(await getDatabasesPath(), 'todos.db');
  return openDatabase(
    path,
    version: 1,
    onCreate: (db, version) => db.execute('''
      CREATE TABLE todos(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT NOT NULL,
        done INTEGER NOT NULL DEFAULT 0
      )
    '''),
  );
}
```

## A model and a DAO
```dart
class Todo {
  const Todo({this.id, required this.title, this.done = false});
  final int? id;
  final String title;
  final bool done;

  Map<String, Object?> toMap() => {'id': id, 'title': title, 'done': done ? 1 : 0};
  factory Todo.fromMap(Map<String, Object?> m) =>
      Todo(id: m['id'] as int, title: m['title'] as String, done: m['done'] == 1);
}

class TodoDao {
  TodoDao(this.db);
  final Database db;

  Future<int> insert(Todo t) => db.insert('todos', t.toMap()..remove('id'));

  Future<List<Todo>> all() async {
    final rows = await db.query('todos', orderBy: 'done, id DESC');
    return rows.map(Todo.fromMap).toList();
  }

  Future<void> toggle(Todo t) => db.update(
        'todos',
        {'done': t.done ? 0 : 1},
        where: 'id = ?',
        whereArgs: [t.id],          // ? placeholders prevent SQL injection
      );

  Future<void> delete(int id) => db.delete('todos', where: 'id = ?', whereArgs: [id]);
}
```
SQLite has no boolean type – store `0`/`1`.

## Schema changes
Bump `version` and handle `onUpgrade: (db, oldV, newV) { if (oldV < 2) db.execute('ALTER TABLE todos ADD COLUMN due TEXT'); }`. Never delete user data on upgrade.

## Keep the UI in sync
After each change reload the list (`setState(() => _todos = dao.all())`) or expose a stream / notifier from a repository.

## Common mistakes
- **Building SQL with string interpolation** (`"WHERE title = '$t'"`) – use `whereArgs`.
- **Opening the database many times** – open once and share it.
- **Forgetting migrations** – a changed `CREATE TABLE` does nothing for existing users.

## Remember it
> **"Open once, map rows to models, always use ? for values."**

## Mind map
```text
SQLite (sqflite)
├── openDatabase(path, version, onCreate, onUpgrade)
├── CRUD: insert · query(where, orderBy) · update · delete · rawQuery
├── Safety: whereArgs ? placeholders · transactions
├── Models: toMap / fromMap · bool ↔ 0/1
└── Alternatives: drift (typed) · isar/hive · Firestore (cloud)
```

## Practice
Write `Future<int> countOpen()` returning how many todos are not done.

**Solution**
```dart
Future<int> countOpen() async {
  final rows = await db.rawQuery('SELECT COUNT(*) AS n FROM todos WHERE done = 0');
  return rows.first['n'] as int;
}
```

## Connects to
- Next track: [Lifting State Up](assets/lifting_state_up.md)
- Project: [Todo App with Storage](assets/project_todo_app.md).

## Reference
- Flutter docs, *Persist data with SQLite*: https://docs.flutter.dev/cookbook/persistence/sqlite
- Package: sqflite – https://pub.dev/packages/sqflite
