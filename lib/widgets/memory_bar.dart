import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../providers/calculator_provider.dart';
import '../providers/settings_provider.dart';

/// Memory keys row: MC, MR, M+, M−. MC/MR dim when memory is empty.
class MemoryBar extends StatelessWidget {
  const MemoryBar({super.key});

  @override
  Widget build(BuildContext context) {
    final calculator = context.watch<CalculatorProvider>();
    final scheme = Theme.of(context).colorScheme;

    void press(VoidCallback action) {
      if (context.read<SettingsProvider>().hapticsEnabled) {
        HapticFeedback.selectionClick();
      }
      action();
    }

    Widget memoryKey(String label, VoidCallback? onPressed) {
      return Expanded(
        child: TextButton(
          onPressed: onPressed == null ? null : () => press(onPressed),
          style: TextButton.styleFrom(
            foregroundColor: scheme.primary,
            padding: const EdgeInsets.symmetric(vertical: 6),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            textStyle: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
            ),
          ),
          child: Text(label),
        ),
      );
    }

    return Row(
      children: [
        memoryKey('MC', calculator.hasMemory ? calculator.memoryClear : null),
        memoryKey('MR', calculator.hasMemory ? calculator.memoryRecall : null),
        memoryKey('M+', calculator.memoryAdd),
        memoryKey('M−', calculator.memorySubtract),
      ],
    );
  }
}
