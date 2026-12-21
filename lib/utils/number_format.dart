/// Number formatting helpers for the calculator display.
///
/// Results get thousands separators, trailing zeros are trimmed, and
/// very large/small magnitudes fall back to scientific notation so the
/// display never shows a wall of digits.
abstract final class NumberFormat {
  /// Formats a calculation [value] for display.
  ///
  /// [decimalPlaces] caps the fractional digits (Settings option).
  static String formatResult(double value, {int decimalPlaces = 10}) {
    if (value.isNaN) return 'Error';
    if (value.isInfinite) return value.isNegative ? '-∞' : '∞';
    if (value == 0) return '0';

    final magnitude = value.abs();
    if (magnitude >= 1e15 || magnitude < 1e-9) {
      return _scientific(value, decimalPlaces);
    }

    // Round to the requested precision first so 0.1 + 0.2 shows 0.3.
    final rounded = double.parse(value.toStringAsFixed(decimalPlaces));
    if (rounded == 0) return '0';
    if (rounded == rounded.truncateToDouble()) {
      return addThousandsSeparators(rounded.toInt().toString());
    }
    var text = rounded.toStringAsFixed(decimalPlaces);
    text = text.replaceFirst(RegExp(r'0+$'), '');
    text = text.replaceFirst(RegExp(r'\.$'), '');
    final parts = text.split('.');
    final whole = addThousandsSeparators(parts[0]);
    return parts.length > 1 ? '$whole.${parts[1]}' : whole;
  }

  /// Inserts `,` thousands separators into an integer string,
  /// preserving a leading minus sign.
  static String addThousandsSeparators(String integerText) {
    final negative = integerText.startsWith('-');
    final digits = negative ? integerText.substring(1) : integerText;
    final buffer = StringBuffer();
    for (var i = 0; i < digits.length; i++) {
      if (i > 0 && (digits.length - i) % 3 == 0) buffer.write(',');
      buffer.write(digits[i]);
    }
    return negative ? '-$buffer' : buffer.toString();
  }

  /// Adds thousands separators to every number literal inside a typed
  /// [expression], e.g. `1234567+890` → `1,234,567+890`.
  static String formatExpression(String expression) {
    return expression.replaceAllMapped(RegExp(r'\d+\.?\d*|\.\d+'), (match) {
      final literal = match.group(0)!;
      final dotIndex = literal.indexOf('.');
      if (dotIndex == -1) return addThousandsSeparators(literal);
      final whole = literal.substring(0, dotIndex);
      final fraction = literal.substring(dotIndex);
      return '${whole.isEmpty ? '' : addThousandsSeparators(whole)}$fraction';
    });
  }

  /// Plain, separator-free text for putting a value back into the
  /// expression (so the parser can read it again).
  static String toExpressionText(double value, {int decimalPlaces = 12}) {
    if (value == value.truncateToDouble() && value.abs() < 1e15) {
      return value.toInt().toString();
    }
    var text = value.toStringAsFixed(decimalPlaces);
    text = text.replaceFirst(RegExp(r'0+$'), '');
    text = text.replaceFirst(RegExp(r'\.$'), '');
    return text;
  }

  static String _scientific(double value, int decimalPlaces) {
    final places = decimalPlaces.clamp(2, 10);
    var text = value.toStringAsExponential(places);
    // 1.5000000000e+15 → 1.5e15
    text = text.replaceFirstMapped(RegExp(r'(\.\d*?)0+(e)'), (match) {
      final fraction = match.group(1)!;
      return '${fraction == '.' ? '' : fraction}e';
    });
    text = text.replaceFirst('e+', 'e');
    return text;
  }
}
