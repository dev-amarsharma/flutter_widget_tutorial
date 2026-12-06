# Dialogs, Bottom Sheets and SnackBars

> **In one line:** SnackBars give brief messages, dialogs ask for a decision, bottom sheets offer extra options – each shown with one function call and dismissed with `pop`.

**Module 2 · Navigation** · ⏱ 8 min · After: Navigator

## Why it matters
Feedback ("Saved"), confirmations ("Delete lesson?") and quick choices are part of every flow. Picking the right one keeps the UI calm.

## SnackBar – short feedback
```dart
ScaffoldMessenger.of(context).showSnackBar(
  SnackBar(
    content: const Text('Lesson deleted'),
    action: SnackBarAction(label: 'Undo', onPressed: _undo),
  ),
);
```
`ScaffoldMessenger` survives screen changes, so a SnackBar shown before `pop` still appears.

## AlertDialog – a decision
```dart
Future<void> _confirmDelete() async {
  final ok = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('Delete lesson?'),
      content: const Text('Your progress for it will be lost.'),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
        FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Delete')),
      ],
    ),
  );
  if (ok == true) _delete();   // null if dismissed by tapping outside
}
```
`barrierDismissible: false` forces a choice. For iOS style use `showCupertinoDialog` or `AlertDialog.adaptive`.

## Modal bottom sheet – options
```dart
showModalBottomSheet<void>(
  context: context,
  showDragHandle: true,
  builder: (context) => SafeArea(
    child: Column(mainAxisSize: MainAxisSize.min, children: [
      ListTile(leading: const Icon(Icons.share), title: const Text('Share'), onTap: () => Navigator.pop(context)),
      ListTile(leading: const Icon(Icons.bookmark), title: const Text('Save'), onTap: () => Navigator.pop(context)),
    ]),
  ),
);
```
Use `isScrollControlled: true` for tall sheets or sheets with text fields.

## Other pickers
`showDatePicker`, `showTimePicker`, `showMenu`, `SimpleDialog` and `Tooltip` follow the same "show… → await result" pattern.

## Which one?
| Need | Use |
|---|---|
| "It worked" / undo | SnackBar |
| Must decide before continuing | AlertDialog |
| A few actions or a small form | Bottom sheet |
| Pick a date | showDatePicker |

## Common mistakes
- **Using the dialog's outer context to pop** – inside `builder` use its own `context`.
- **Dialogs for simple success messages** – interrupting; use a SnackBar.
- **Treating a `null` result as "yes"** – dismissing returns null.

## Remember it
> **"Snack to tell, dialog to ask, sheet to offer."**

## Mind map
```text
Overlays
├── SnackBar → ScaffoldMessenger.of(context).showSnackBar · action
├── Dialog → showDialog<T> · AlertDialog(title, content, actions) · pop(value)
├── Bottom sheet → showModalBottomSheet · isScrollControlled · showDragHandle
├── Pickers → showDatePicker · showTimePicker · showMenu
└── Result: await · null when dismissed
```

## Practice
Ask the user to pick a date for a study reminder and show it in a SnackBar.

**Solution**
```dart
final date = await showDatePicker(
  context: context,
  firstDate: DateTime.now(),
  lastDate: DateTime.now().add(const Duration(days: 365)),
);
if (date != null && context.mounted) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(content: Text('Reminder set for ${date.day}/${date.month}')),
  );
}
```

## Connects to
- Next track: [Futures and async/await](assets/futures_async_await.md)
- Before: [Scaffold, AppBar and Navigation Bars](assets/scaffold_appbar.md).

## Reference
- API: showDialog – https://api.flutter.dev/flutter/material/showDialog.html
- API: showModalBottomSheet – https://api.flutter.dev/flutter/material/showModalBottomSheet.html
