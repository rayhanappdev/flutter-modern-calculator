import 'package:material_ui/material_ui.dart';

import '../models/history_entry.dart';
import '../services/expression_parser.dart';
import '../utils/number_format.dart';

/// State and input logic for the calculator keypad.
///
/// The [expression] is kept exactly as displayed (`× ÷ − π √ …`); the
/// [ExpressionParser] understands those symbols directly. A live
/// [preview] is recomputed after every key press.
class CalculatorProvider extends ChangeNotifier {
  CalculatorProvider({this._scientific = false});

  String _expression = '';
  double? _preview;
  String? _error;
  bool _justEvaluated = false;
  bool _scientific;
  AngleMode _angleMode = AngleMode.degrees;
  double? _memory;
  double? _lastAnswer;

  String get expression => _expression;

  /// Live result of the current expression, when it can be evaluated.
  double? get preview => _preview;

  /// Last error message (e.g. division by zero), cleared on next input.
  String? get error => _error;

  bool get justEvaluated => _justEvaluated;
  bool get scientific => _scientific;
  AngleMode get angleMode => _angleMode;
  bool get isDegrees => _angleMode == AngleMode.degrees;

  bool get hasMemory => _memory != null;
  double? get memoryValue => _memory;
  double? get lastAnswer => _lastAnswer;

  ExpressionParser get _parser => ExpressionParser(angleMode: _angleMode);

  // ---------------------------------------------------------------- keys

  void inputDigit(String digit) {
    _prepareForFreshInput();
    _expression += digit;
    _refresh();
  }

  void inputDecimal() {
    _prepareForFreshInput();
    final segment = _currentNumberSegment();
    if (segment.contains('.')) return;
    if (segment.isEmpty) {
      _expression += '0.';
    } else {
      _expression += '.';
    }
    _refresh();
  }

  /// [operator] is one of `+ − × ÷ ^`.
  void inputOperator(String operator) {
    _error = null;
    if (_expression.isEmpty) {
      if (operator == '−') {
        _expression = '−';
        _refresh();
      }
      return;
    }
    _justEvaluated = false;
    final last = _expression[_expression.length - 1];
    if (_isOperator(last)) {
      // Replace the pending operator, except allow a negative number
      // after × or ÷, e.g. 5×−3.
      if (operator == '−' && (last == '×' || last == '÷')) {
        _expression += operator;
      } else {
        _expression =
            _expression.substring(0, _expression.length - 1) + operator;
      }
    } else if (last == '(') {
      if (operator == '−') _expression += operator;
    } else {
      _expression += operator;
    }
    _refresh();
  }

  void inputOpenParen() {
    _prepareForFreshInput();
    _expression += '(';
    _refresh();
  }

  void inputCloseParen() {
    final open = '('.allMatches(_expression).length;
    final close = ')'.allMatches(_expression).length;
    if (open <= close || _expression.isEmpty) return;
    final last = _expression[_expression.length - 1];
    if (_isOperator(last) || last == '(') return;
    _justEvaluated = false;
    _expression += ')';
    _refresh();
  }

  /// Inserts a function call opener, e.g. `sin(` or `√(`.
  void inputFunction(String name) {
    _prepareForFreshInput();
    _expression += '$name(';
    _refresh();
  }

  /// Inserts a constant symbol: `π` or `e`.
  void inputConstant(String symbol) {
    _prepareForFreshInput();
    _expression += symbol;
    _refresh();
  }

  /// Postfix keys: `%` (percent) and `!` (factorial).
  void inputPostfix(String symbol) {
    if (_expression.isEmpty) return;
    final last = _expression[_expression.length - 1];
    if (_isOperator(last) || last == '(') return;
    _justEvaluated = false;
    _expression += symbol;
    _refresh();
  }

  /// `x²` — squares the current value/expression tail.
  void inputSquare() {
    if (_expression.isEmpty) return;
    _justEvaluated = false;
    _expression += '^2';
    _refresh();
  }

  /// `1/x` — reciprocal of the current value/expression tail.
  void inputReciprocal() {
    if (_expression.isEmpty) return;
    _justEvaluated = false;
    _expression += '^(−1)';
    _refresh();
  }

  /// `Ans` — inserts the last equals result.
  void inputAnswer() {
    final answer = _lastAnswer;
    if (answer == null) return;
    _prepareForFreshInput();
    _expression += NumberFormat.toExpressionText(answer);
    _refresh();
  }

