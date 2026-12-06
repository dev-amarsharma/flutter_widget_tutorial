# Scaffold, AppBar and Navigation Bars

> **In one line:** `Scaffold` is the page skeleton – app bar, body, floating button, drawer and bottom bar – laid out in the standard Material positions.

**Module 3 · App shell** · ⏱ 9 min · After: MaterialApp

## Why it matters
Almost every screen starts with `Scaffold`. It also hosts SnackBars, bottom sheets and drawers and handles the keyboard and safe areas for you.

## A full page
```dart
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Lessons'),
        actions: [
          IconButton(icon: const Icon(Icons.search), onPressed: () {}),
        ],
      ),
      drawer: const Drawer(child: Center(child: Text('Menu'))),
      body: Center(child: Text('Tab $_tab')),
      floatingActionButton: FloatingActionButton(
        onPressed: () {},
        child: const Icon(Icons.add),
      ),
      bottomNavigationBar: NavigationBar(          // Material 3
        selectedIndex: _tab,
        onDestinationSelected: (i) => setState(() => _tab = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home), label: 'Home'),
          NavigationDestination(icon: Icon(Icons.bar_chart), label: 'Progress'),
        ],
      ),
    );
  }
}
```

## Slots at a glance
```text
┌──────────── appBar ────────────┐
│ drawer ▸        body           │
│                          (FAB) │
└──── bottomNavigationBar ───────┘
```
- `AppBar`: `title`, `leading` (auto back/menu button), `actions`, `bottom` (e.g. `TabBar`).
- `body`: the content; wrap scrollable content, not the Scaffold.
- `NavigationBar` (M3) replaces `BottomNavigationBar`; on wide screens use `NavigationRail`.
- `resizeToAvoidBottomInset` (default true) shrinks the body when the keyboard opens.

## Tabs
```dart
DefaultTabController(
  length: 2,
  child: Scaffold(
    appBar: AppBar(bottom: const TabBar(tabs: [Tab(text: 'Dart'), Tab(text: 'Flutter')])),
    body: const TabBarView(children: [Text('Dart'), Text('Flutter')]),
  ),
);
```

## Common mistakes
- **Nesting Scaffolds** for every widget. One per screen (nested only for special cases).
- **Body overflow when the keyboard opens** – make the body scrollable (`ListView` / `SingleChildScrollView`).
- **Keeping the selected tab in a StatelessWidget** – the index must live in State.

## Remember it
> **"Scaffold = the page's skeleton: head (AppBar), body, hands (FAB), feet (NavigationBar)."**

## Mind map
```text
Scaffold
├── appBar → AppBar(title · leading · actions · bottom: TabBar)
├── body
├── floatingActionButton
├── drawer / endDrawer
├── bottomNavigationBar → NavigationBar (M3)
└── hosts SnackBars & bottom sheets · keyboard insets
```

## Practice
Add a "Settings" action icon to the AppBar that shows a SnackBar saying "Coming soon".

**Solution**
```dart
AppBar(
  title: const Text('Lessons'),
  actions: [
    IconButton(
      icon: const Icon(Icons.settings),
      onPressed: () => ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Coming soon'))),
    ),
  ],
)
```

## Connects to
- Next: [Theme and ThemeData](assets/theme_themedata_basics.md)
- Later: [Dialogs, Bottom Sheets and SnackBars](assets/dialogs_snackbars.md), [Responsive Design](assets/responsive_design_basics.md) (NavigationRail).

## Reference
- API: Scaffold – https://api.flutter.dev/flutter/material/Scaffold-class.html
- API: NavigationBar – https://api.flutter.dev/flutter/material/NavigationBar-class.html
