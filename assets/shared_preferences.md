# SharedPreferences

> **In one line:** `shared_preferences` stores small key-value settings (bool, int, double, String, List<String>) on the device so they survive app restarts.

**Module 4 · Storage** · ⏱ 8 min · After: Futures

## Why it matters
Theme choice, onboarding seen, last opened lesson, streak count – small things users expect the app to remember. (This app stores your read lessons and XP this way.)

## Setup
```yaml
dependencies:
  shared_preferences: ^2.3.0
```

## Read and write (async API)
```dart
final prefs = SharedPreferencesAsync();

await prefs.setBool('onboarding_done', true);
await prefs.setInt('streak', 5);
await prefs.setStringList('favourites', ['streams', 'listview']);

final done = await prefs.getBool('onboarding_done') ?? false;  // null if missing
final streak = await prefs.getInt('streak') ?? 0;
await prefs.remove('streak');
```
The classic `await SharedPreferences.getInstance()` API (synchronous getters after loading) is still common and fine; `SharedPreferencesWithCache` combines both styles.

## A tiny settings service
```dart
class SettingsStore {
  SettingsStore(this._prefs);
  final SharedPreferencesAsync _prefs;
  static const _darkKey = 'dark_mode';

  Future<bool> isDark() async => await _prefs.getBool(_darkKey) ?? false;
  Future<void> setDark(bool value) => _prefs.setBool(_darkKey, value);
}
```
Keep keys as constants in one class – typos in keys are silent bugs.

## Storing objects
Encode to JSON: `prefs.setString('profile', jsonEncode(profile.toJson()))` and decode with `fromJson`. Fine for one small object; for many records use a database.

## What it is not
| Need | Use instead |
|---|---|
| Passwords, tokens | `flutter_secure_storage` (Keychain / Keystore) |
| Lists of records, queries | SQLite (`sqflite`, `drift`) – see [Local Database](assets/local_database_sqlite.md) |
| Files, images | `path_provider` + `dart:io` |

## Common mistakes
- **Storing secrets** – values are plain text on disk.
- **Forgetting `?? default`** for keys that were never written.
- **Reading prefs in `build`** each frame – load once into state.

## Remember it
> **"Preferences are sticky notes, not a filing cabinet."**

## Mind map
```text
shared_preferences
├── Types: bool · int · double · String · List<String>
├── API: SharedPreferencesAsync · getInstance (cached) · WithCache
├── set… / get… (nullable) / remove / clear
├── Keys as constants · JSON for small objects
└── Not for: secrets → secure storage · records → SQLite
```

## Practice
Save and restore the last opened lesson id; show "Continue: <id>" on start if present.

**Solution**
```dart
const _lastKey = 'last_lesson';

Future<void> saveLast(String id) => SharedPreferencesAsync().setString(_lastKey, id);
Future<String?> loadLast() => SharedPreferencesAsync().getString(_lastKey);

// in initState:
loadLast().then((id) { if (id != null && mounted) setState(() => _continueId = id); });
```

## Connects to
- Next: [Local Database with SQLite](assets/local_database_sqlite.md)
- Before: [Selection controls](assets/selection_controls.md) (settings UI).

## Reference
- Package: shared_preferences – https://pub.dev/packages/shared_preferences
