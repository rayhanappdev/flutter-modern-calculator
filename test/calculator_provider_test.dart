import 'package:flutter_modern_calculator/providers/calculator_provider.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late CalculatorProvider calculator;

  setUp(() => calculator = CalculatorProvider());

  void type(String keys) {
    for (final key in keys.split('')) {
      if ('0123456789'.contains(key)) {
        calculator.inputDigit(key);
      } else if (key == '.') {
        calculator.inputDecimal();
      } else if (key == '(') {
        calculator.inputOpenParen();
      } else if (key == ')') {
        calculator.inputCloseParen();
      } else {
        calculator.inputOperator(key);
      }
    }
  }

  group('typing and preview', () {
    test('live preview follows the expression', () {
      type('12+3');
      expect(calculator.expression, '12+3');
      expect(calculator.preview, 15);
    });

    test('preview auto-closes parentheses', () {
      type('2×(3+4');
      expect(calculator.preview, 14);
    });

    test('plain number has no preview', () {
      type('42');
      expect(calculator.preview, isNull);
    });

    test('operator press replaces pending operator', () {
      type('5+');
      calculator.inputOperator('×');
      expect(calculator.expression, '5×');
    });

    test('decimal point only once per number', () {
      type('1.2.3');
      expect(calculator.expression, '1.23');
    });

    test('backspace removes function opener in one press', () {
      calculator.inputFunction('sin');
      calculator.inputDigit('3');
      calculator.backspace();
      expect(calculator.expression, 'sin(');
      calculator.backspace();
      expect(calculator.expression, '');
    });
  });

  group('equals', () {
    test('returns a history entry and shows the result', () {
      type('6×7');
      final entry = calculator.equals();
      expect(entry, isNotNull);
      expect(entry!.expression, '6×7');
      expect(entry.result, 42);
      expect(calculator.expression, '42');
      expect(calculator.lastAnswer, 42);
    });

    test('digit after equals starts fresh, operator continues', () {
      type('6×7');
      calculator.equals();
      calculator.inputDigit('5');
      expect(calculator.expression, '5');

      calculator.clear();
      type('6×7');
      calculator.equals();
      calculator.inputOperator('+');
      calculator.inputDigit('8');
      expect(calculator.preview, 50);
    });

    test('division by zero sets an error instead of crashing', () {
      type('1÷0');
      final entry = calculator.equals();
      expect(entry, isNull);
      expect(calculator.error, contains('zero'));
    });
  });

  group('sign, memory and angle mode', () {
    test('toggle sign on a plain number and on an expression', () {
      type('25');
      calculator.toggleSign();
      expect(calculator.expression, '−25');
      calculator.toggleSign();
      expect(calculator.expression, '25');

      calculator.clear();
      type('2+3');
      calculator.toggleSign();
      expect(calculator.preview, -5);
    });

    test('memory add, recall, subtract, clear', () {
      type('10');
      calculator.memoryAdd();
      expect(calculator.hasMemory, isTrue);
      expect(calculator.memoryValue, 10);

      calculator.clear();
      type('3');
      calculator.memorySubtract();
      expect(calculator.memoryValue, 7);

      calculator.clear();
      calculator.memoryRecall();
      expect(calculator.expression, '7');

      calculator.memoryClear();
      expect(calculator.hasMemory, isFalse);
    });

    test('DEG/RAD toggle changes trig preview', () {
      calculator.inputFunction('sin');
      type('90)');
      expect(calculator.preview, closeTo(1, 1e-12));
      calculator.toggleAngleMode();
      expect(calculator.isDegrees, isFalse);
      expect(calculator.preview, closeTo(0.8939966636, 1e-9));
    });
  });
}
