import 'package:material_ui/material_ui.dart';

import '../utils/number_format.dart';

/// Discount calculator card shown under the unit converter:
/// price + discount % → final price and amount saved. Pure math,
/// no fake currency rates.
class PercentageTool extends StatefulWidget {
  const PercentageTool({super.key});

  @override
  State<PercentageTool> createState() => _PercentageToolState();
}

class _PercentageToolState extends State<PercentageTool> {
  final _priceController = TextEditingController();
  final _discountController = TextEditingController();

  @override
  void dispose() {
    _priceController.dispose();
    _discountController.dispose();
    super.dispose();
  }

  double? get _price => double.tryParse(_priceController.text);
  double? get _discount => double.tryParse(_discountController.text);

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final price = _price;
    final discount = _discount;
    final saved = (price != null && discount != null)
        ? price * discount / 100
        : null;
    final finalPrice = (price != null && saved != null) ? price - saved : null;

    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.percent, color: scheme.primary),
                const SizedBox(width: 8),
                const Text(
                  'Discount calculator',
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _priceController,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: const InputDecoration(
                      labelText: 'Price (৳)',
                      hintText: 'e.g. 1250',
                    ),
                    onChanged: (_) => setState(() {}),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextField(
                    controller: _discountController,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: const InputDecoration(
                      labelText: 'Discount %',
                      hintText: 'e.g. 20',
                    ),
                    onChanged: (_) => setState(() {}),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            if (finalPrice != null && saved != null)
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _ResultBlock(
                    label: 'You pay',
                    value:
                        '৳ ${NumberFormat.formatResult(finalPrice, decimalPlaces: 2)}',
                    highlight: true,
                  ),
                  _ResultBlock(
                    label: 'You save',
                    value:
                        '৳ ${NumberFormat.formatResult(saved, decimalPlaces: 2)}',
                    highlight: false,
                  ),
                ],
              )
            else
              Text(
                'Enter a price and a discount to see the final amount.',
                style: TextStyle(color: scheme.onSurfaceVariant),
              ),
          ],
        ),
      ),
    );
  }
}

class _ResultBlock extends StatelessWidget {
  const _ResultBlock({
    required this.label,
    required this.value,
    required this.highlight,
  });

  final String label;
  final String value;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(fontSize: 12, color: scheme.onSurfaceVariant),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w800,
            color: highlight ? scheme.primary : scheme.onSurface,
          ),
        ),
      ],
    );
  }
}
