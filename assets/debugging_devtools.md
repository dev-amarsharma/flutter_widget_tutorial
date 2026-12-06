# Debugging and DevTools

> **In one line:** read the error, then use breakpoints, `debugPrint`/`log`, the Flutter Inspector, and DevTools' performance, memory and network tabs to see what the app is really doing.

**Module 1 · Debug** · ⏱ 9 min · After: StatefulWidget

## Why it matters
Most time "programming" is actually finding out why something doesn't work. A good debugging routine turns hours of guessing into minutes.

## 1. Read the error properly
Flutter errors are long but helpful: the **first lines** say what went wrong, then *"The relevant error-causing widget was: …"* points to your file and line. Search for the first error in the log, not the last.

## 2. Print and log
```dart
debugPrint('Loaded ${lessons.length} lessons');   // throttled, safe for long text

import 'dart:developer' as dev;
dev.log('Fetch failed', name: 'api', error: e, stackTrace: st); // filterable in DevTools

assert(score >= 0, 'Score must not be negative');  // checked only in debug
if (kDebugMode) { /* debug-only code */ }
```

## 3. Breakpoints
Click left of a line number in VS Code / Android Studio and run in **debug**. When it stops, inspect variables, step over (F10) / into (F11), and evaluate expressions. Conditional breakpoints (`i == 42`) save time in loops.

## 4. Flutter DevTools
Open from the IDE or the link printed by `flutter run`.
| Tab | Use it for |
|---|---|
| **Inspector** | widget tree, select-widget mode, Layout Explorer (constraints, flex) |
| **Performance** | frame chart: which frames janked (> 16 ms) and why |
| **CPU Profiler** | slow functions |
| **Memory** | leaks, growing allocations, snapshots |
| **Network** | HTTP requests and responses |
| **Logging** | `dev.log` output, GC, frame events |
| **App Size** | what makes the APK/IPA big |

## 5. Visual debugging flags
```dart
debugPaintSizeEnabled = true;          // outlines boxes and padding
debugRepaintRainbowEnabled = true;     // shows what repaints each frame
```
Also: `MaterialApp(showPerformanceOverlay: true)`.

## A debugging routine
1. Reproduce reliably. 2. Read the first error. 3. Form a guess. 4. Check it with a breakpoint/log. 5. Fix the cause, not the symptom. 6. Add a test so it stays fixed.

## Common mistakes
- **Profiling in debug mode** – use `flutter run --profile`.
- **Leaving `print` everywhere** – lint `avoid_print`; use `debugPrint`/`log`.
- **Hot reload hiding state bugs** – try a hot restart to reproduce from a clean state.

## Remember it
> **"First error, then a guess, then proof."**

## Mind map
```text
Debugging
├── Read: first error · error-causing widget line
├── Print: debugPrint · dart:developer log · assert · kDebugMode
├── Breakpoints: step · inspect · conditional
├── DevTools: Inspector · Performance · CPU · Memory · Network · App size
├── Flags: debugPaintSizeEnabled · repaint rainbow · performance overlay
└── Routine: reproduce → guess → prove → fix → test
```

## Practice
A button sometimes does nothing. Which two tools tell you whether `onPressed` runs and what state it sees?

**Solution**
```text
A breakpoint (or log) inside onPressed shows whether it runs and the
variable values; the Inspector shows whether the button is disabled
(onPressed == null) or covered by another widget.
```

## Connects to
- Next: [Unit Tests](assets/unit_tests.md)
- Later: [Performance Basics](assets/performance_optimization_basics.md).

## Reference
- Flutter docs, *DevTools*: https://docs.flutter.dev/tools/devtools
- Flutter docs, *Debugging*: https://docs.flutter.dev/testing/debugging
