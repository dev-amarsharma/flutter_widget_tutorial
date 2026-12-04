# Scope Functions: let, run, with, apply, also

> **In one line:** scope functions run a block of code *on an object*; they differ only in **how you refer to the object** (`it` or `this`) and **what they return** (the object or the block's result).

**Module 4 · Functions** · ⏱ 12 min · ⭐ Key lesson

## Why it matters
They are everywhere in Kotlin code: `?.let { }` for nulls, `apply { }` for configuring objects, `also { }` for logging. Choosing the right one makes intent obvious; choosing the wrong one makes code puzzling.

## The whole topic in one table
| Function | Object inside the block | Returns | Typical use |
|---|---|---|---|
| `let` | `it` | lambda result | null checks, transform a value |
| `run` | `this` | lambda result | configure + compute a result |
| `with(obj)` | `this` | lambda result | call many methods on one object |
| `apply` | `this` | **the object** | configure / build an object |
| `also` | `it` | **the object** | side effects: log, validate |

Two questions pick the function:
1. **Do I need the object back, or a result?** object → `apply`/`also`; result → `let`/`run`/`with`.
2. **Do I want `this` or `it`?** configuring the object's own properties → `this`; using the object as an argument → `it`.

## `let` — "with this value, do…"
```kotlin
val name: String? = readName()
val length = name?.let { it.trim().length } ?: 0   // runs only if not null

val numbers = mutableListOf(1, 2, 3)
numbers.map { it * 2 }.filter { it > 3 }.let { println(it) }   // [4, 6]
```

## `apply` — "configure and give me the object"
```kotlin
val player = Player().apply {
    name = "Kai"        // this.name
    level = 3
    xp = 120
}

val intent = Intent(context, LessonActivity::class.java).apply {
    putExtra("lessonId", 42)
    flags = Intent.FLAG_ACTIVITY_SINGLE_TOP
}
```

## `also` — "and also do this"
```kotlin
val user = repository.load(id)
    .also { log("Loaded ${it.name}") }   // returns user unchanged

fun nextId() = counter++.also { println("issued $it") }
```

## `run` — "on this object, compute…"
```kotlin
val summary = player.run {
    "$name is level $level with $xp XP"   // result of the block
}

// run without a receiver: a scoped block that returns a value
val config = run {
    val host = readHost()
    val port = readPort()
    "$host:$port"
}
```

## `with` — "with this object, do several things"
```kotlin
with(binding) {
    titleText.text = lesson.title
    xpText.text = "${lesson.xp} XP"
    progressBar.progress = lesson.progress
}
```
`with` is not an extension, so it does not work with `?.`; use `obj?.run { }` for nullable objects.

## Chaining example
```kotlin
val report = loadScores()          // List<Int>
    .filter { it > 0 }
    .also { println("Valid scores: ${it.size}") }
    .average()
    .let { "Average: %.1f".format(it) }
```

## Correcting common myths
Older material (including a widely shared cookbook) gets some of this wrong:
- `with(per) { per }` — "this received" — the block simply returns `per`; writing `this` (or nothing) is the point of `with`.
- Using `per?.run { … }` on a value declared non-null: the `?.` does nothing. Only use `?.` on nullable values.
- `per?.let { it -> it.age += 1 }` mutates inside `let` — that is the job of `apply`/`also`. `let` is for producing a **new value**.

## Common mistakes
- Nesting scope functions: `a.let { b.apply { c.also { … } } }` — `this`/`it` become unreadable. Extract variables.
- `?.let { } ?: run { }` as an if-else: if the `let` block returns `null`, the `run` block runs too. Use `if (x != null) … else …` when both branches matter.
- Using `apply` and then expecting the lambda's last line to be returned.

## Remember it
> **"A-A return the object: Apply And Also. L-R-W return the result: Let, Run, With."**
> And **"apply/run/with use `this`; let/also use `it`."**

## Mind map
```text
Scope functions
├── Return the OBJECT
│   ├── apply { this } → configure / build
│   └── also  { it }   → side effect, log
├── Return the RESULT
│   ├── let  { it }   → null check (?.let), transform
│   ├── run  { this } → configure + compute (?.run ok)
│   └── with(x) { this } → group calls (not ?.-able)
├── Pick by: need object back? · this or it?
└── Traps: nesting · ?.let ?: run · mutate in let
```

## Practice
Pick the best scope function and write the code:
1. Create a `Paint` and set `color` and `strokeWidth`.
2. Print a nullable `email` in upper case only if not null.
3. Add an item to a list and log the new size, returning the list.

**Solution**
```kotlin
val paint = Paint().apply {
    color = Color.RED
    strokeWidth = 4f
}

email?.let { println(it.uppercase()) }

val list = mutableListOf("a").also {
    it.add("b")
    println("Size now ${it.size}")
}
```

## Connects to
- Previous: [Extensions](assets/extensions.md)
- Next: [Inline functions](assets/inline_functions.md)
- Related: [Null safety](assets/null_safety.md), [Lambdas](assets/lambdas.md)

## Reference
- Kotlin docs, *Scope functions*: https://kotlinlang.org/docs/scope-functions.html
