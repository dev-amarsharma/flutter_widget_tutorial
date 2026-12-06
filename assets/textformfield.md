# TextFormField

> **In one line:** `TextFormField` is a `TextField` that plugs into a `Form`: it adds `validator`, `onSaved`, `initialValue` and automatic error display.

**Module 1 · Input** · ⏱ 8 min · After: TextField

## Why it matters
Real forms need rules ("email required", "at least 8 characters") and one button that checks them all. `TextFormField` gives every field that ability with very little code.

## A field with a validator
```dart
TextFormField(
  decoration: const InputDecoration(
    labelText: 'Email',
    prefixIcon: Icon(Icons.email_outlined),
  ),
  keyboardType: TextInputType.emailAddress,
  autofillHints: const [AutofillHints.email],
  textInputAction: TextInputAction.next,       // moves to the next field
  validator: (value) {
    if (value == null || value.trim().isEmpty) return 'Email is required';
    if (!value.contains('@')) return 'Enter a valid email';
    return null;                               // null = valid
  },
  onSaved: (value) => _email = value!.trim(),
);
```
- `validator` returns an **error message** or **null**.
- `onSaved` runs when you call `formKey.currentState!.save()`.

## TextField vs TextFormField
| | TextField | TextFormField |
|---|---|---|
| Inside a `Form` | not managed | validated & saved by the form |
| `validator` / `onSaved` | ✗ | ✓ |
| `initialValue` | ✗ (use controller) | ✓ (or controller, not both) |
| Shows error text | manually via `errorText` | automatically |

## When to validate
`autovalidateMode: AutovalidateMode.onUserInteraction` shows errors after the user edits a field – friendlier than errors on an untouched form.

## Password with show/hide
```dart
bool _hidden = true;

TextFormField(
  obscureText: _hidden,
  decoration: InputDecoration(
    labelText: 'Password',
    suffixIcon: IconButton(
      icon: Icon(_hidden ? Icons.visibility : Icons.visibility_off),
      onPressed: () => setState(() => _hidden = !_hidden),
    ),
  ),
  validator: (v) => (v == null || v.length < 8) ? 'At least 8 characters' : null,
);
```

## Common mistakes
- **Returning `''` instead of `null`** for "valid" – an empty string is still an error.
- **Passing both `initialValue` and `controller`** – assertion error.
- **Validating on every keystroke from the start** – users see red before they type.

## Remember it
> **"Validator returns a message to complain, null to approve."**

## Mind map
```text
TextFormField
├── = TextField + FormField
├── validator(value) → String? (null = OK)
├── onSaved(value) → store
├── initialValue | controller
├── autovalidateMode: onUserInteraction
└── textInputAction.next → next field
```

## Practice
Write a validator for a username: required, 3–15 characters, letters and digits only.

**Solution**
```dart
String? validateUsername(String? v) {
  final value = v?.trim() ?? '';
  if (value.isEmpty) return 'Username is required';
  if (value.length < 3 || value.length > 15) return '3–15 characters';
  if (!RegExp(r'^[a-zA-Z0-9]+$').hasMatch(value)) return 'Letters and digits only';
  return null;
}
```

## Connects to
- Next: [Form and Validation](assets/form_validation.md)
- Later: [Selection controls](assets/selection_controls.md) for non-text input.

## Reference
- API: TextFormField – https://api.flutter.dev/flutter/material/TextFormField-class.html
