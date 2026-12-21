# Hisab BD — Modern Calculator

A beautiful Material 3 calculator app built with Flutter by **Md Rabbi Rayhan**.
Standard + scientific calculator with a live result preview, memory keys,
persistent history, a 7-category unit converter and a discount calculator —
all working fully offline.

## Features

### Calculator
- Live preview while you type, auto-closing parentheses
- `+ − × ÷ %`, parentheses, decimal, backspace, AC, `+/−`, equals
- Thousands separators and an auto-shrinking display
- Own expression parser (tokenizer + recursive descent) with correct
  precedence, implicit multiplication (`2π`, `3(4+1)`), and friendly
  error messages (division by zero, domain errors, syntax errors)

### Scientific mode
- sin / cos / tan with DEG ⇄ RAD toggle
- ln, log₁₀, √, x², x^y, π, e, factorial (x!), 1/x, |x|, Ans

### Memory & history
- MC / MR / M+ / M− with an on-screen memory indicator
- Every finished calculation is saved to a JSON file on the device
- History tab: tap to reuse a result, swipe or tap to delete, clear all

### Converter
- Length, mass, temperature, area, volume, speed and data
- Category chips, from/to unit pickers, swap button, live conversion
- Bonus discount calculator (price + % → you pay / you save)

### Personalisation
- Light / dark / system theme (Material 3, deep-green seed)
- Haptic feedback toggle, decimal-places setting
- Open with the scientific pad expanded, if you like

## Screenshots

| Calculator | Scientific | Converter | History |
| --- | --- | --- | --- |
| _coming soon_ | _coming soon_ | _coming soon_ | _coming soon_ |

## Tech stack

- **Flutter** (Material 3) + **Dart**
- **provider** for state management
- **path_provider** + JSON files for offline persistence
  (no key-value plugin needed)
- **intl** for history timestamps
- Hand-written expression parser and unit-conversion engine — no
  calculator/converter packages

## Folder structure

```
lib/
├── main.dart                  # entry point, provider wiring
├── app.dart                   # MaterialApp + theme mode
├── theme/
│   ├── app_colors.dart        # brand colours
│   └── app_theme.dart         # Material 3 light/dark themes
├── models/
│   ├── app_settings.dart      # persisted user preferences
│   ├── calc_key.dart          # keypad key description
│   ├── history_entry.dart     # one saved calculation
│   └── unit_definition.dart   # unit + category models
├── services/
│   ├── expression_parser.dart # tokenizer + recursive-descent evaluator
│   ├── history_repository.dart
│   ├── storage_service.dart   # JSON files in app documents dir
│   └── unit_converter.dart    # unit catalogue + conversion math
├── providers/
│   ├── calculator_provider.dart
│   ├── converter_provider.dart
│   ├── history_provider.dart
│   └── settings_provider.dart
├── screens/
│   ├── home_screen.dart       # bottom-navigation shell
│   ├── calculator_screen.dart
│   ├── converter_screen.dart
│   ├── history_screen.dart
│   └── settings_screen.dart
├── widgets/
│   ├── calc_button.dart       # animated key with haptics
│   ├── display_panel.dart     # expression + live preview
│   ├── empty_state.dart
│   ├── history_tile.dart
│   ├── keypad.dart            # standard 5-column keypad
│   ├── memory_bar.dart        # MC MR M+ M−
│   ├── percentage_tool.dart   # discount calculator card
│   └── scientific_pad.dart
└── utils/
    ├── constants.dart
    └── number_format.dart     # separators, trimming, scientific notation
test/
├── calculator_provider_test.dart
├── expression_parser_test.dart
├── history_test.dart
├── number_format_test.dart
├── unit_converter_test.dart
└── widget_test.dart
```

## How to run

```bash
flutter pub get
flutter run
```

Run the tests and static analysis:

```bash
flutter analyze
flutter test
```

## Author

**Md Rabbi Rayhan** — Flutter developer, Bangladesh.

## License

MIT — see [LICENSE](LICENSE).
