import 'package:intl/intl.dart' hide NumberFormat;
import 'package:material_ui/material_ui.dart';

import '../models/history_entry.dart';
import '../utils/number_format.dart';

/// One row in the history list. Tap reuses the result; the trailing
/// button deletes the entry. Wrap in a Dismissible for swipe-to-delete.
class HistoryTile extends StatelessWidget {
  const HistoryTile({
    super.key,
    required this.entry,
    required this.decimalPlaces,
    required this.onTap,
    required this.onDelete,
  });

  final HistoryEntry entry;
  final int decimalPlaces;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final time = DateFormat('d MMM, h:mm a').format(entry.createdAt);

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
      child: ListTile(
        onTap: onTap,
        contentPadding: const EdgeInsets.fromLTRB(18, 6, 6, 6),
        title: Text(
          NumberFormat.formatExpression(entry.expression),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(fontSize: 15, color: scheme.onSurfaceVariant),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 2),
          child: Text(
            '= ${NumberFormat.formatResult(entry.result, decimalPlaces: decimalPlaces)}',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 21,
              fontWeight: FontWeight.w700,
              color: scheme.onSurface,
            ),
          ),
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              time,
              style: TextStyle(fontSize: 11, color: scheme.onSurfaceVariant),
            ),
            IconButton(
              icon: const Icon(Icons.delete_outline, size: 20),
              tooltip: 'Delete',
              onPressed: onDelete,
            ),
          ],
        ),
      ),
    );
  }
}
