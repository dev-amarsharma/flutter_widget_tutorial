# Null Safety

> **In one line:** a type without `?` can never be `null`; add `?` when a value may be missing, and the compiler makes you handle it.

**Module 3 · Null safety** · ⏱ 10 min · After: final vs const

## Why it matters
"Null reference" crashes are the most common bug in many languages. Dart has **sound null safety** (on by default since Dart 3): if your code compiles, a non-nullable variable really is never null at runtime.

## Nullable vs non-nullable
```dart
String name = 'Asha';  // can never be null
String? nickname;      // may be null, starts as null
// name = null;        // ❌ compile error
nickname = null;       // ✅
```

## Working with nullable values
```dart
String? city;

print(city?.toUpperCase());    // ?.  → null instead of a crash
print(city ?? 'Unknown');      // ??  → fallback value
city ??= 'Pune';               // ??= → assign only if null

if (city != null) {
  print(city.length);          // promoted to String inside the check
}

final len = city!.length;      // !  → "trust me": throws if null
```

## late and required
```dart
class Profile {
  Profile({required this.id, this.bio}); // named + required
  final String id;      // must be given
  final String? bio;    // optional
  late final String cacheKey = 'profile_$id'; // computed on first use
}
```
- `late` promises a value **before first read**; reading too early throws.
- `required` makes a named parameter mandatory.

## Type promotion rules
Dart promotes a local variable after a null check. It **does not** promote public fields (another call could change them). Copy the field into a local first:
```dart
final bio = profile.bio;
if (bio != null) print(bio.length);
```

## Common mistakes
- **Sprinkling `!` to silence errors.** Each `!` is a possible crash. Prefer `??`, `?.` or an early `return`.
- **Making everything nullable "to be safe".** It pushes null checks everywhere. Use `?` only when "missing" is a real state.
- **Expecting a field to promote** after `if (widget.title != null)`. Use a local variable.

## Remember it
> **"? means maybe, ! means I'm sure, ?? means otherwise."**

## Mind map
```text
Null safety
├── Types: T (never null) · T? (maybe null)
├── Operators: ?. · ?? · ??= · ! (assert non-null)
├── Promotion: if (x != null) … (locals only)
├── Keywords: required · late
└── Sound: compiles ⇒ no null in non-nullable types
```

## Practice
1. Print the length of `String? title`, or `0` when it is null, in one expression.
2. Rewrite safely: `void greet(String? n) { print('Hi ' + n!); }`
3. Which line throws? `late String s; print(s);`

**Solution**
```dart
print(title?.length ?? 0);

void greet(String? n) {
  if (n == null) return print('Hi there');
  print('Hi $n');
}

// 3: print(s) throws LateInitializationError: s was never assigned.
```

## Connects to
- Next: [Functions and Parameters](assets/functions_optional_parameters.md)
- Later: [JSON and Model Classes](assets/json_parsing.md) maps optional fields to `T?`.

## Reference
- Dart docs, *Sound null safety*: https://dart.dev/null-safety
- Dart docs, *Understanding null safety*: https://dart.dev/null-safety/understanding-null-safety
