import 'dart:math' as math;

import 'package:flutter_modern_calculator/services/expression_parser.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const parser = ExpressionParser();
  const radians = ExpressionParser(angleMode: AngleMode.radians);

  group('basic arithmetic and precedence', () {
    test('adds and subtracts', () {
      expect(parser.evaluate('2+3'), 5);
      expect(parser.evaluate('10-4-3'), 3);
    });

    test('multiplication binds tighter than addition', () {
      expect(parser.evaluate('2+3*4'), 14);
      expect(parser.evaluate('2*3+4*5'), 26);
    });

    test('division and display symbols', () {
      expect(parser.evaluate('10/4'), 2.5);
      expect(parser.evaluate('6×7'), 42);
      expect(parser.evaluate('9÷3'), 3);
      expect(parser.evaluate('5−8'), -3);
    });

    test('parentheses override precedence', () {
      expect(parser.evaluate('(2+3)*4'), 20);
      expect(parser.evaluate('2*(3+(4*5))'), 46);
    });

    test('unary minus', () {
      expect(parser.evaluate('-5+3'), -2);
      expect(parser.evaluate('5*-3'), -15);
      expect(parser.evaluate('--5'), 5);
    });

    test('decimals and scientific notation', () {
      expect(parser.evaluate('0.1+0.2'), closeTo(0.3, 1e-12));
      expect(parser.evaluate('1.5e3'), 1500);
      expect(parser.evaluate('.5*2'), 1);
    });
  });

  group('power, percent, factorial', () {
    test('power is right-associative', () {
      expect(parser.evaluate('2^3'), 8);
      expect(parser.evaluate('2^3^2'), 512);
      expect(parser.evaluate('2^-2'), 0.25);
    });

    test('power binds tighter than unary minus', () {
      expect(parser.evaluate('-2^2'), -4);
      expect(parser.evaluate('(-2)^2'), 4);
    });

    test('percent is postfix divide-by-100', () {
      expect(parser.evaluate('50%'), 0.5);
      expect(parser.evaluate('200+10%'), closeTo(200.1, 1e-12));
      expect(parser.evaluate('200*10%'), 20);
    });

    test('factorial', () {
      expect(parser.evaluate('5!'), 120);
      expect(parser.evaluate('0!'), 1);
      expect(parser.evaluate('3!+1'), 7);
    });
  });

  group('functions and constants', () {
    test('trig in degrees by default', () {
      expect(parser.evaluate('sin(30)'), closeTo(0.5, 1e-12));
      expect(parser.evaluate('cos(60)'), closeTo(0.5, 1e-12));
      expect(parser.evaluate('tan(45)'), closeTo(1, 1e-12));
    });

    test('trig in radians mode', () {
      expect(radians.evaluate('sin(π/2)'), closeTo(1, 1e-12));
      expect(radians.evaluate('cos(0)'), 1);
    });

    test('log, ln, sqrt, abs', () {
      expect(parser.evaluate('log(1000)'), closeTo(3, 1e-12));
      expect(parser.evaluate('ln(e)'), closeTo(1, 1e-12));
      expect(parser.evaluate('sqrt(144)'), 12);
      expect(parser.evaluate('√(81)'), 9);
      expect(parser.evaluate('abs(-7)'), 7);
    });

    test('constants pi and e', () {
      expect(parser.evaluate('π'), closeTo(math.pi, 1e-15));
      expect(parser.evaluate('e'), closeTo(math.e, 1e-15));
    });

    test('implicit multiplication', () {
      expect(parser.evaluate('2π'), closeTo(2 * math.pi, 1e-12));
      expect(parser.evaluate('3(4+1)'), 15);
      expect(parser.evaluate('(1+2)(3+4)'), 21);
      expect(parser.evaluate('2sin(30)'), closeTo(1, 1e-12));
    });
  });

  group('errors', () {
    test('division by zero', () {
      expect(() => parser.evaluate('1/0'), throwsA(isA<CalcException>()));
      expect(parser.tryEvaluate('1/0'), isNull);
    });

    test('syntax errors', () {
      expect(() => parser.evaluate('2+'), throwsA(isA<CalcException>()));
      expect(() => parser.evaluate('(2+3'), throwsA(isA<CalcException>()));
      expect(() => parser.evaluate('2++*3'), throwsA(isA<CalcException>()));
      expect(() => parser.evaluate(''), throwsA(isA<CalcException>()));
    });

    test('domain errors', () {
      expect(() => parser.evaluate('sqrt(-1)'), throwsA(isA<CalcException>()));
      expect(() => parser.evaluate('ln(0)'), throwsA(isA<CalcException>()));
      expect(() => parser.evaluate('log(-5)'), throwsA(isA<CalcException>()));
      expect(() => parser.evaluate('(-3)!'), throwsA(isA<CalcException>()));
      expect(() => parser.evaluate('2.5!'), throwsA(isA<CalcException>()));
      expect(() => parser.evaluate('tan(90)'), throwsA(isA<CalcException>()));
    });

    test('tryEvaluate returns null instead of throwing', () {
      expect(parser.tryEvaluate('2+'), isNull);
      expect(parser.tryEvaluate('2+2'), 4);
    });
  });
}
