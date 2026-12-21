import 'dart:math' as math;

/// Whether trigonometric functions expect degrees or radians.
enum AngleMode { degrees, radians }

/// Thrown for any invalid expression or math domain error.
///
/// [message] is short and safe to show directly in the UI.
class CalcException implements Exception {
  const CalcException(this.message);

  final String message;

  @override
  String toString() => message;
}

enum _TokenKind { number, operator, function, constant, openParen, closeParen }

class _Token {
  const _Token(this.kind, this.text, [this.value]);

  final _TokenKind kind;
  final String text;
  final double? value;

  @override
  String toString() => text;
}

/// A small, dependency-free expression evaluator.
///
/// Supports `+ - * / ^`, postfix `%` (percent) and `!` (factorial),
/// parentheses, implicit multiplication (`2π`, `3(4+1)`, `2sin(30)`),
/// constants `π`/`pi` and `e`, and the functions `sin cos tan ln log
/// sqrt abs`. Display symbols (`× ÷ − π √`) are accepted directly.
///
/// Grammar (recursive descent):
/// ```
/// expression := term (('+' | '-') term)*
/// term       := unary (('*' | '/' | implicit) unary)*
/// unary      := ('-' | '+') unary | power
/// power      := postfix ('^' unary)?        // right-associative
/// postfix    := primary ('!' | '%')*
/// primary    := number | constant | function '(' expression ')'
///             | '(' expression ')'
/// ```
class ExpressionParser {
  const ExpressionParser({this.angleMode = AngleMode.degrees});

  final AngleMode angleMode;

  static const Set<String> _functions = {
    'sin',
    'cos',
    'tan',
    'ln',
    'log',
    'sqrt',
    'abs',
  };

  /// Evaluates [input] and returns the result.
  ///
  /// Throws [CalcException] on syntax errors, division by zero and
  /// domain errors (e.g. `sqrt(-1)`, `ln(0)`, `(-3)!`).
  double evaluate(String input) {
    final tokens = _tokenize(input);
    if (tokens.isEmpty) {
      throw const CalcException('Empty expression');
    }
    final state = _ParserState(tokens, angleMode);
    final result = state.parseExpression();
    if (!state.isAtEnd) {
      throw CalcException('Unexpected "${state.current.text}"');
    }
    if (result.isNaN) {
      throw const CalcException('Undefined result');
    }
    if (result.isInfinite) {
      throw const CalcException('Result too large');
    }
    return result;
  }

  /// Like [evaluate] but returns `null` instead of throwing.
  /// Used for the live preview while the user is still typing.
  double? tryEvaluate(String input) {
    try {
      return evaluate(input);
    } on CalcException {
      return null;
    }
  }

  List<_Token> _tokenize(String input) {
    final source = input
        .replaceAll('×', '*')
        .replaceAll('÷', '/')
        .replaceAll('−', '-')
        .replaceAll('–', '-')
        .replaceAll(',', '')
        .replaceAll(' ', '');
    final tokens = <_Token>[];
    var i = 0;
    while (i < source.length) {
      final char = source[i];
      if (_isDigit(char) || char == '.') {
        final start = i;
        var dots = 0;
        while (i < source.length && (_isDigit(source[i]) || source[i] == '.')) {
          if (source[i] == '.') dots++;
          i++;
        }
        // Scientific notation, e.g. 1.5e3 or 2E-4 (only when digits follow).
        if (i < source.length &&
            (source[i] == 'e' || source[i] == 'E') &&
            i + 1 < source.length &&
            (_isDigit(source[i + 1]) ||
                ((source[i + 1] == '-' || source[i + 1] == '+') &&
                    i + 2 < source.length &&
                    _isDigit(source[i + 2])))) {
          i++; // consume e
          if (source[i] == '-' || source[i] == '+') i++;
          while (i < source.length && _isDigit(source[i])) {
            i++;
          }
        }
        final text = source.substring(start, i);
        final value = double.tryParse(text);
        if (value == null || dots > 1) {
          throw CalcException('Invalid number "$text"');
        }
        tokens.add(_Token(_TokenKind.number, text, value));
        continue;
      }
      if (char == 'π') {
        tokens.add(const _Token(_TokenKind.constant, 'π', math.pi));
        i++;
        continue;
      }
      if (char == '√') {
        tokens.add(const _Token(_TokenKind.function, 'sqrt'));
        i++;
        continue;
      }
      if (_isLetter(char)) {
        final start = i;
        while (i < source.length && _isLetter(source[i])) {
          i++;
        }
        final word = source.substring(start, i).toLowerCase();
        if (_functions.contains(word)) {
          tokens.add(_Token(_TokenKind.function, word));
        } else if (word == 'pi') {
          tokens.add(const _Token(_TokenKind.constant, 'π', math.pi));
        } else if (word == 'e') {
          tokens.add(const _Token(_TokenKind.constant, 'e', math.e));
        } else {
          throw CalcException('Unknown function "$word"');
        }
        continue;
      }
      switch (char) {
        case '+':
        case '-':
        case '*':
        case '/':
        case '^':
        case '%':
        case '!':
          tokens.add(_Token(_TokenKind.operator, char));
        case '(':
          tokens.add(const _Token(_TokenKind.openParen, '('));
        case ')':
          tokens.add(const _Token(_TokenKind.closeParen, ')'));
        default:
          throw CalcException('Unexpected character "$char"');
      }
      i++;
    }
    return tokens;
  }

