# Sealed Classes & Interfaces

> **In one line:** a `sealed` type has a **closed, known list of subtypes**, so a `when` over it can be checked for completeness by the compiler.

**Module 6 · Classes & objects** · ⏱ 10 min · ⭐ Key lesson

## Why it matters
Screens are in one of a few states (Loading, Success, Error); network calls end in one of a few results. Sealed types model that exactly, and the compiler reminds you to handle every case — the backbone of MVVM/MVI UI state.

## Declaring a sealed hierarchy
```kotlin
sealed interface LessonState {
    data object Loading : LessonState
    data class Ready(val lessons: List<Lesson>) : LessonState
    data class Failed(val message: String, val canRetry: Boolean = true) : LessonState
}
```
- Subtypes must be declared in the **same package and module** (usually the same file).
- Each subtype can hold different data — unlike enum constants.
- Use `data object` for cases without data, `data class` for cases with data.

## Exhaustive `when`
```kotlin
@Composable
fun LessonScreen(state: LessonState) {
    when (state) {
        LessonState.Loading -> CircularProgressIndicator()
        is LessonState.Ready -> LessonList(state.lessons)       // smart cast
        is LessonState.Failed -> ErrorView(state.message, state.canRetry)
    }
}
```
No `else` branch: add `LessonState.Empty` and every `when` that misses it stops compiling. **Adding `else` throws this safety away.**

With guard conditions (Kotlin 2.2+):
```kotlin
when (state) {
    LessonState.Loading -> showSpinner()
    is LessonState.Ready if state.lessons.isEmpty() -> showEmpty()
    is LessonState.Ready -> showList(state.lessons)
    is LessonState.Failed -> showError(state.message)
}
```

## Sealed class vs sealed interface
| | `sealed class` | `sealed interface` |
|---|---|---|
| Shared constructor/state | ✅ | ❌ |
| A subtype can belong to several | ❌ (one superclass) | ✅ |
| Default choice | when cases share data | most UI states & events |

```kotlin
sealed class Shape(val name: String) {
    class Circle(val r: Double) : Shape("circle")
    class Square(val side: Double) : Shape("square")
}
```

## A generic result type
```kotlin
sealed interface Outcome<out T> {
    data class Success<T>(val value: T) : Outcome<T>
    data class Failure(val error: Throwable) : Outcome<Nothing>
}

suspend fun loadLessons(): Outcome<List<Lesson>> =
    try { Outcome.Success(api.lessons()) }
    catch (e: IOException) { Outcome.Failure(e) }
```
`Outcome<Nothing>` works for every `T` thanks to `out` variance — see [Generics](assets/generics_kotlin.md).

## Nested hierarchies
```kotlin
sealed interface UiEvent {
    sealed interface Navigation : UiEvent {
        data class OpenLesson(val id: String) : Navigation
        data object Back : Navigation
    }
    data class ShowToast(val text: String) : UiEvent
}
```

## Enum or sealed?
- Fixed set of **identical-shaped** options → enum.
- Cases carry **different data** or need several instances → sealed.

## Common mistakes
- `else ->` in `when` over a sealed type.
- Using `object` instead of `data object` (prints `LessonState$Loading@5e2de80c`).
- Putting subtypes in another module — not allowed.
- Huge sealed hierarchies mixing unrelated concepts — split them.

## Remember it
> **"Sealed = a closed family photo: the compiler knows every member, so nobody gets left out of `when`."**

## Mind map
```text
Sealed types
├── sealed interface / sealed class
│   └── subtypes: same package + module
├── Cases: data object (no data) · data class (with data)
├── when (x) → exhaustive, no else
│   ├── is X → smart cast
│   └── guards: is X if cond (2.2+)
├── Uses: UiState · Result/Outcome<out T> · UiEvent · Navigation
├── interface (multi-parent) vs class (shared state)
└── vs enum: different data per case
```

## Practice
Model a quiz answer as `Correct(points)`, `Wrong(correctIndex)` and `TimedOut`, then write `fun feedback(a: Answer): String`.

**Solution**
```kotlin
sealed interface Answer {
    data class Correct(val points: Int) : Answer
    data class Wrong(val correctIndex: Int) : Answer
    data object TimedOut : Answer
}

fun feedback(a: Answer): String = when (a) {
    is Answer.Correct -> "+${a.points} XP!"
    is Answer.Wrong -> "The answer was option ${a.correctIndex + 1}"
    Answer.TimedOut -> "Too slow!"
}
```

## Connects to
- Previous: [Enums](assets/enums_kotlin.md)
- Next: [object keyword](assets/object_keyword.md)
- Related: [if & when](assets/if_when.md), [StateFlow](assets/stateflow.md), [MVVM](assets/mvvm_architecture.md)

## Reference
- Kotlin docs, *Sealed classes and interfaces*: https://kotlinlang.org/docs/sealed-classes.html
