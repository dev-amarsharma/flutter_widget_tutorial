# Inheritance, Abstract Classes & Interfaces

> **In one line:** Kotlin classes are **final by default** — mark them `open` to allow subclasses, `override` to replace members, and use interfaces to share behaviour across unrelated classes.

**Module 6 · Classes & objects** · ⏱ 12 min · New lesson

## Why it matters
Android is built on inheritance (`Activity`, `ViewModel`, `View`), and good architecture is built on interfaces (`Repository`, `DataSource`). Kotlin's "final unless opened" rule prevents fragile class hierarchies.

## `open` and `override`
```kotlin
open class Character(val name: String) {
    open val maxHp: Int = 100
    open fun attack(): Int = 10
    fun describe() = "$name (${maxHp} HP)"     // final: cannot be overridden
}

class Wizard(name: String) : Character(name) { // call the superclass constructor
    override val maxHp = 80
    override fun attack(): Int = super.attack() * 3
}

val w: Character = Wizard("Mira")
println(w.attack())      // 30 — the runtime type decides (polymorphism)
```
- A subclass **must** initialise the superclass: `: Character(name)`.
- `override` members are open themselves; write `final override` to stop further overriding.

## Constructor order pitfall
The superclass is fully initialised **before** the subclass's properties. Do not call `open` members from a superclass constructor or `init` — the subclass state is not ready yet:
```kotlin
open class Base { init { println(size()) }; open fun size() = 1 }
class Child : Base() { val items = listOf(1, 2); override fun size() = items.size }
// Child() → NullPointerException: items is still null when Base.init runs
```

## Abstract classes
Cannot be instantiated; may hold state and constructors; abstract members have no body:
```kotlin
abstract class Shape {
    abstract fun area(): Double                 // must be implemented
    fun describe() = "Area: ${"%.1f".format(area())}"
}

class Circle(private val r: Double) : Shape() {
    override fun area() = Math.PI * r * r
}
```

## Interfaces
Interfaces declare a contract; they can have default method bodies and abstract properties but **no state**:
```kotlin
interface Scorable {
    val points: Int                         // abstract property
    fun bonus(): Int = points / 10          // default implementation
}

interface Shareable {
    fun shareText(): String
}

class QuizResult(override val points: Int) : Scorable, Shareable {
    override fun shareText() = "I scored $points!"
}
```
A class extends **one** class but can implement **many** interfaces.

### Same method in two interfaces
```kotlin
interface A { fun hello() = "A" }
interface B { fun hello() = "B" }
class C : A, B {
    override fun hello() = super<A>.hello() + super<B>.hello()   // must resolve
}
```

## Abstract class vs interface
| | Abstract class | Interface |
|---|---|---|
| Constructor & state | ✅ | ❌ (properties are abstract or computed) |
| Multiple per class | ❌ one | ✅ many |
| Default methods | ✅ | ✅ |
| Use for | shared base implementation | capabilities / contracts |

## `fun interface` (SAM)
```kotlin
fun interface OnAnswer { fun onAnswer(index: Int) }
val listener = OnAnswer { index -> println("Picked $index") }
```

## Prefer composition
Older OOP code builds deep trees of interfaces, abstract classes, factories and managers. Kotlin encourages flatter designs: small interfaces, final classes, and [delegation](assets/delegation.md) (`class Repo(api: Api) : Api by api`) instead of deep inheritance.

## In Android
```kotlin
interface LessonRepository { suspend fun lessons(): List<Lesson> }

class NetworkLessonRepository(private val api: Api) : LessonRepository {
    override suspend fun lessons() = api.fetchLessons()
}

class FakeLessonRepository : LessonRepository {          // for tests & previews
    override suspend fun lessons() = listOf(Lesson("Test"))
}
```

## Common mistakes
- Forgetting `open` and getting "This type is final, so it cannot be inherited from".
- Forgetting `override` (compile error) — Kotlin never overrides silently.
- Calling open functions from constructors.
- Deep hierarchies where an interface + composition would do.

## Remember it
> **"Closed until Opened; Override out loud."**

## Mind map
```text
Inheritance & interfaces
├── final by default → open class / open fun
├── class B(x) : A(x) → must call super constructor
├── override (open itself) · final override · super.f()
├── Abstract class: abstract members · state · 1 per class
├── Interface: contract · default bodies · no state · many
│   ├── super<A>.f() to resolve clashes
│   └── fun interface → SAM lambda
├── Pitfall: open calls in constructor/init
└── Prefer composition & delegation
```

## Practice
1. Create `interface Animal { val name: String; fun sound(): String }` and two classes. Print each animal's sound from a `List<Animal>`.
2. Make an abstract class `Reward(val xp: Int)` with an abstract `title` and a concrete `describe()`.

**Solution**
```kotlin
interface Animal { val name: String; fun sound(): String }
class Dog(override val name: String) : Animal { override fun sound() = "Woof" }
class Cat(override val name: String) : Animal { override fun sound() = "Meow" }
listOf(Dog("Rex"), Cat("Tom")).forEach { println("${it.name}: ${it.sound()}") }

abstract class Reward(val xp: Int) {
    abstract val title: String
    fun describe() = "$title (+$xp XP)"
}
class Badge : Reward(50) { override val title = "Fast learner" }
```

## Connects to
- Previous: [Classes & constructors](assets/classes_constructors.md)
- Next: [Visibility modifiers](assets/visibility_modifiers.md)
- Related: [Sealed classes](assets/sealed_classes.md), [Delegation](assets/delegation.md), [Repository pattern](assets/repository_pattern.md)

## Reference
- Kotlin docs, *Inheritance*: https://kotlinlang.org/docs/inheritance.html
- Kotlin docs, *Interfaces*: https://kotlinlang.org/docs/interfaces.html