  /// `+/−` — negates the current number, or wraps the whole
  /// expression in `−( … )` when it is not a plain number.
  void toggleSign() {
    if (_expression.isEmpty) {
      _expression = '−';
      _refresh();
      return;
    }
    _error = null;
    if (_expression.startsWith('−(') && _expression.endsWith(')')) {
      _expression = _expression.substring(2, _expression.length - 1);
    } else if (RegExp(r'^-?[\d.]+$')
        .hasMatch(_expression.replaceAll('−', '-'))) {
      _expression = _expression.startsWith('−')
          ? _expression.substring(1)
          : '−$_expression';
    } else {
      _expression = '−($_expression)';
    }
    _justEvaluated = false;
    _refresh();
  }

  void backspace() {
    if (_expression.isEmpty) return;
    _error = null;
    _justEvaluated = false;
    // Delete a whole function opener in one press: sin( ln( log( √(
    for (final name in ['sin(', 'cos(', 'tan(', 'log(', 'abs(', 'ln(', '√(']) {
      if (_expression.endsWith(name)) {
        _expression = _expression.substring(
          0,
          _expression.length - name.length,
        );
        _refresh();
        return;
      }
    }
    _expression = _expression.substring(0, _expression.length - 1);
    _refresh();
  }

  void clear() {
    _expression = '';
    _preview = null;
    _error = null;
    _justEvaluated = false;
    notifyListeners();
  }

  /// Evaluates the expression. On success the display shows the result
  /// and a [HistoryEntry] is returned for the caller to store.
  /// Returns `null` and sets [error] when evaluation fails.
  HistoryEntry? equals() {
    if (_expression.isEmpty) return null;
    final typed = _expression;
    try {
      final result = _parser.evaluate(_autoClose(typed));
      _lastAnswer = result;
      _expression = NumberFormat.toExpressionText(result).replaceAll('-', '−');
      _preview = null;
      _error = null;
      _justEvaluated = true;
      notifyListeners();
      return HistoryEntry(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        expression: typed,
        result: result,
        createdAt: DateTime.now(),
      );
    } on CalcException catch (exception) {
      _error = exception.message;
      _preview = null;
      notifyListeners();
      return null;
    }
  }

  /// Reuses a value from history/memory as a fresh expression.
  void loadValue(double value) {
    _expression = NumberFormat.toExpressionText(value).replaceAll('-', '−');
    _error = null;
    _justEvaluated = true;
    _refresh();
  }

  // -------------------------------------------------------------- toggles

  void toggleScientific() {
    _scientific = !_scientific;
    notifyListeners();
  }

  void setScientific(bool value) {
    if (_scientific == value) return;
    _scientific = value;
    notifyListeners();
  }

  void toggleAngleMode() {
    _angleMode = isDegrees ? AngleMode.radians : AngleMode.degrees;
    _refresh();
  }

  // --------------------------------------------------------------- memory

  void memoryClear() {
    _memory = null;
    notifyListeners();
  }

  void memoryRecall() {
    final value = _memory;
    if (value == null) return;
    _prepareForFreshInput();
    _expression += NumberFormat.toExpressionText(value).replaceAll('-', '−');
    _refresh();
  }

  void memoryAdd() => _memoryAdjust(1);

  void memorySubtract() => _memoryAdjust(-1);

  void _memoryAdjust(int sign) {
    final value = _currentValue();
    if (value == null) return;
    _memory = (_memory ?? 0) + sign * value;
    notifyListeners();
  }

  // -------------------------------------------------------------- helpers

  /// The value M+/M− should use: preview, or the expression itself.
  double? _currentValue() {
    if (_preview != null) return _preview;
    if (_expression.isEmpty) return null;
    return _parser.tryEvaluate(_autoClose(_expression));
  }

  /// After `=`, typing a digit/function starts a brand-new expression
  /// while typing an operator continues from the result.
  void _prepareForFreshInput() {
    _error = null;
    if (_justEvaluated) {
      _expression = '';
      _justEvaluated = false;
    }
  }

  String _currentNumberSegment() {
    final match = RegExp(r'[\d.]*$').firstMatch(_expression);
    return match?.group(0) ?? '';
  }

  bool _isOperator(String char) => '+-−×÷^'.contains(char);

  /// Closes any unclosed parentheses so `2×(3+4` previews as 14.
  String _autoClose(String expression) {
    final open = '('.allMatches(expression).length;
    final close = ')'.allMatches(expression).length;
    if (open <= close) return expression;
    return expression + ')' * (open - close);
  }

  void _refresh() {
    if (_expression.isEmpty || _justEvaluated) {
      _preview = null;
    } else {
      final value = _parser.tryEvaluate(_autoClose(_expression));
      // Hide the preview when it just repeats a plain typed number.
      final isPlainNumber = RegExp(r'^−?[\d.]+$').hasMatch(_expression);
      _preview = isPlainNumber ? null : value;
    }
    notifyListeners();
  }
}
