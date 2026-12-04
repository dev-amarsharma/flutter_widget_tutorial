# Null Safety

> **In one line:** in Kotlin a type cannot hold `null` unless you add `?` — and then the compiler makes you deal with the null before you use the value.

**Module 3 · Null safety** · ⏱ 10 min · ⭐ Key lesson

## Why it matters
`NullPointerException` was the most common crash in Java Android apps. Kotlin moves the problem from runtime to compile time: if it compiles, you have already decided what happens when a value is missing.

## Nullable vs non-null types
```kotlin
var name: String = "Kai"
// name = null            // ❌ compile error
var nickname: String? = null   // ✅ String? = String or null
// nickname.length        // ❌ compile error: only safe (?.) or non-null asserted (!!) calls are allowed
```

## The toolbox
| Tool | Syntax | Result when null |
|---|---|---|
| Safe call | `a?.length` | `null` |
| Elvis | `a ?: "default"` | the right side |
| Not-null assertion | `a!!.length` | throws `NullPointerException` |
| Null check + smart cast | `if (a != null) a.length` | branch skipped |
| `let` | `a?.let { use(it) }` | block skipped |
| Safe cast | `x as? String` | `null` |

```kotlin
val nickname: String? = fetchNickname()

val len: Int? = nickname?.length               // Int?
val shown: String = nickname ?: "Guest"        // String
val upper = nickname?.trim()?.uppercase()      // chains stop at the first null

nickname?.let { println("Hi $it") }            // only runs for non-null

if (nickname != null) {
    println(nickname.length)                   // smart cast to String
}
```

## Elvis with `return` or `throw`
The right side of `?:` can stop the function — perfect for early exits:
```kotlin
fun greet(user: User?) {
    val name = user?.name ?: return          // nothing to do without a name
    val id = user?.id ?: throw IllegalArgumentException("No id")
    println("Hello $name ($id)")
}
```

## Null-friendly standard functions
```kotlin
"12".toIntOrNull()            // 12, or null for "abc"
list.firstOrNull()            // null for an empty list
list.getOrNull(5)             // null when out of bounds
map["key"]                    // Map.get returns V?
listOf("a", null, "b").filterNotNull()   // [a, b]
name.isNullOrBlank()          // true for null, "" or "  "
requireNotNull(token) { "Token missing" } // throws IllegalArgumentException with message
checkNotNull(state)                       // throws IllegalStateException
```

## Collections and nullability
| Type | Means |
|---|---|
| `List<String?>` | the list exists, items may be null |
| `List<String>?` | the list itself may be null |
| `List<String?>?` | both may be null |

Prefer an empty list over a nullable list: `emptyList()` needs no null checks.

## Platform types (Java interop)
Values from Java APIs show as `String!` — Kotlin does not know if they can be null. Decide immediately:
```kotlin
val title: String? = javaBundle.getString("title")   // treat as nullable to be safe
```

## Why `!!` is a smell
```kotlin
val length = nickname!!.length   // "I promise it's not null" — a crash if you're wrong
```
Valid uses are rare (e.g. tests). Each `!!` should make you ask: *what should really happen if it is null?*

## In Android
```kotlin
// Navigation argument that may be missing
val lessonId = backStackEntry.arguments?.getString("lessonId") ?: return

// UI state with an optional error
data class ScreenState(val items: List<Lesson> = emptyList(), val error: String? = null)
state.error?.let { message -> ErrorBanner(message) }
```

## Common mistakes
- Spreading `!!` everywhere.
- Making every field nullable "to be safe" — then every caller needs checks. Only fields that can really be absent should be `?`.
- `if (a?.length == null)` to test null — works, but `if (a == null)` is clearer. (An older tutorial uses the first form.)
- Forgetting that `a?.b ?: c` returns `c` also when `b` itself is null.

## Remember it
> **"`?.` asks, `?:` answers, `!!` gambles."**

## Mind map
```text
Null safety
├── Types: String (never null) · String? (maybe)
├── Operators
│   ├── ?.  safe call → null
│   ├── ?:  Elvis → default / return / throw
│   └── !!  assert → may crash
├── Smart cast: if (x != null) · x?.let { }
├── Helpers: toIntOrNull · firstOrNull · getOrNull
│   ├── filterNotNull · isNullOrBlank
│   └── requireNotNull · checkNotNull
├── Collections: List<T?> vs List<T>?
└── Java interop: platform types T!
```

## Practice
1. Return the length of a nullable string, or `0`.
2. Refactor without `!!`:
```kotlin
fun show(user: User?) {
    println(user!!.name!!.uppercase())
}
```
3. Parse `"42"` and `"x"` to Int with a default of `-1`.

**Solution**
```kotlin
fun len(s: String?): Int = s?.length ?: 0

fun show(user: User?) {
    val name = user?.name ?: return
    println(name.uppercase())
}

val a = "42".toIntOrNull() ?: -1   // 42
val b = "x".toIntOrNull() ?: -1    // -1
```

## Connects to
- Previous: [Ranges](assets/ranges.md)
- Next: [lateinit & lazy](assets/lateinit_lazy.md)
- Related: [Scope functions](assets/scope_functions.md) (`?.let`), [Type casting](assets/type_casting.md) (`as?`)

## Reference
- Kotlin docs, *Null safety*: https://kotlinlang.org/docs/null-safety.html
