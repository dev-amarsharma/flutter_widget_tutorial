# TextField and Controllers

> **In one line:** `TextField` lets users type; a `TextEditingController` reads and sets its text, and `InputDecoration` adds labels, hints, icons and errors.

**Module 1 · Input** · ⏱ 9 min · After: setState Basics

## Why it matters
Search boxes, chat inputs, sign-in forms – every app collects text. Controllers and focus handling make inputs feel polished instead of fiddly.

## A complete search box
```dart
class SearchBox extends StatefulWidget {
  const SearchBox({super.key, required this.onSearch});
  final ValueChanged<String> onSearch;
  @override
  State<SearchBox> createState() => _SearchBoxState();
}

class _SearchBoxState extends State<SearchBox> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();             // controllers must be disposed
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: _controller,
      textInputAction: TextInputAction.search,  // keyboard's action key
      onSubmitted: widget.onSearch,             // action key pressed
      onChanged: (text) => setState(() {}),     // rebuild to show/hide clear
      decoration: InputDecoration(
        labelText: 'Search lessons',
        hintText: 'e.g. ListView',
        prefixIcon: const Icon(Icons.search),
        suffixIcon: _controller.text.isEmpty
            ? null
            : IconButton(
                icon: const Icon(Icons.clear),
                onPressed: () => setState(_controller.clear),
              ),
        border: const OutlineInputBorder(),
      ),
    );
  }
}
```

## Useful properties
| Property | Purpose |
|---|---|
| `keyboardType` | `TextInputType.emailAddress`, `.number`, `.phone`, `.multiline` |
| `obscureText: true` | passwords |
| `maxLength` / `maxLines` / `minLines` | size limits, multi-line input |
| `inputFormatters` | e.g. `FilteringTextInputFormatter.digitsOnly` |
| `autofillHints` | `[AutofillHints.email]` for password managers |
| `focusNode` | move focus, open/close the keyboard |

## Focus and keyboard
```dart
final _emailFocus = FocusNode();
// …move focus programmatically
FocusScope.of(context).requestFocus(_emailFocus);
// …hide the keyboard
FocusManager.instance.primaryFocus?.unfocus();
```
Dispose `FocusNode`s too.

## Controller or onChanged?
- Only need the latest value as it changes → `onChanged`.
- Need to read on submit, set text, or clear → a controller.

## Common mistakes
- **Creating the controller inside `build`** – text resets on every rebuild.
- **Not disposing** controllers and focus nodes.
- **TextField in a Row without width** → wrap it in `Expanded`.

## Remember it
> **"Create in State, read with .text, dispose at the end."**

## Mind map
```text
TextField
├── controller: TextEditingController (.text · clear · dispose)
├── callbacks: onChanged · onSubmitted · onTap
├── decoration: label · hint · prefix/suffix · border · errorText
├── keyboard: keyboardType · textInputAction · obscureText
├── inputFormatters · autofillHints
└── focus: FocusNode · unfocus()
```

## Practice
Make a numeric-only "Age" field that hides the keyboard when the user presses Done.

**Solution**
```dart
TextField(
  keyboardType: TextInputType.number,
  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
  textInputAction: TextInputAction.done,
  onSubmitted: (_) => FocusManager.instance.primaryFocus?.unfocus(),
  decoration: const InputDecoration(labelText: 'Age'),
);
```

## Connects to
- Next: [TextFormField](assets/textformfield.md) → [Form and Validation](assets/form_validation.md)
- Before: [The State Lifecycle](assets/widget_lifecycle.md).

## Reference
- Flutter docs, *Text input*: https://docs.flutter.dev/cookbook/forms/text-input
