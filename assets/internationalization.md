# Internationalization (i18n)

> **In one line:** move every user-facing string into `.arb` files, let `flutter gen-l10n` generate a typed `AppLocalizations` class, and format dates and numbers with `intl` – then adding a language is just adding a file.

**Module 3 · For everyone** · ⏱ 10 min · After: MaterialApp

## Why it matters
Most smartphone users don't have English as their first language. Apps in the user's language get better ratings and reach. Retro-fitting i18n late is painful; set it up early.

## 1. Dependencies and config
```yaml
# pubspec.yaml
dependencies:
  flutter_localizations:
    sdk: flutter
  intl: any
flutter:
  generate: true
```
```yaml
# l10n.yaml (project root)
arb-dir: lib/l10n
template-arb-file: app_en.arb
output-localization-file: app_localizations.dart
```

## 2. ARB files
```json
// lib/l10n/app_en.arb
{
  "appTitle": "Learn Flutter",
  "greeting": "Hello {name}!",
  "@greeting": { "placeholders": { "name": { "type": "String" } } },
  "lessonsLeft": "{count, plural, =0{All done!} =1{1 lesson left} other{{count} lessons left}}",
  "@lessonsLeft": { "placeholders": { "count": { "type": "int" } } }
}
```
```json
// lib/l10n/app_hi.arb
{
  "appTitle": "फ़्लटर सीखें",
  "greeting": "नमस्ते {name}!",
  "lessonsLeft": "{count, plural, =0{सब पूरा!} other{{count} पाठ बाकी}}"
}
```
Run `flutter gen-l10n` (or just `flutter run`) to generate the class.

## 3. Wire it into MaterialApp
```dart
MaterialApp(
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  onGenerateTitle: (context) => AppLocalizations.of(context)!.appTitle,
  home: const HomeScreen(),
);
```

## 4. Use it
```dart
final l10n = AppLocalizations.of(context)!;
Text(l10n.greeting('Asha'));
Text(l10n.lessonsLeft(3));               // plural rules per language
```

## Dates, numbers, directions
```dart
DateFormat.yMMMd(Localizations.localeOf(context).toString()).format(DateTime.now());
NumberFormat.currency(locale: 'en_IN', symbol: '₹').format(1299.5); // ₹1,299.50
```
Right-to-left languages (Arabic, Hebrew) flip layouts automatically if you use `start`/`end` (`EdgeInsetsDirectional`, `AlignmentDirectional`) instead of `left`/`right`.

## Common mistakes
- **Concatenating translated pieces** (`'You have ' + n + ' lessons'`) – word order differs; use placeholders and plurals.
- **Hard-coded `left`/`right` paddings** – wrong in RTL.
- **Text that only fits in English** – German is ~30% longer; let text wrap.

## Remember it
> **"No string in code: ARB in, generated getters out."**

## Mind map
```text
i18n
├── Setup: flutter_localizations · intl · generate: true · l10n.yaml
├── ARB: keys · placeholders · plural/select
├── Generated: AppLocalizations.of(context)!.key
├── MaterialApp: delegates · supportedLocales
├── Format: DateFormat · NumberFormat
└── RTL: Directional paddings/alignment
```

## Practice
Add a `quizScore` message "You scored {score}%" and use it.

**Solution**
```json
"quizScore": "You scored {score}%",
"@quizScore": { "placeholders": { "score": { "type": "int" } } }
```
```dart
Text(AppLocalizations.of(context)!.quizScore(87));
```

## Connects to
- Next: [Accessibility and Semantics](assets/accessibility.md)
- Before: [Text and Text Styles](assets/text.md).

## Reference
- Flutter docs, *Internationalizing Flutter apps*: https://docs.flutter.dev/ui/accessibility-and-internationalization/internationalization
