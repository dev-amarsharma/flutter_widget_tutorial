# Extension Functions & Properties

> **In one line:** an extension adds a function or property to an existing type — even one you do not own, like `String` or `View` — without inheritance.

**Module 4 · Functions** · ⏱ 8 min

## Why it matters
Extensions replace Java "Utils" classes (`StringUtils.isEmail(s)` → `s.isEmail()`), make code read naturally, and are how Android KTX and Compose `Modifier` chains work.

## Declaring an extension function
Prefix the name with the **receiver type**; inside, `this` is the receiver:
```kotlin
fun String.isEmail(): Boolean = contains("@") && contains(".")

"kai@example.com".isEmail()   // true
```
```kotlin
fun MutableList<Int>.swap(i: Int, j: Int) {
    val tmp = this[i]
    this[i] = this[j]
    this[j] = tmp
}
```
Make it generic to work for any element type:
```kotlin
fun <T> MutableList<T>.swap(i: Int, j: Int) { val t = this[i]; this[i] = this[j]; this[j] = t }
```

## Extension properties
They cannot store state (no backing field) — they compute from the receiver:
```kotlin
val String.wordCount: Int
    get() = trim().split(Regex("\\s+")).count { it.isNotEmpty() }

val Int.dp: Float get() = this * Resources.getSystem().displayMetrics.density
```

## Nullable receivers
```kotlin
fun String?.orDash(): String = if (this.isNullOrBlank()) "—" else this

val subtitle: String? = null
println(subtitle.orDash())     // "—" — no ?. needed
```

## How they really work: statically resolved
An extension is compiled to a static function that takes the receiver as its first parameter. It does **not** change the class, so:
- it cannot access `private` members of the receiver;
- it is chosen by the **declared** type, not the runtime type (no polymorphism);
- a member function with the same signature always wins.

```kotlin
open class Shape
class Circle : Shape()
fun Shape.name() = "Shape"
fun Circle.name() = "Circle"

val s: Shape = Circle()
println(s.name())    // "Shape" — declared type decides
```

## Scope and imports
Top-level extensions are visible in their package; import them elsewhere like functions:
```kotlin
import com.example.util.isEmail
```
Extensions declared inside a class are only usable inside that class.

## Real Android examples
```kotlin
fun View.show() { visibility = View.VISIBLE }
fun View.hide() { visibility = View.GONE }

fun Context.toast(message: String) =
    Toast.makeText(this, message, Toast.LENGTH_SHORT).show()

// Compose: your own Modifier
fun Modifier.glowCard(): Modifier = this
    .clip(RoundedCornerShape(16.dp))
    .background(Color(0xFF0B2A3D))
    .padding(16.dp)
```

## Companion object extensions
```kotlin
class Lesson { companion object }
fun Lesson.Companion.sample() = Lesson()
val l = Lesson.sample()
```

## Common mistakes
- Expecting override behaviour — extensions are static.
- "Extension everything": `Int.calculateTaxForUserInIndia()` does not belong on `Int`. Keep extensions general and obvious.
- Trying to add state with an extension property (`val String.cache = …` does not compile).

## Remember it
> **"Bolt it on, don't break it open."** Extensions add behaviour from the outside; they never see inside.

## Mind map
```text
Extensions
├── fun Receiver.name() { this = receiver }
├── val Receiver.prop get() = …  (no backing field)
├── Nullable receiver: fun T?.x()
├── Static dispatch
│   ├── declared type decides
│   ├── members win
│   └── no private access
├── Scope: package · import · class-local
└── Uses: KTX · Modifier chains · replacing Utils
```

## Practice
1. Write `fun Int.isEven(): Boolean`.
2. Write an extension property `val List<Int>.average2: Double` returning `0.0` for an empty list.
3. Write `fun String.initials(): String` so `"Kotlin Quest".initials()` returns `"KQ"`.

**Solution**
```kotlin
fun Int.isEven() = this % 2 == 0

val List<Int>.average2: Double
    get() = if (isEmpty()) 0.0 else sum().toDouble() / size

fun String.initials(): String =
    split(" ").filter { it.isNotBlank() }.joinToString("") { it.first().uppercase() }
```

## Connects to
- Previous: [Higher-order functions](assets/higher_order_functions.md)
- Next: [Scope functions](assets/scope_functions.md)
- Related: [Companion objects](assets/companion_object.md), [Generics](assets/generics_kotlin.md)

## Reference
- Kotlin docs, *Extensions*: https://kotlinlang.org/docs/extensions.html
