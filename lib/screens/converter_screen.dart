import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/unit_definition.dart';
import '../providers/converter_provider.dart';
import '../providers/settings_provider.dart';
import '../services/unit_converter.dart';
import '../utils/number_format.dart';
import '../widgets/percentage_tool.dart';

/// Unit converter tab: length, mass, temperature, area, volume,
/// speed and data, plus a discount calculator card.
class ConverterScreen extends StatefulWidget {
  const ConverterScreen({super.key});

  @override
  State<ConverterScreen> createState() => _ConverterScreenState();
}

class _ConverterScreenState extends State<ConverterScreen> {
  final _inputController = TextEditingController(text: '1');

  @override
  void dispose() {
    _inputController.dispose();
    super.dispose();
  }

  IconData _categoryIcon(String id) => switch (id) {
    'length' => Icons.straighten,
    'mass' => Icons.scale_outlined,
    'temperature' => Icons.thermostat_outlined,
    'area' => Icons.crop_square,
    'volume' => Icons.water_drop_outlined,
    'speed' => Icons.speed,
    'data' => Icons.storage_outlined,
    _ => Icons.swap_horiz,
  };

  @override
  Widget build(BuildContext context) {
    final converter = context.watch<ConverterProvider>();
    final decimalPlaces = context.watch<SettingsProvider>().decimalPlaces;
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Converter')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          SizedBox(
            height: 44,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: UnitConverter.categories.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final category = UnitConverter.categories[index];
                return ChoiceChip(
                  avatar: Icon(_categoryIcon(category.id), size: 18),
                  label: Text(category.name),
                  selected: converter.category.id == category.id,
                  onSelected: (_) => converter.setCategory(category),
                );
              },
            ),
          ),
          const SizedBox(height: 18),
          Card(
            margin: EdgeInsets.zero,
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                children: [
                  _UnitRow(
                    label: 'From',
                    units: converter.category.units,
                    selected: converter.from,
                    onChanged: converter.setFrom,
                    child: TextField(
                      controller: _inputController,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                        signed: true,
                      ),
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w700,
                      ),
                      decoration: const InputDecoration(
                        hintText: '0',
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 14,
                        ),
                      ),
                      onChanged: converter.setInput,
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    child: IconButton.filledTonal(
                      tooltip: 'Swap units',
                      icon: const Icon(Icons.swap_vert),
                      onPressed: converter.swap,
                    ),
                  ),
                  _UnitRow(
                    label: 'To',
                    units: converter.category.units,
                    selected: converter.to,
                    onChanged: converter.setTo,
                    child: Container(
                      alignment: Alignment.centerLeft,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 18,
                      ),
                      decoration: BoxDecoration(
                        color: scheme.primaryContainer,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(
                          converter.result == null
                              ? '—'
                              : NumberFormat.formatResult(
                                  converter.result!,
                                  decimalPlaces: decimalPlaces,
                                ),
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.w800,
                            color: scheme.onPrimaryContainer,
                          ),
                        ),
                      ),
                    ),
                  ),
                  if (converter.summary != null) ...[
                    const SizedBox(height: 14),
                    Text(
                      converter.summary!,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 18),
          const PercentageTool(),
        ],
      ),
    );
  }
}

/// Label + unit dropdown + value widget, used for both From and To.
class _UnitRow extends StatelessWidget {
  const _UnitRow({
    required this.label,
    required this.units,
    required this.selected,
    required this.onChanged,
    required this.child,
  });

  final String label;
  final List<UnitDefinition> units;
  final UnitDefinition selected;
  final ValueChanged<UnitDefinition> onChanged;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.8,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 6),
        Row(
          children: [
            Expanded(flex: 3, child: child),
            const SizedBox(width: 12),
            Expanded(
              flex: 2,
              child: DropdownButtonFormField<UnitDefinition>(
                initialValue: selected,
                isExpanded: true,
                decoration: const InputDecoration(
                  contentPadding: EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 14,
                  ),
                ),
                items: [
                  for (final unit in units)
                    DropdownMenuItem(
                      value: unit,
                      child: Text(
                        '${unit.name} (${unit.symbol})',
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                ],
                onChanged: (unit) {
                  if (unit != null) onChanged(unit);
                },
              ),
            ),
          ],
        ),
      ],
    );
  }
}
