import 'package:material_ui/material_ui.dart';

import '../models/unit_definition.dart';
import '../services/unit_converter.dart';

/// State for the unit converter tab: category, from/to units and the
/// typed input, with a live converted [result].
class ConverterProvider extends ChangeNotifier {
  ConverterProvider() {
    _category = UnitConverter.categories.first;
    _from = _category.units[2]; // metre
    _to = _category.units[1]; // centimetre
  }

  late UnitCategory _category;
  late UnitDefinition _from;
  late UnitDefinition _to;
  String _input = '1';

  UnitCategory get category => _category;
  UnitDefinition get from => _from;
  UnitDefinition get to => _to;
  String get input => _input;

  double? get inputValue => double.tryParse(_input.replaceAll(',', ''));

  /// Converted value, or `null` when the input is not a number yet.
  double? get result {
    final value = inputValue;
    if (value == null) return null;
    return UnitConverter.convert(value, _from, _to);
  }

  /// One-line summary like `1 m = 100 cm`.
  String? get summary {
    final converted = result;
    if (converted == null) return null;
    return '$_input ${_from.symbol} = ${_trim(converted)} ${_to.symbol}';
  }

  void setCategory(UnitCategory category) {
    if (category.id == _category.id) return;
    _category = category;
    _from = category.units.first;
    _to = category.units.length > 1 ? category.units[1] : category.units.first;
    notifyListeners();
  }

  void setFrom(UnitDefinition unit) {
    _from = unit;
    notifyListeners();
  }

  void setTo(UnitDefinition unit) {
    _to = unit;
    notifyListeners();
  }

  void setInput(String value) {
    _input = value;
    notifyListeners();
  }

  void swap() {
    final previousFrom = _from;
    _from = _to;
    _to = previousFrom;
    notifyListeners();
  }

  static String _trim(double value) {
    if (value == value.truncateToDouble() && value.abs() < 1e15) {
      return value.toInt().toString();
    }
    var text = value.toStringAsFixed(8);
    text = text.replaceFirst(RegExp(r'0+$'), '');
    text = text.replaceFirst(RegExp(r'\.$'), '');
    return text;
  }
}
