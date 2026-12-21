/// Visual/semantic kind of a calculator key, used for keypad colours.
enum CalcKeyKind {
  /// Digits and decimal point.
  number,

  /// Binary operators: + − × ÷ and equals-adjacent actions.
  operator,

  /// Utility actions: AC, backspace, %, parentheses, +/−.
  action,

  /// Scientific functions.
  scientific,

  /// The equals key (filled accent).
  equals,
}

/// Immutable description of one keypad key.
class CalcKey {
  const CalcKey({
    required this.label,
    required this.kind,
    this.semanticsLabel,
    this.flex = 1,
  });

  /// Text shown on the key.
  final String label;

  final CalcKeyKind kind;

  /// Accessibility label when [label] is a symbol.
  final String? semanticsLabel;

  /// Relative width inside its row.
  final int flex;
}
