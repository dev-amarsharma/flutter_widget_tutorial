# Strings & String Templates

> **In one line:** a `String` is an immutable sequence of characters; `$name` and `${expression}` drop values straight into text.

**Module 1 · Basics** · ⏱ 8 min · New lesson

## Why it matters
Almost every screen shows text built from data: "Level 3 · 120 XP". Templates replace error-prone `+` concatenation, and the String API covers most text tasks without loops.

## Templates
```kotlin
val name = "Mira"
val xp = 120
println("Hi $name!")                    // simple name
println("Next level in ${200 - xp} XP") // any expression in ${ }
println("Name has ${name.length} letters")
```
`$name.length` would print `Mira.length` — use braces for anything more than a plain name.

## Strings are immutable
Every "change" returns a **new** string:
```kotlin
val s = "kotlin"
val upper = s.uppercase()   // "KOTLIN"; s is still "kotlin"
```
Building text in a loop? Use `buildString` (a `StringBuilder` underneath):
```kotlin
val stars = buildString {
    repeat(3) { append("★") }
    append(" rating")
}
```

## Multiline (raw) strings
Triple quotes keep line breaks and do not process escapes like `\n`:
```kotlin
val json = """
    {
      "id": 1,
      "title": "Kotlin"
    }
""".trimIndent()
```
Use `trimIndent()` to remove the common indentation, or `trimMargin()` with a `|` prefix.

### Dollar signs in raw strings (Kotlin 2.2+)
Raw strings cannot use `\$`. Kotlin 2.2 made **multi-dollar interpolation** stable: with `$$` in front, only `$$` starts a template and a single `$` is plain text.
```kotlin
val price = 5
val text = $$"""Cost: $$$price"""   // "Cost: $5"
```

## Everyday String API
```kotlin
val email = "  Mira@Example.com "
email.trim()                     // "Mira@Example.com"
email.lowercase()                // "  mira@example.com "
"a,b,c".split(",")               // [a, b, c]
"Kotlin".substring(0, 3)         // "Kot"
"Kotlin".take(3)                 // "Kot"
"Kotlin".startsWith("Kot")       // true
"kotlin" in "I love kotlin"      // true  (contains)
"ab".repeat(3)                   // "ababab"
"7".toInt()                      // 7
"x".toIntOrNull()                // null — safe parsing
"   ".isBlank()                  // true
"Kotlin".reversed()              // "niltoK"
"Kotlin"[0]                      // 'K'
```

## Comparing strings
```kotlin
val a = "Hi"; val b = "hi"
a == b                               // false — structural equality (content)
a.equals(b, ignoreCase = true)       // true
a.compareTo(b) < 0                   // ordering
```
Older tutorials write `name.compareTo("Josh") == 0`. In Kotlin just write `name == "Josh"`.

## Formatting numbers
```kotlin
val score = 3.14159
println("%.2f".format(score))        // "3.14"
println("%-8s|".format("left"))      // "left    |"  (- = left-aligned)
println(42.toString().padStart(5, '0')) // "00042"
```

## Common mistakes
- `"$user.name"` prints the object then ".name". Write `"${user.name}"`.
- Using `+` in loops — creates many temporary strings; use `buildString` or `joinToString`.
- `"abc".toInt()` throws `NumberFormatException`; prefer `toIntOrNull()` for user input.
- Comparing with `===` (identity) instead of `==` (content).

## Remember it
> **"Dollar for a name, braces for a brain."** `$x` for a variable, `${...}` when you need to think (call, compute).

## Mind map
```text
Strings
├── Templates: $name · ${expr}
├── Immutable → every op returns a new String
│   └── buildString { } for building
├── Raw strings """ """
│   ├── trimIndent() · trimMargin()
│   └── $$ multi-dollar (Kotlin 2.2+)
├── API: trim · split · take · substring · in · repeat
├── Parse: toInt() · toIntOrNull()
└── Compare: == · equals(ignoreCase) · compareTo
```

## Practice
1. Print `"Mira scored 120 XP (60%)"` from `name`, `xp = 120`, `max = 200`.
2. Turn `listOf("Kotlin", "Compose", "Flow")` into `"Kotlin • Compose • Flow"`.
3. Safely read a level from the text `"12a"` with a default of `1`.

**Solution**
```kotlin
val name = "Mira"; val xp = 120; val max = 200
println("$name scored $xp XP (${xp * 100 / max}%)")

println(listOf("Kotlin", "Compose", "Flow").joinToString(" • "))

val level = "12a".toIntOrNull() ?: 1
```

## Connects to
- Previous: [Primitive types](assets/primitive_types.md)
- Next: [Operators](assets/operators_kotlin.md)
- Related: [Null safety](assets/null_safety.md) (`toIntOrNull` + `?:`), [Extensions](assets/extensions.md)

## Reference
- Kotlin docs, *Strings*: https://kotlinlang.org/docs/strings.html
