import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../providers/calculator_provider.dart';
import '../utils/constants.dart';
import '../widgets/display_panel.dart';
import '../widgets/keypad.dart';
import '../widgets/memory_bar.dart';
import '../widgets/scientific_pad.dart';

/// Main calculator tab: display, memory keys, optional scientific
/// pad and the standard keypad.
class CalculatorScreen extends StatelessWidget {
  const CalculatorScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final scientific = context.watch<CalculatorProvider>().scientific;

    return Scaffold(
      appBar: AppBar(
        title: const Text(AppConstants.appName),
        actions: [
          IconButton(
            tooltip: scientific ? 'Hide scientific pad' : 'Scientific mode',
            icon: Icon(scientific ? Icons.functions : Icons.science_outlined),
            onPressed: () =>
                context.read<CalculatorProvider>().toggleScientific(),
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 4, 14, 12),
          child: Column(
            children: [
              const DisplayPanel(),
              const MemoryBar(),
              AnimatedSize(
                duration: const Duration(milliseconds: 240),
                curve: Curves.easeInOut,
                alignment: Alignment.topCenter,
                child: scientific
                    ? const ScientificPad()
                    : const SizedBox(width: double.infinity),
              ),
              const SizedBox(height: 4),
              const Expanded(child: Keypad()),
            ],
          ),
        ),
      ),
    );
  }
}
