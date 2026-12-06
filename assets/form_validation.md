# Form and Validation

> **In one line:** wrap fields in a `Form` with a `GlobalKey<FormState>`; on submit call `validate()` to check every field and `save()` to collect values.

**Module 1 · Input** · ⏱ 10 min · After: TextFormField

## Why it matters
One submit button should check everything, show all errors at once, and only proceed when the data is valid – without you wiring each field by hand.

## A sign-up form
```dart
class SignUpForm extends StatefulWidget {
  const SignUpForm({super.key});
  @override
  State<SignUpForm> createState() => _SignUpFormState();
}

class _SignUpFormState extends State<SignUpForm> {
  final _formKey = GlobalKey<FormState>();
  final _password = TextEditingController();
  String _email = '';
  bool _submitting = false;

  @override
  void dispose() {
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final form = _formKey.currentState!;
    if (!form.validate()) return;          // shows all error messages
    form.save();                           // runs every onSaved
    setState(() => _submitting = true);
    await Future<void>.delayed(const Duration(seconds: 1)); // pretend API call
    if (!mounted) return;
    setState(() => _submitting = false);
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text('Welcome, $_email')));
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      autovalidateMode: AutovalidateMode.onUserInteraction,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextFormField(
            decoration: const InputDecoration(labelText: 'Email'),
            validator: (v) => (v != null && v.contains('@')) ? null : 'Enter a valid email',
            onSaved: (v) => _email = v!.trim(),
          ),
          TextFormField(
            controller: _password,
            obscureText: true,
            decoration: const InputDecoration(labelText: 'Password'),
            validator: (v) => (v ?? '').length >= 8 ? null : 'At least 8 characters',
          ),
          TextFormField(
            obscureText: true,
            decoration: const InputDecoration(labelText: 'Confirm password'),
            validator: (v) => v == _password.text ? null : 'Passwords do not match',
          ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: _submitting ? null : _submit,   // disabled while sending
            child: Text(_submitting ? 'Creating…' : 'Create account'),
          ),
        ],
      ),
    );
  }
}
```

## FormState API
| Call | Does |
|---|---|
| `validate()` | runs all validators, shows errors, returns `bool` |
| `save()` | runs all `onSaved` |
| `reset()` | restores initial values, clears errors |

## Good validation UX
- Validate on submit, then on interaction (`onUserInteraction`).
- Messages say how to fix: "At least 8 characters", not "Invalid".
- Disable the button while submitting to stop double taps.
- Server errors (e.g. "email taken") can be shown via `errorText` or a SnackBar.

## Common mistakes
- **Creating the `GlobalKey` in `build`** – a new key each rebuild loses the form state.
- **Forgetting `save()`** and wondering why values are empty.
- **Cross-field checks with stale values** – read the other field from its controller.

## Remember it
> **"Key, validate, save, send."**

## Mind map
```text
Form
├── GlobalKey<FormState> (create once)
├── Fields: TextFormField · DropdownButtonFormField · FormField<T>
├── Submit: validate() → save() → send
├── autovalidateMode: onUserInteraction
└── UX: helpful messages · disable while submitting · server errors
```

## Practice
Add a "I accept the terms" checkbox that must be ticked. (Hint: `FormField<bool>`.)

**Solution**
```dart
FormField<bool>(
  initialValue: false,
  validator: (v) => v == true ? null : 'Please accept the terms',
  builder: (field) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      CheckboxListTile(
        value: field.value,
        onChanged: field.didChange,
        title: const Text('I accept the terms'),
      ),
      if (field.hasError)
        Text(field.errorText!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
    ],
  ),
);
```

## Connects to
- Next: [Checkbox, Switch, Radio, Slider and Dropdown](assets/selection_controls.md)
- Project: [Todo App](assets/project_todo_app.md).

## Reference
- Flutter docs, *Build a form with validation*: https://docs.flutter.dev/cookbook/forms/validation
