# The State Lifecycle

> **In one line:** a `State` is created, initialised (`initState`), built many times, updated when its widget changes (`didUpdateWidget`), and finally disposed (`dispose`).

**Module 2 · Widgets & state** · ⏱ 9 min · After: setState Basics

## Why it matters
Controllers, timers, streams and animations must be created once and cleaned up – otherwise you get memory leaks, duplicate listeners and crashes. The lifecycle tells you exactly where each job belongs.

## The order
```text
createState()
   ↓
initState()               ← once: create controllers, start listening
   ↓
didChangeDependencies()   ← after initState, and when inherited data changes
   ↓
build()                   ← many times
   ↓  (parent rebuilds with a new widget of the same type)
didUpdateWidget(old)      ← compare widget vs old, react to new config
   ↓
deactivate() → dispose()  ← once: cancel, close, dispose
```

## In code
```dart
class _SearchBoxState extends State<SearchBox> {
  late final TextEditingController _controller;
  StreamSubscription<String>? _sub;

  @override
  void initState() {
    super.initState();                          // always first
    _controller = TextEditingController(text: widget.initial);
    _sub = widget.queries.listen(_onQuery);
  }

  @override
  void didUpdateWidget(SearchBox oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.queries != widget.queries) {  // config changed
      _sub?.cancel();
      _sub = widget.queries.listen(_onQuery);
    }
  }

  @override
  void dispose() {
    _sub?.cancel();
    _controller.dispose();
    super.dispose();                            // always last
  }

  void _onQuery(String q) => setState(() => _controller.text = q);

  @override
  Widget build(BuildContext context) => TextField(controller: _controller);
}
```

## Where does it go?
| Job | Place |
|---|---|
| Create controllers / start timers | `initState` |
| Read `Theme.of` / `MediaQuery.of` once | `didChangeDependencies` or `build` |
| React to new constructor values | `didUpdateWidget` |
| Cancel, close, dispose | `dispose` |
| Describe UI | `build` |

`context` lookups of inherited widgets (`Theme.of(context)`) are not allowed in `initState`.

## App lifecycle (bonus)
To know when the whole app goes to background, use `AppLifecycleListener(onResume: ..., onPause: ...)`.

## Common mistakes
- **Forgetting `dispose`** for `TextEditingController`, `AnimationController`, `ScrollController`, `StreamSubscription`, `Timer`.
- **Calling `super.dispose()` first** – call it last; `super.initState()` first.
- **Using `context` for inherited data in `initState`.**

## Remember it
> **"Init once, build often, dispose always."**

## Mind map
```text
State lifecycle
├── createState
├── initState → controllers · listeners · timers
├── didChangeDependencies → inherited data
├── build → UI (many times)
├── didUpdateWidget(old) → new config
└── dispose → cancel · close · dispose
```

## Practice
A widget receives a `userId` and loads that user's data. Which method reloads when the parent passes a *different* `userId`?

**Solution**
```dart
@override
void didUpdateWidget(UserView old) {
  super.didUpdateWidget(old);
  if (old.userId != widget.userId) _load(widget.userId);
}
```

## Connects to
- Next: [BuildContext Basics](assets/buildcontext_basics.md)
- Later: [TextField](assets/textfield.md) controllers, [Explicit Animations](assets/explicit_animations.md).

## Reference
- API: State – https://api.flutter.dev/flutter/widgets/State-class.html
