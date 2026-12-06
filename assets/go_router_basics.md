# go_router and Deep Links

> **In one line:** `go_router` maps URL paths like `/lessons/42` to screens, supports nested routes, redirects (login guards) and deep links on mobile and web.

**Module 2 · Navigation & lists** · ⏱ 12 min · After: Passing Data Between Screens, Packages

## Why it matters
Web needs real URLs, notifications need to open a specific screen, and login guards shouldn't be scattered across buttons. go_router (maintained by the Flutter team) handles all of that declaratively.

## Setup
```yaml
dependencies:
  go_router: ^16.0.0
```

## Define routes
```dart
final router = GoRouter(
  initialLocation: '/',
  routes: [
    GoRoute(
      path: '/',
      builder: (context, state) => const HomeScreen(),
      routes: [
        GoRoute(
          path: 'lessons/:id',                         // → /lessons/42
          builder: (context, state) =>
              LessonScreen(id: state.pathParameters['id']!),
        ),
      ],
    ),
    GoRoute(path: '/login', builder: (_, __) => const LoginScreen()),
  ],
  redirect: (context, state) {
    final loggedIn = auth.currentUser != null;
    final goingToLogin = state.matchedLocation == '/login';
    if (!loggedIn && !goingToLogin) return '/login';
    if (loggedIn && goingToLogin) return '/';
    return null;                                       // no redirect
  },
  refreshListenable: auth,                             // re-run redirect on login/logout
);

void main() => runApp(MaterialApp.router(routerConfig: router));
```

## Navigate
```dart
context.go('/lessons/42');        // jump: replaces the stack to match the URL
context.push('/lessons/42');      // push on top (back returns here)
context.pop();                    // back
context.go('/search?q=streams');  // query: state.uri.queryParameters['q']
```
| `go` | `push` |
|---|---|
| sets the location, like typing a URL | adds a page on top |
| best for tabs / top-level moves | best for "drill into details" |

## Bottom navigation that keeps each tab's stack
`StatefulShellRoute.indexedStack(branches: [...])` gives every tab its own navigator so switching tabs keeps their history.

## Deep links
Enable them in `AndroidManifest.xml` (intent filters / App Links) and iOS associated domains; then `https://yourapp.com/lessons/42` opens `LessonScreen(id: '42')`. On web the browser URL just works.

## Common mistakes
- **Using `Navigator.push` and `context.go` randomly** – pick go_router for app routes.
- **Passing big objects via `extra`** – they don't survive web refresh or deep links; pass ids in the path.
- **Redirect loops** – make sure `redirect` returns `null` once the user is where they should be.

## Remember it
> **"URLs are the API of your screens."**

## Mind map
```text
go_router
├── GoRouter(routes, initialLocation, redirect, refreshListenable)
├── GoRoute(path, builder, routes) · :params · ?query
├── MaterialApp.router(routerConfig)
├── context.go · push · pop
├── StatefulShellRoute → tabs with own stacks
└── Deep links: Android intent filters · iOS associated domains · web URLs
```

## Practice
Add `/settings` and open it from a button with back support.

**Solution**
```dart
GoRoute(path: '/settings', builder: (_, __) => const SettingsScreen()),

FilledButton(onPressed: () => context.push('/settings'), child: const Text('Settings'));
```

## Connects to
- Next: [CustomScrollView and Slivers](assets/customscrollview_slivers.md)
- Later: [Firebase Authentication](assets/firebase_authentication.md) (auth redirect).

## Reference
- Package: go_router – https://pub.dev/packages/go_router
- Flutter docs, *Deep linking*: https://docs.flutter.dev/ui/navigation/deep-linking
