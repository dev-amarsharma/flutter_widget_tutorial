# Checkbox, Switch, Radio, Slider and Dropdown

> **In one line:** selection controls are *controlled* widgets: they show a `value` you keep in state and report changes through `onChanged`.

**Module 1 · Input** · ⏱ 9 min · After: setState Basics

## Why it matters
Settings pages, filters and quizzes are built from these controls. They all follow the same pattern, so learn it once and use them all.

## The pattern
```dart
bool _notifications = true;            // 1. state

Switch(
  value: _notifications,               // 2. show it
  onChanged: (v) => setState(() => _notifications = v), // 3. update it
);
```
`onChanged: null` disables the control.

## Each control
```dart
// Checkbox (+ label & tap area)
CheckboxListTile(
  title: const Text('Remember me'),
  value: _remember,
  onChanged: (v) => setState(() => _remember = v ?? false),
);

// Switch with label
SwitchListTile(
  title: const Text('Dark mode'),
  value: _dark,
  onChanged: (v) => setState(() => _dark = v),
);

// Radio buttons: one choice from a group (Flutter 3.35+ RadioGroup)
RadioGroup<Level>(
  groupValue: _level,
  onChanged: (v) => setState(() => _level = v!),
  child: Column(children: [
    for (final l in Level.values) RadioListTile<Level>(value: l, title: Text(l.name)),
  ]),
);

// Slider
Slider(
  value: _minutes,
  min: 5, max: 60, divisions: 11,
  label: '${_minutes.round()} min',
  onChanged: (v) => setState(() => _minutes = v),
);

// Dropdown (menu)
DropdownButton<String>(
  value: _language,
  items: const [
    DropdownMenuItem(value: 'dart', child: Text('Dart')),
    DropdownMenuItem(value: 'kotlin', child: Text('Kotlin')),
  ],
  onChanged: (v) => setState(() => _language = v!),
);
```
Older Flutter versions put `groupValue`/`onChanged` on each `RadioListTile` instead of a `RadioGroup`.

## Inside forms
Use `DropdownButtonFormField` (has `validator`) or wrap any control in `FormField<T>` to validate it with the rest of the form.

## Chips for filters
`FilterChip` (multi-select) and `ChoiceChip` (single-select) are compact alternatives, and `SegmentedButton` is the Material 3 control for 2–5 options.

## Common mistakes
- **Forgetting `setState` in `onChanged`** – the control snaps back.
- **Dropdown `value` not in `items`** → assertion error. Use `null` for "nothing selected" with a `hint`.
- **Tiny bare `Checkbox`** without a label – use the `ListTile` versions for bigger tap targets and accessibility.

## Remember it
> **"value shows it, onChanged changes it, setState makes it stick."**

## Mind map
```text
Selection controls
├── Pattern: value + onChanged + setState (null = disabled)
├── Checkbox · Switch → bool (…ListTile variants)
├── Radio → one of many (RadioGroup)
├── Slider → number in range (divisions, label)
├── DropdownButton / DropdownMenu → pick from list
├── Chips: FilterChip · ChoiceChip · SegmentedButton
└── Forms: DropdownButtonFormField · FormField<T>
```

## Practice
Build a quiz-length picker with a `SegmentedButton` for 5, 10 and 20 questions.

**Solution**
```dart
int _count = 10;

SegmentedButton<int>(
  segments: const [
    ButtonSegment(value: 5, label: Text('5')),
    ButtonSegment(value: 10, label: Text('10')),
    ButtonSegment(value: 20, label: Text('20')),
  ],
  selected: {_count},
  onSelectionChanged: (s) => setState(() => _count = s.first),
);
```

## Connects to
- Next: [Navigator: push and pop](assets/navigator_push_pop.md)
- Later: [SharedPreferences](assets/shared_preferences.md) saves these settings.

## Reference
- Material 3 components: https://m3.material.io/components
- API: RadioGroup – https://api.flutter.dev/flutter/widgets/RadioGroup-class.html
