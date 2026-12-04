# Enum Classes

> **In one line:** an `enum class` defines a fixed set of named constants; each constant is an object that can carry properties and behaviour.

**Module 6 · Classes & objects** · ⏱ 8 min

## Why it matters
Difficulty levels, sort orders, tabs, themes — whenever the options are known and fixed, an enum makes invalid values impossible and lets `when` check every case.

## Basic enum
```kotlin
enum class Difficulty { EASY, NORMAL, HARD }

val d = Difficulty.NORMAL
println(d.name)       // "NORMAL"
println(d.ordinal)    // 1 (position, starting at 0)
```

## Properties and constructors
```kotlin
enum class Medal(val minScore: Int, val emoji: String) {
    GOLD(90, "🥇"),
    SILVER(75, "🥈"),
    BRONZE(50, "🥉");          // semicolon needed before members

    val label get() = "$emoji ${name.lowercase()}"

    companion object {
        fun forScore(score: Int): Medal? = entries.firstOrNull { score >= it.minScore }
    }
}

Medal.forScore(80)?.label     // "🥈 silver"
```

## Iterating and parsing
```kotlin
Difficulty.entries                     // List of all constants (Kotlin 1.9+, preferred)
Difficulty.values()                    // older: allocates a new array each call
Difficulty.valueOf("HARD")             // HARD — throws IllegalArgumentException if unknown
enumValueOf<Difficulty>("EASY")
Difficulty.entries.firstOrNull { it.name == input.uppercase() }   // safe parsing
```

## Exhaustive `when`
```kotlin
fun timeLimit(d: Difficulty): Int = when (d) {
    Difficulty.EASY -> 60
    Difficulty.NORMAL -> 40
    Difficulty.HARD -> 20
}   // no else — add a new constant and the compiler flags this
```

## Per-constant behaviour
```kotlin
enum class Operation(val symbol: String) {
    ADD("+") { override fun apply(a: Int, b: Int) = a + b },
    MULTIPLY("×") { override fun apply(a: Int, b: Int) = a * b };

    abstract fun apply(a: Int, b: Int): Int
}
Operation.MULTIPLY.apply(3, 4)   // 12
```
Enums can also implement interfaces.

## Enum vs sealed class
| | `enum class` | `sealed` class/interface |
|---|---|---|
| Instances | one fixed object per constant | many instances per subtype |
| Different data per case | same properties for all | each subtype has its own |
| `entries`, `valueOf`, ordering | ✅ | ❌ |
| Use for | fixed options (tabs, levels) | states & results (Loading/Success/Error) |

## In Android
```kotlin
enum class Tab(val title: String, val icon: ImageVector) {
    HOME("Home", Icons.Default.Home),
    MAP("Map", Icons.Default.Map),
    PROFILE("Me", Icons.Default.Person),
}

NavigationBar {
    Tab.entries.forEach { tab ->
        NavigationBarItem(
            selected = tab == current,
            onClick = { current = tab },
            icon = { Icon(tab.icon, null) },
            label = { Text(tab.title) },
        )
    }
}
```
Saving enums: store `name`, not `ordinal` — reordering constants changes ordinals.

## Common mistakes
- Persisting `ordinal`.
- `valueOf` on untrusted input without handling the exception.
- Adding `else` to a `when` over an enum — new constants then slip through silently.
- Using enums for data that varies per case — use a sealed hierarchy.

## Remember it
> **"Enums are a menu: fixed dishes, each with its own price."**

## Mind map
```text
Enum classes
├── enum class X { A, B, C }
├── name · ordinal (don't persist)
├── Constructor & properties: A(1), B(2);
├── entries (preferred) · valueOf · enumValueOf<T>
├── when → exhaustive without else
├── Per-constant bodies · abstract funs · interfaces
├── companion object helpers (forScore)
└── vs sealed: fixed options vs states with data
```

## Practice
1. Create `enum class Level(val xpNeeded: Int)` with `BEGINNER(0)`, `PRO(500)`, `MASTER(2000)`, and a function that returns the level for a given XP.
2. Parse `"pro"` safely into a `Level?`.

**Solution**
```kotlin
enum class Level(val xpNeeded: Int) {
    BEGINNER(0), PRO(500), MASTER(2000);
    companion object {
        fun forXp(xp: Int) = entries.last { xp >= it.xpNeeded }
    }
}

val parsed = Level.entries.firstOrNull { it.name.equals("pro", ignoreCase = true) }
```

## Connects to
- Previous: [Data classes](assets/data_classes.md)
- Next: [Sealed classes](assets/sealed_classes.md)
- Related: [if & when](assets/if_when.md), [Companion objects](assets/companion_object.md)

## Reference
- Kotlin docs, *Enum classes*: https://kotlinlang.org/docs/enum-classes.html
