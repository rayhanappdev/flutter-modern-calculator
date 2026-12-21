import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/calc_key.dart';
import '../providers/calculator_provider.dart';
import '../providers/history_provider.dart';
import 'calc_button.dart';

/// The standard 5-column keypad:
/// ```
/// AC  (   )   %   ÷
/// 7   8   9   ⌫   ×
/// 4   5   6   +/− −
/// 1   2   3   .   +
/// 0       =  (wide)
/// ```
class Keypad extends StatelessWidget {
  const Keypad({super.key});

  @override
  Widget build(BuildContext context) {
    final calculator = context.read<CalculatorProvider>();

    void onEquals() {
      final entry = calculator.equals();
      if (entry != null) {
        context.read<HistoryProvider>().add(entry);
      }
    }

    CalcKey key(
      String label,
      CalcKeyKind kind, {
      int flex = 1,
      String? semantics,
    }) => CalcKey(
      label: label,
      kind: kind,
      flex: flex,
      semanticsLabel: semantics,
    );

    final rows = <List<(CalcKey, VoidCallback)>>[
      [
        (
          key('AC', CalcKeyKind.action, semantics: 'All clear'),
          calculator.clear,
        ),
        (key('(', CalcKeyKind.action), calculator.inputOpenParen),
        (key(')', CalcKeyKind.action), calculator.inputCloseParen),
        (
          key('%', CalcKeyKind.action, semantics: 'Percent'),
          () => calculator.inputPostfix('%'),
        ),
        (
          key('÷', CalcKeyKind.operator, semantics: 'Divide'),
          () => calculator.inputOperator('÷'),
        ),
      ],
      [
        (key('7', CalcKeyKind.number), () => calculator.inputDigit('7')),
        (key('8', CalcKeyKind.number), () => calculator.inputDigit('8')),
        (key('9', CalcKeyKind.number), () => calculator.inputDigit('9')),
        (
          key('⌫', CalcKeyKind.action, semantics: 'Backspace'),
          calculator.backspace,
        ),
        (
          key('×', CalcKeyKind.operator, semantics: 'Multiply'),
          () => calculator.inputOperator('×'),
        ),
      ],
      [
        (key('4', CalcKeyKind.number), () => calculator.inputDigit('4')),
        (key('5', CalcKeyKind.number), () => calculator.inputDigit('5')),
        (key('6', CalcKeyKind.number), () => calculator.inputDigit('6')),
        (
          key('+/−', CalcKeyKind.action, semantics: 'Toggle sign'),
          calculator.toggleSign,
        ),
        (
          key('−', CalcKeyKind.operator, semantics: 'Minus'),
          () => calculator.inputOperator('−'),
        ),
      ],
      [
        (key('1', CalcKeyKind.number), () => calculator.inputDigit('1')),
        (key('2', CalcKeyKind.number), () => calculator.inputDigit('2')),
        (key('3', CalcKeyKind.number), () => calculator.inputDigit('3')),
        (
          key('.', CalcKeyKind.number, semantics: 'Decimal point'),
          calculator.inputDecimal,
        ),
        (
          key('+', CalcKeyKind.operator, semantics: 'Plus'),
          () => calculator.inputOperator('+'),
        ),
      ],
      [
        (
          key('0', CalcKeyKind.number, flex: 3),
          () => calculator.inputDigit('0'),
        ),
        (key('=', CalcKeyKind.equals, flex: 2, semantics: 'Equals'), onEquals),
      ],
    ];

    return Column(
      children: [
        for (final row in rows)
          Expanded(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final (calcKey, onPressed) in row)
                  Expanded(
                    flex: calcKey.flex,
                    child: CalcButton(calcKey: calcKey, onPressed: onPressed),
                  ),
              ],
            ),
          ),
      ],
    );
  }
}
