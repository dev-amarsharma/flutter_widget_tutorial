# Maps

> **In one line:** a `Map` stores **key → value** pairs with unique keys, so you can look values up by key instead of searching.

**Module 5 · Collections** · ⏱ 8 min

## Why it matters
Scores per player, progress per lesson, cached responses per URL, translations per language — any "lookup table" is a map.

## Creating maps
```kotlin
val xp = mapOf("Kai" to 120, "Mira" to 90)       // `to` makes a Pair
val cache = mutableMapOf<String, String>()
val empty = emptyMap<String, Int>()
val built = buildMap {
    put("easy", 1)
    put("hard", 3)
}
```
`mapOf`/`mutableMapOf` keep insertion order (`LinkedHashMap`). `hashMapOf` does not; `sortedMapOf` sorts by key.

## Reading
```kotlin
xp["Kai"]                         // 120
xp["Zoe"]                         // null — Map.get returns V?
xp.getValue("Zoe")                // throws NoSuchElementException
xp.getOrDefault("Zoe", 0)         // 0
xp.getOrElse("Zoe") { 0 }         // 0 (lazy default)
"Kai" in xp                       // containsKey
xp.containsValue(90)              // true
xp.keys; xp.values; xp.entries
```

## Writing (MutableMap)
```kotlin
val scores = mutableMapOf("CHCH" to 50_000)
scores["DUN"] = 118_500          // add
scores["CHCH"] = 389_700         // replace
scores.remove("GIS")             // remove (no error if missing)
scores.getOrPut("AKL") { 0 }     // read or insert a default
scores["DUN"] = (scores["DUN"] ?: 0) + 1   // counter pattern
```

## Iterating
```kotlin
for ((name, points) in xp) println("$name → $points")
xp.forEach { (name, points) -> println("$name → $points") }
```

## Transforming
```kotlin
xp.filter { (_, v) -> v > 100 }          // {Kai=120}
xp.mapValues { (_, v) -> v / 10 }        // {Kai=12, Mira=9}
xp.mapKeys { (k, _) -> k.uppercase() }
xp.maxByOrNull { it.value }?.key         // "Kai"
xp.toList()                              // [(Kai, 120), (Mira, 90)]
```

## Building maps from lists
```kotlin
val lessons = listOf(Lesson("a", "Kotlin"), Lesson("b", "Compose"))
lessons.associateBy { it.id }            // id → Lesson
lessons.associate { it.id to it.title }  // id → title
lessons.groupBy { it.category }          // category → List<Lesson>
words.groupingBy { it }.eachCount()      // word → count
```

## Don't use maps as objects
Older tutorials put records in `MutableMap<String, Any>` (`m["id"] = 101; m["name"] = "Jaideep"`) and then cast values back with `as Int`. That loses type safety. Use a data class:
```kotlin
data class Member(val id: Int, val name: String, val active: Boolean)
val members = listOf(Member(101, "Jaideep", true), Member(102, "Josh", true))
val found = members.filter { it.name == "Jaideep" && it.id == 101 }
```

## Common mistakes
- `map[key]!!` — handle the missing case with `?:` or `getOrPut`.
- Mutable objects as keys whose `hashCode` changes.
- `Map<String, Any>` instead of a data class.
- Expecting `hashMapOf` to keep order.

## Remember it
> **"A Map is a dictionary: look up the word (key), read the meaning (value)."**

## Mind map
```text
Maps
├── key → value · keys unique
├── Create: mapOf(k to v) · mutableMapOf · buildMap
├── Read: m[k] (V?) · getOrDefault · getOrElse · getValue
├── Write: m[k] = v · remove · getOrPut
├── Iterate: for ((k, v) in m)
├── Transform: filter · mapValues · mapKeys · maxByOrNull
├── From lists: associateBy · associate · groupBy · groupingBy
└── Prefer data classes over Map<String, Any>
```

## Practice
1. Count letters in `"banana"` → `{b=1, a=3, n=2}`.
2. Build a map `title → minutes` from a list of lessons, then find the longest lesson's title.

**Solution**
```kotlin
val counts = "banana".groupingBy { it }.eachCount()

val minutes = lessons.associate { it.title to it.minutes }
val longest = minutes.maxByOrNull { it.value }?.key
```

## Connects to
- Previous: [Sets](assets/collections_set.md)
- Next: [Collection operations](assets/collection_operations.md)
- Related: [Data classes](assets/data_classes.md), [Null safety](assets/null_safety.md)

## Reference
- Kotlin docs, *Map-specific operations*: https://kotlinlang.org/docs/map-operations.html
