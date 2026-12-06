# Accessibility and Semantics

> **In one line:** make the app usable for everyone: label controls for screen readers, keep text scalable and contrast high, make tap targets big, and respect reduced motion.

**Module 3 · For everyone** · ⏱ 8 min · After: Text, Buttons and Gestures

## Why it matters
Around 1 in 6 people live with a disability, and everyone is "temporarily impaired" sometimes (bright sunlight, one hand on a bus). Accessible apps are also easier to test and score better in store reviews.

## Screen readers (TalkBack, VoiceOver)
Flutter builds a **semantics tree** next to the widget tree. Most material widgets describe themselves; you fill the gaps:
```dart
IconButton(
  icon: const Icon(Icons.bookmark_add),
  tooltip: 'Save lesson',           // read aloud + long-press hint
  onPressed: _save,
);

Semantics(
  label: 'Lesson progress: 3 of 10',
  child: const CustomProgressRing(value: 0.3),   // custom painting has no text
);

Image.asset('assets/images/dice-4.png', semanticLabel: 'Dice showing four');
const Icon(Icons.star, semanticLabel: 'Favourite');

ExcludeSemantics(child: decorativeSparkles);     // hide pure decoration
MergeSemantics(child: Row(children: [checkbox, label])); // read as one item
```

## Text size and contrast
- Never fix text in tight boxes; test with the largest system font (`MediaQuery.textScalerOf`).
- Contrast ratio at least **4.5:1** for normal text, **3:1** for large text and icons. Theme `on*` colours help.
- Don't use colour alone to show state (add an icon or text: ✓ / ✗).

## Touch and focus
- Tap targets ≥ **48×48** dp (Material buttons already are).
- Logical focus order for keyboards/switch access; `FocusTraversalGroup` and `autofocus` where it helps.

## Motion
Check `MediaQuery.disableAnimationsOf(context)` and shorten or skip non-essential animation.

## Test it
- Turn on TalkBack / VoiceOver and use your app eyes-closed for two minutes.
- Debug overlay: `MaterialApp(showSemanticsDebugger: true)`.
- Automated checks in widget tests:
```dart
final handle = tester.ensureSemantics();
await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
await expectLater(tester, meetsGuideline(textContrastGuideline));
handle.dispose();
```

## Common mistakes
- **Icon-only buttons without `tooltip`/label.**
- **Images of text** – screen readers can't read them.
- **GestureDetector on plain containers** – no button semantics; prefer `InkWell`/buttons or add `Semantics(button: true, ...)`.

## Remember it
> **"Label it, size it, contrast it, calm it."**

## Mind map
```text
Accessibility
├── Screen readers: tooltip · semanticLabel · Semantics · Exclude/MergeSemantics
├── Text: scalable · contrast 4.5:1 · not colour-only
├── Touch: ≥48 dp targets · focus order
├── Motion: disableAnimationsOf
└── Test: TalkBack/VoiceOver · semantics debugger · meetsGuideline
```

## Practice
A custom "like" heart is a `GestureDetector` around an `Icon`. Make it accessible.

**Solution**
```dart
Semantics(
  button: true,
  toggled: _liked,
  label: 'Like lesson',
  child: InkWell(
    onTap: _toggle,
    customBorder: const CircleBorder(),
    child: Padding(
      padding: const EdgeInsets.all(12),              // 48 dp target
      child: Icon(_liked ? Icons.favorite : Icons.favorite_border),
    ),
  ),
);
```

## Connects to
- Next track: [Packages and Plugins](assets/packages_plugins.md)
- Later: [Widget Tests](assets/widget_tests.md) can check accessibility guidelines.

## Reference
- Flutter docs, *Accessibility*: https://docs.flutter.dev/ui/accessibility-and-internationalization/accessibility
