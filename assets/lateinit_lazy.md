# lateinit & lazy

> **In one line:** `lateinit var` promises "I'll set this non-null value before I use it"; `val … by lazy` says "compute this the first time someone reads it, then remember it".

**Module 3 · Null safety** · ⏱ 8 min

## Why it matters
Some values cannot be created in the constructor (views, injected dependencies, test fixtures) or are expensive to create (database, parsers). Making them nullable would force `?.` everywhere; these two tools keep the type non-null.

## `lateinit var`
```kotlin
class LessonActivity : AppCompatActivity() {
    private lateinit var adapter: LessonAdapter      // no initial value

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        adapter = LessonAdapter()                    // set later
    }

    fun refresh() = adapter.notifyDataSetChanged()   // used as non-null
}
```
Rules:
- only `var` (it is assigned later)
- only non-null types, and not primitives (`Int`, `Boolean`…) — use `Delegates.notNull()` for those
- reading it before assignment throws `UninitializedPropertyAccessException`

Check it when unsure:
```kotlin
if (::adapter.isInitialized) adapter.notifyDataSetChanged()
```

## `by lazy`
```kotlin
class Repository(private val context: Context) {
    val database: AppDatabase by lazy {
        println("Creating DB once")
        Room.databaseBuilder(context, AppDatabase::class.java, "app.db").build()
    }   // the last expression of the lambda is the value
}
```
- only `val` (the value never changes once computed)
- computed on first access, cached afterwards
- thread-safe by default (`LazyThreadSafetyMode.SYNCHRONIZED`); use `lazy(LazyThreadSafetyMode.NONE) { }` for single-threaded UI code to skip locking

## Side by side
| | `lateinit var` | `val by lazy` |
|---|---|---|
| Mutability | `var` | `val` |
| Who sets the value | you, any time later | the lambda, on first read |
| Primitive types | ❌ | ✅ |
| Nullable types | ❌ | ✅ (allowed but rarely useful) |
| Thread-safety | none | synchronized by default |
| Failure mode | exception if read too early | none (lambda runs on demand) |
| Typical use | DI fields, views, test setup | expensive objects, derived config |

## Other property delegates (preview)
```kotlin
import kotlin.properties.Delegates

var retries: Int by Delegates.notNull()          // lateinit for primitives
var theme: String by Delegates.observable("dark") { _, old, new ->
    println("Theme $old → $new")
}
```
More in [Delegation](assets/delegation.md).

## Compose note
In Compose you do not use `lateinit` for UI state. Use `remember { }` (similar idea to lazy, but per composition) and `mutableStateOf`.

## Common mistakes
- Using `lateinit` to dodge thinking about null — if the value can legitimately be missing, use `T?`.
- `lateinit` on a value that is never re-assigned — `by lazy` or constructor injection is cleaner.
- Heavy work inside `lazy` on the main thread at first access — it still blocks; it just happens later.
- Referencing a `lazy` value that depends on a `lateinit` one before the latter is set.

## Remember it
> **"lateinit = Later I'll set it. lazy = Let it make itself."**

## Mind map
```text
Deferred initialisation
├── lateinit var
│   ├── non-null, non-primitive, var
│   ├── set later (onCreate, DI, @Before)
│   ├── ::x.isInitialized
│   └── early read → UninitializedPropertyAccessException
├── val by lazy { }
│   ├── first read computes, then cached
│   ├── synchronized by default · NONE for UI
│   └── great for expensive objects
└── Other delegates: notNull · observable · vetoable
```

## Practice
1. Which one fits? (a) a `Retrofit` instance built once; (b) a view binding set in `onCreate`; (c) an `Int` max score loaded later.
2. Write a lazy `val greeting` that prints `"computing"` once and returns `"Hi"`.

**Solution**
```kotlin
// (a) by lazy   (b) lateinit var   (c) var maxScore: Int by Delegates.notNull()

val greeting: String by lazy {
    println("computing")
    "Hi"
}
// println(greeting); println(greeting) → "computing" is printed only once
```

## Connects to
- Previous: [Null safety](assets/null_safety.md)
- Next: [Functions](assets/functions_kotlin.md)
- Related: [Delegation](assets/delegation.md), [Classes & constructors](assets/classes_constructors.md)

## Reference
- Kotlin docs, *Properties → Late-initialized properties*: https://kotlinlang.org/docs/properties.html#late-initialized-properties-and-variables
- Kotlin docs, *Delegated properties*: https://kotlinlang.org/docs/delegated-properties.html