  static bool _isDigit(String char) =>
      char.codeUnitAt(0) >= 48 && char.codeUnitAt(0) <= 57;

  static bool _isLetter(String char) {
    final code = char.codeUnitAt(0);
    return (code >= 65 && code <= 90) || (code >= 97 && code <= 122);
  }
}

class _ParserState {
  _ParserState(this._tokens, this._angleMode);

  final List<_Token> _tokens;
  final AngleMode _angleMode;
  var _index = 0;

  bool get isAtEnd => _index >= _tokens.length;

  _Token get current => _tokens[_index];

  _Token _advance() => _tokens[_index++];

  bool _matchOperator(String op) {
    if (!isAtEnd && current.kind == _TokenKind.operator && current.text == op) {
      _index++;
      return true;
    }
    return false;
  }

  double parseExpression() {
    var value = _parseTerm();
    while (!isAtEnd &&
        current.kind == _TokenKind.operator &&
        (current.text == '+' || current.text == '-')) {
      final op = _advance().text;
      final rhs = _parseTerm();
      value = op == '+' ? value + rhs : value - rhs;
    }
    return value;
  }

  double _parseTerm() {
    var value = _parseUnary();
    while (!isAtEnd) {
      if (current.kind == _TokenKind.operator &&
          (current.text == '*' || current.text == '/')) {
        final op = _advance().text;
        final rhs = _parseUnary();
        if (op == '/') {
          if (rhs == 0) {
            throw const CalcException('Cannot divide by zero');
          }
          value /= rhs;
        } else {
          value *= rhs;
        }
      } else if (current.kind == _TokenKind.openParen ||
          current.kind == _TokenKind.function ||
          current.kind == _TokenKind.constant) {
        // Implicit multiplication: 2π, 3(4+1), 2sin(30), (1+2)(3+4).
        value *= _parseUnary();
      } else {
        break;
      }
    }
    return value;
  }

  double _parseUnary() {
    if (_matchOperator('-')) return -_parseUnary();
    if (_matchOperator('+')) return _parseUnary();
    return _parsePower();
  }

  double _parsePower() {
    final base = _parsePostfix();
    if (_matchOperator('^')) {
      // Right-associative, and the exponent may itself be negative: 2^-3.
      final exponent = _parseUnary();
      final result = math.pow(base, exponent).toDouble();
      if (result.isNaN) {
        throw const CalcException('Undefined power');
      }
      return result;
    }
    return base;
  }

  double _parsePostfix() {
    var value = _parsePrimary();
    while (!isAtEnd && current.kind == _TokenKind.operator) {
      if (current.text == '!') {
        _advance();
        value = _factorial(value);
      } else if (current.text == '%') {
        _advance();
        value /= 100;
      } else {
        break;
      }
    }
    return value;
  }

  double _parsePrimary() {
    if (isAtEnd) {
      throw const CalcException('Incomplete expression');
    }
    final token = _advance();
    switch (token.kind) {
      case _TokenKind.number:
      case _TokenKind.constant:
        return token.value!;
      case _TokenKind.openParen:
        final value = parseExpression();
        _expectCloseParen();
        return value;
      case _TokenKind.function:
        if (isAtEnd || current.kind != _TokenKind.openParen) {
          throw CalcException('${token.text} needs ( … )');
        }
        _advance(); // consume '('
        final argument = parseExpression();
        _expectCloseParen();
        return _applyFunction(token.text, argument);
      case _TokenKind.operator:
      case _TokenKind.closeParen:
        throw CalcException('Unexpected "${token.text}"');
    }
  }

  void _expectCloseParen() {
    if (isAtEnd || current.kind != _TokenKind.closeParen) {
      throw const CalcException('Missing closing )');
    }
    _advance();
  }

  double _applyFunction(String name, double x) {
    switch (name) {
      case 'sin':
        return math.sin(_toRadians(x));
      case 'cos':
        return math.cos(_toRadians(x));
      case 'tan':
        final radians = _toRadians(x);
        if (math.cos(radians).abs() < 1e-12) {
          throw const CalcException('tan is undefined here');
        }
        return math.tan(radians);
      case 'ln':
        if (x <= 0) throw const CalcException('ln needs a positive number');
        return math.log(x);
      case 'log':
        if (x <= 0) throw const CalcException('log needs a positive number');
        return math.log(x) / math.ln10;
      case 'sqrt':
        if (x < 0) throw const CalcException('√ of a negative number');
        return math.sqrt(x);
      case 'abs':
        return x.abs();
      default:
        throw CalcException('Unknown function "$name"');
    }
  }

  double _toRadians(double x) =>
      _angleMode == AngleMode.degrees ? x * math.pi / 180 : x;

  double _factorial(double x) {
    if (x < 0 || x != x.roundToDouble()) {
      throw const CalcException('! needs a whole number ≥ 0');
    }
    if (x > 170) {
      throw const CalcException('Result too large');
    }
    var result = 1.0;
    for (var n = 2; n <= x; n++) {
      result *= n;
    }
    return result;
  }
}
