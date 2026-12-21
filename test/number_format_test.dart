import 'package:flutter_modern_calculator/utils/number_format.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('formatResult', () {
    test('integers get thousands separators', () {
      expect(NumberFormat.formatResult(1234567), '1,234,567');
      expect(NumberFormat.formatResult(-98765), '-98,765');
      expect(NumberFormat.formatResult(100), '100');
      expect(NumberFormat.formatResult(0), '0');
    });

    test('decimals trim trailing zeros and float noise', () {
      expect(NumberFormat.formatResult(0.1 + 0.2), '0.3');
      expect(NumberFormat.formatResult(2.5000), '2.5');
      expect(NumberFormat.formatResult(1234.5678), '1,234.5678');
    });

    test('respects decimal places setting', () {
      expect(NumberFormat.formatResult(1 / 3, decimalPlaces: 2), '0.33');
      expect(NumberFormat.formatResult(1 / 3, decimalPlaces: 6), '0.333333');
    });

    test('very large and small values use scientific notation', () {
      expect(NumberFormat.formatResult(1.5e15), '1.5e15');
      expect(NumberFormat.formatResult(2.5e-10), '2.5e-10');
    });
  });

  group('formatExpression', () {
    test('separates number literals inside an expression', () {
      expect(NumberFormat.formatExpression('1234567+890'), '1,234,567+890');
      expect(
        NumberFormat.formatExpression('sin(12345.5)×2'),
        'sin(12,345.5)×2',
      );
    });

    test('leaves small numbers untouched', () {
      expect(NumberFormat.formatExpression('12+3.4'), '12+3.4');
    });
  });

  group('toExpressionText', () {
    test('produces parser-friendly plain text', () {
      expect(NumberFormat.toExpressionText(42), '42');
      expect(NumberFormat.toExpressionText(-2.5), '-2.5');
      expect(NumberFormat.toExpressionText(0.30000000000000004), '0.3');
    });
  });
}
