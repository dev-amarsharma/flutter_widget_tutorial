# Delegation (`by`)

> **In one line:** `by` hands work to another object — **class delegation** forwards a whole interface to a helper, and **property delegation** forwards a property's get/set to a delegate like `lazy`, `observable` or `viewModels()`.

**Module 6 · Classes & objects** · ⏱ 10 min · New lesson

## Why it matters
Delegation is Kotlin's built-in "composition over inheritance". Android uses property delegates constantly: `by viewModels()`, `by remember { }`, `by collectAsStateWithLifecycle()`, `by lazy`.

## Class delegation
Implement an interface by forwarding to an existing object, overriding only what you need:
```kotlin
interface Logger { fun log(msg: String); fun warn(msg: String) }

class ConsoleLogger : Logger {
    override fun log(msg: String) = println(msg)
    override fun warn(msg: String) = println("WARN $msg")
}

class TimestampLogger(base: Logger) : Logger by base {   // forward everything...
    override fun log(msg: String) = println("${System.currentTimeMillis()} $msg") // ...except this
}
```
The compiler generates `warn()` that calls `base.warn()`. Note: inside the delegate, `this` is the delegate, not the wrapper — overriding in the wrapper does not change calls the delegate makes to itself.

A classic use — a list that counts additions without extending `ArrayList`:
```kotlin
class CountingList<T>(private val inner: MutableList<T> = mutableListOf()) :
    MutableList<T> by inner {
    var added = 0; private set
    override fun add(element: T): Boolean { added++; return inner.add(element) }
}
```

## Property delegation
`val/var name: Type by delegate` — reads call `getValue`, writes call `setValue` on the delegate.

### Standard delegates
```kotlin
val config: Config by lazy { loadConfig() }               // computed once

var score: Int by Delegates.observable(0) { _, old, new ->
    println("score $old → $new")
}

var age: Int by Delegates.vetoable(0) { _, _, new -> new >= 0 }   // reject negatives

var token: String by Delegates.notNull()                   // like lateinit

class User(map: Map<String, Any?>) {                       // read from a map
    val name: String by map
    val age: Int by map
}
```

### Delegating to another property
```kotlin
class Settings {
    var newName = ""
    @Deprecated("Use newName") var oldName: String by this::newName
}
```

### Android & Compose delegates
```kotlin
class LessonActivity : ComponentActivity() {
    private val viewModel: LessonViewModel by viewModels()
}

@Composable
fun Counter() {
    var count by remember { mutableIntStateOf(0) }    // getValue/setValue on State
    val state by viewModel.state.collectAsStateWithLifecycle()
    Button(onClick = { count++ }) { Text("$count") }
}
```
(`by` with `State` needs `import androidx.compose.runtime.getValue` / `setValue`.)

## Writing your own delegate
```kotlin
class Trimmed {
    private var value = ""
    operator fun getValue(thisRef: Any?, property: KProperty<*>) = value
    operator fun setValue(thisRef: Any?, property: KProperty<*>, newValue: String) {
        value = newValue.trim()
    }
}

class Form { var email: String by Trimmed() }
```
Or implement `ReadWriteProperty<Any?, String>` for a typed contract.

## Common mistakes
- Using inheritance to reuse code when `by` would keep classes small and final.
- Forgetting Compose's `getValue`/`setValue` imports.
- Assuming the delegate sees overrides made in the wrapper class.

## Remember it
> **"`by` = 'let someone else do it'. Classes delegate jobs, properties delegate storage."**

## Mind map
```text
Delegation (by)
├── Class delegation: class A(b: I) : I by b
│   ├── override only what changes
│   └── composition over inheritance
├── Property delegation: val x by delegate
│   ├── lazy · observable · vetoable · notNull
│   ├── by map · by this::other
│   └── Android: by viewModels() · by remember · by collectAsState…
└── Custom: operator getValue/setValue · ReadWriteProperty
```

## Practice
1. Make `var volume: Int` that only accepts values 0–100 using `vetoable`.
2. Create `class LoudLogger(l: Logger) : Logger by l` that upper-cases only `warn`.

**Solution**
```kotlin
var volume: Int by Delegates.vetoable(50) { _, _, new -> new in 0..100 }

class LoudLogger(private val l: Logger) : Logger by l {
    override fun warn(msg: String) = l.warn(msg.uppercase())
}
```

## Connects to
- Previous: [Companion objects](assets/companion_object.md)
- Next: [Generics](assets/generics_kotlin.md)
- Related: [lateinit & lazy](assets/lateinit_lazy.md), [remember](assets/remember.md), [Inheritance & interfaces](assets/inheritance_interfaces.md)

## Reference
- Kotlin docs, *Delegation*: https://kotlinlang.org/docs/delegation.html
- Kotlin docs, *Delegated properties*: https://kotlinlang.org/docs/delegated-properties.html
