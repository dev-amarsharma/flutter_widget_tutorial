# StreamBuilder

> **In one line:** `StreamBuilder` listens to a `Stream` and rebuilds with the latest snapshot each time a new value (or error) arrives – and it cancels the subscription for you.

**Module 2 · Async UI** · ⏱ 9 min · After: Streams, FutureBuilder

## Why it matters
Live data – chat messages, a countdown, the signed-in user, Firestore documents – changes over time. StreamBuilder turns that stream directly into UI without manual listen/cancel code.

## Example: live countdown
```dart
class Countdown extends StatefulWidget {
  const Countdown({super.key});
  @override
  State<Countdown> createState() => _CountdownState();
}

class _CountdownState extends State<Countdown> {
  late final Stream<int> _ticks = Stream.periodic(
    const Duration(seconds: 1),
    (i) => 10 - i,
  ).take(11);                                // create once

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<int>(
      stream: _ticks,
      initialData: 10,                        // shown before the first event
      builder: (context, snapshot) {
        if (snapshot.hasError) return Text('Error: ${snapshot.error}');
        final done = snapshot.connectionState == ConnectionState.done;
        return Text(done ? 'Go!' : '${snapshot.data}',
            style: Theme.of(context).textTheme.displayMedium);
      },
    );
  }
}
```

## Connection states for streams
```text
none → waiting (subscribed, no data yet) → active (values arriving) → done (closed)
```

## The login gate (very common)
```dart
StreamBuilder<User?>(
  stream: FirebaseAuth.instance.authStateChanges(),
  builder: (context, snapshot) {
    if (snapshot.connectionState == ConnectionState.waiting) {
      return const SplashScreen();
    }
    return snapshot.data == null ? const SignInScreen() : const HomeScreen();
  },
);
```

## FutureBuilder or StreamBuilder?
| One result | Many results over time |
|---|---|
| FutureBuilder | StreamBuilder |

## Common mistakes
- **Creating the stream in `build`** (`stream: repo.watch()`) – re-subscribes on each rebuild. Create it once in a field or `initState`.
- **Expecting old values** – the builder only gets the latest snapshot. Accumulate in a model if you need history.
- **Forgetting `initialData`** and flashing a spinner for data you already have.

## Remember it
> **"StreamBuilder is a TV: it shows whatever the channel sends now."**

## Mind map
```text
StreamBuilder<T>
├── stream: created once
├── initialData
├── builder(context, snapshot): waiting · active · done · error
├── Auto subscribe/cancel
└── Uses: auth state · Firestore · timers · BLoC states
```

## Practice
Show "Online"/"Offline" from a `Stream<bool> connectivity`.

**Solution**
```dart
StreamBuilder<bool>(
  stream: _connectivity,          // stored field
  initialData: true,
  builder: (context, s) => Text(s.data == true ? 'Online' : 'Offline'),
);
```

## Connects to
- Next: [HTTP Requests](assets/http_requests.md)
- Later: [Firebase Authentication](assets/firebase_authentication.md), [Cloud Firestore](assets/cloud_firestore.md).

## Reference
- API: StreamBuilder – https://api.flutter.dev/flutter/widgets/StreamBuilder-class.html
