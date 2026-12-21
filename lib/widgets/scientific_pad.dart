import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/calc_key.dart';
import '../providers/calculator_provider.dart';
import 'calc_button.dart';

/// Scientific function pad shown above the standard keypad:
/// sin/cos/tan, ln/log, √, x², x^y, π, e, factorial, 1/x, |x|,
/// DEG/RAD toggle and Ans.
class ScientificPad extends StatelessWidget {
  const ScientificPad({super.key});

  @override
  Widget build(BuildContext context) {
    final calculator = context.watch<CalculatorProvider>();

    CalcKey key(String label, {String? semantics}) => CalcKey(
      label: label,
      kind: CalcKeyKind.scientific,
      semanticsLabel: semantics,
    );

    final rows = <List<(CalcKey, VoidCallback)>>[
      [
        (key('sin'), () => calculator.inputFunction('sin')),
        (key('cos'), () => calculator.inputFunction('cos')),
        (key('tan'), () => calculator.inputFunction('tan')),
        (key('π', semantics: 'Pi'), () => calculator.inputConstant('π')),
        (
          key('e', semantics: 'Euler number'),
          () => calculator.inputConstant('e'),
        ),
      ],
      [
        (key('ln'), () => calculator.inputFunction('ln')),
        (key('log'), () => calculator.inputFunction('log')),
        (
          key('√', semantics: 'Square root'),
          () => calculator.inputFunction('√'),
        ),
        (key('x²', semantics: 'Square'), calculator.inputSquare),
        (key('x^y', semantics: 'Power'), () => calculator.inputOperator('^')),
      ],
      [
        (
          key(
            calculator.isDegrees ? 'DEG' : 'RAD',
            semantics: 'Toggle degrees or radians',
          ),
          calculator.toggleAngleMode,
        ),
        (key('x!', semantics: 'Factorial'), () => calculator.inputPostfix('!')),
        (key('1/x', semantics: 'Reciprocal'), calculator.inputReciprocal),
        (
          key('|x|', semantics: 'Absolute value'),
          () => calculator.inputFunction('abs'),
        ),
        (key('Ans', semantics: 'Last answer'), calculator.inputAnswer),
      ],
    ];

    return Column(
      children: [
        for (final row in rows)
          SizedBox(
            height: 52,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final (calcKey, onPressed) in row)
                  Expanded(
                    child: CalcButton(
                      calcKey: calcKey,
                      onPressed: onPressed,
                      compact: true,
                    ),
                  ),
              ],
            ),
          ),
      ],
    );
  }
}
