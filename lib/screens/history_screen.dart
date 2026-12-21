import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../providers/calculator_provider.dart';
import '../providers/history_provider.dart';
import '../providers/settings_provider.dart';
import '../widgets/empty_state.dart';
import '../widgets/history_tile.dart';

/// History tab: past calculations, newest first. Tap an entry to
/// reuse its result in the calculator; swipe or tap delete to remove.
class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key, required this.onReuseResult});

  /// Called after a result is loaded into the calculator, so the
  /// shell can switch back to the calculator tab.
  final VoidCallback onReuseResult;

  @override
  Widget build(BuildContext context) {
    final history = context.watch<HistoryProvider>();
    final decimalPlaces = context.watch<SettingsProvider>().decimalPlaces;
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('History'),
        actions: [
          if (!history.isEmpty)
            IconButton(
              tooltip: 'Clear all history',
              icon: const Icon(Icons.delete_sweep_outlined),
              onPressed: () => _confirmClearAll(context),
            ),
        ],
      ),
      body: history.isEmpty
          ? const EmptyState(
              icon: Icons.history,
              title: 'No calculations yet',
              message: 'Your finished calculations will appear here.\nTap one anytime to reuse its result.',
            )
          : ListView.builder(
              padding: const EdgeInsets.symmetric(vertical: 8),
              itemCount: history.entries.length,
              itemBuilder: (context, index) {
                final entry = history.entries[index];
                return Dismissible(
                  key: ValueKey(entry.id),
                  direction: DismissDirection.endToStart,
                  background: Container(
                    margin: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 5,
                    ),
                    padding: const EdgeInsets.only(right: 22),
                    alignment: Alignment.centerRight,
                    decoration: BoxDecoration(
                      color: scheme.errorContainer,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Icon(
                      Icons.delete_outline,
                      color: scheme.onErrorContainer,
                    ),
                  ),
                  onDismissed: (_) => history.remove(entry.id),
                  child: HistoryTile(
                    entry: entry,
                    decimalPlaces: decimalPlaces,
                    onTap: () {
                      context.read<CalculatorProvider>().loadValue(
                        entry.result,
                      );
                      onReuseResult();
                    },
                    onDelete: () => history.remove(entry.id),
                  ),
                );
              },
            ),
    );
  }

  Future<void> _confirmClearAll(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Clear history?'),
        content: const Text('All saved calculations will be removed.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Clear all'),
          ),
        ],
      ),
    );
    if (confirmed == true && context.mounted) {
      await context.read<HistoryProvider>().clearAll();
    }
  }
}
