import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../providers/calculator_provider.dart';
import '../providers/settings_provider.dart';
import '../utils/number_format.dart';

/// The calculator display: typed expression (auto-shrinking, with
/// thousands separators), live preview or error below it, plus small
/// DEG/RAD and memory indicators.
class DisplayPanel extends StatelessWidget {
  const DisplayPanel({super.key});

  @override
  Widget build(BuildContext context) {
    final calculator = context.watch<CalculatorProvider>();
    final decimalPlaces = context.watch<SettingsProvider>().decimalPlaces;
    final scheme = Theme.of(context).colorScheme;

    final expression = calculator.expression;
    final displayExpression = expression.isEmpty
        ? '0'
        : NumberFormat.formatExpression(expression);

    final String secondary;
    final Color secondaryColor;
    if (calculator.error != null) {
      secondary = calculator.error!;
      secondaryColor = scheme.error;
    } else if (calculator.preview != null) {
      secondary =
          '= ${NumberFormat.formatResult(calculator.preview!, decimalPlaces: decimalPlaces)}';
      secondaryColor = scheme.primary;
    } else {
      secondary = '';
      secondaryColor = scheme.onSurfaceVariant;
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 10),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Row(
            children: [
              _Indicator(
                label: calculator.isDegrees ? 'DEG' : 'RAD',
                visible: calculator.scientific,
              ),
              const SizedBox(width: 6),
              _Indicator(label: 'M', visible: calculator.hasMemory),
              const Spacer(),
              if (calculator.hasMemory)
                Text(
                  'M = ${NumberFormat.formatResult(calculator.memoryValue!, decimalPlaces: decimalPlaces)}',
                  style: TextStyle(
                    fontSize: 12,
                    color: scheme.onSurfaceVariant,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 6),
          SizedBox(
            height: 64,
            child: Align(
              alignment: Alignment.centerRight,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerRight,
                child: Text(
                  displayExpression,
                  maxLines: 1,
                  style: TextStyle(
                    fontSize: 52,
                    fontWeight: FontWeight.w600,
                    letterSpacing: -0.5,
                    color: expression.isEmpty
                        ? scheme.onSurfaceVariant
                        : scheme.onSurface,
                  ),
                ),
              ),
            ),
          ),
          SizedBox(
            height: 30,
            child: Align(
              alignment: Alignment.centerRight,
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 160),
                child: Text(
                  secondary,
                  key: ValueKey(secondary),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                    color: secondaryColor,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Indicator extends StatelessWidget {
  const _Indicator({required this.label, required this.visible});

  final String label;
  final bool visible;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return AnimatedOpacity(
      opacity: visible ? 1 : 0,
      duration: const Duration(milliseconds: 160),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(
          color: scheme.primaryContainer,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w800,
            letterSpacing: 0.6,
            color: scheme.onPrimaryContainer,
          ),
        ),
      ),
    );
  }
}
