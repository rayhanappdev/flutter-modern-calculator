import '../models/unit_definition.dart';

/// Static catalogue of convertible units plus the conversion math.
///
/// Every category converts through a base unit (metre, kilogram,
/// degree Celsius, …), so adding a unit is a one-line change.
abstract final class UnitConverter {
  static const List<UnitCategory> categories = [
    UnitCategory(
      id: 'length',
      name: 'Length',
      units: [
        UnitDefinition(
          id: 'mm',
          name: 'Millimetre',
          symbol: 'mm',
          factor: 0.001,
        ),
        UnitDefinition(
          id: 'cm',
          name: 'Centimetre',
          symbol: 'cm',
          factor: 0.01,
        ),
        UnitDefinition(id: 'm', name: 'Metre', symbol: 'm', factor: 1),
        UnitDefinition(id: 'km', name: 'Kilometre', symbol: 'km', factor: 1000),
        UnitDefinition(id: 'in', name: 'Inch', symbol: 'in', factor: 0.0254),
        UnitDefinition(id: 'ft', name: 'Foot', symbol: 'ft', factor: 0.3048),
        UnitDefinition(id: 'yd', name: 'Yard', symbol: 'yd', factor: 0.9144),
        UnitDefinition(id: 'mi', name: 'Mile', symbol: 'mi', factor: 1609.344),
      ],
    ),
    UnitCategory(
      id: 'mass',
      name: 'Mass',
      units: [
        UnitDefinition(
          id: 'mg',
          name: 'Milligram',
          symbol: 'mg',
          factor: 0.000001,
        ),
        UnitDefinition(id: 'g', name: 'Gram', symbol: 'g', factor: 0.001),
        UnitDefinition(id: 'kg', name: 'Kilogram', symbol: 'kg', factor: 1),
        UnitDefinition(id: 't', name: 'Tonne', symbol: 't', factor: 1000),
        UnitDefinition(
          id: 'oz',
          name: 'Ounce',
          symbol: 'oz',
          factor: 0.028349523125,
        ),
        UnitDefinition(
          id: 'lb',
          name: 'Pound',
          symbol: 'lb',
          factor: 0.45359237,
        ),
      ],
    ),
    UnitCategory(
      id: 'temperature',
      name: 'Temperature',
      units: [
        UnitDefinition(id: 'c', name: 'Celsius', symbol: '°C', factor: 1),
        UnitDefinition(
          id: 'f',
          name: 'Fahrenheit',
          symbol: '°F',
          factor: 5 / 9,
          offset: -32,
        ),
        UnitDefinition(
          id: 'k',
          name: 'Kelvin',
          symbol: 'K',
          factor: 1,
          offset: -273.15,
        ),
      ],
    ),
    UnitCategory(
      id: 'area',
      name: 'Area',
      units: [
        UnitDefinition(
          id: 'cm2',
          name: 'Square centimetre',
          symbol: 'cm²',
          factor: 0.0001,
        ),
        UnitDefinition(id: 'm2', name: 'Square metre', symbol: 'm²', factor: 1),
        UnitDefinition(
          id: 'km2',
          name: 'Square kilometre',
          symbol: 'km²',
          factor: 1000000,
        ),
        UnitDefinition(id: 'ha', name: 'Hectare', symbol: 'ha', factor: 10000),
        UnitDefinition(
          id: 'acre',
          name: 'Acre',
          symbol: 'ac',
          factor: 4046.8564224,
        ),
        UnitDefinition(
          id: 'ft2',
          name: 'Square foot',
          symbol: 'ft²',
          factor: 0.09290304,
        ),
      ],
    ),
    UnitCategory(
      id: 'volume',
      name: 'Volume',
      units: [
        UnitDefinition(
          id: 'ml',
          name: 'Millilitre',
          symbol: 'mL',
          factor: 0.001,
        ),
        UnitDefinition(id: 'l', name: 'Litre', symbol: 'L', factor: 1),
        UnitDefinition(
          id: 'm3',
          name: 'Cubic metre',
          symbol: 'm³',
          factor: 1000,
        ),
        UnitDefinition(
          id: 'tsp',
          name: 'Teaspoon',
          symbol: 'tsp',
          factor: 0.00492892159375,
        ),
        UnitDefinition(
          id: 'tbsp',
          name: 'Tablespoon',
          symbol: 'tbsp',
          factor: 0.01478676478125,
        ),
        UnitDefinition(
          id: 'cup',
          name: 'Cup',
          symbol: 'cup',
          factor: 0.2365882365,
        ),
        UnitDefinition(
          id: 'gal',
          name: 'US gallon',
          symbol: 'gal',
          factor: 3.785411784,
        ),
      ],
    ),
    UnitCategory(
      id: 'speed',
      name: 'Speed',
      units: [
        UnitDefinition(
          id: 'ms',
          name: 'Metre per second',
          symbol: 'm/s',
          factor: 1,
        ),
        UnitDefinition(
          id: 'kmh',
          name: 'Kilometre per hour',
          symbol: 'km/h',
          factor: 1 / 3.6,
        ),
        UnitDefinition(
          id: 'mph',
          name: 'Mile per hour',
          symbol: 'mph',
          factor: 0.44704,
        ),
        UnitDefinition(
          id: 'kn',
          name: 'Knot',
          symbol: 'kn',
          factor: 0.5144444444444445,
        ),
        UnitDefinition(
          id: 'fts',
          name: 'Foot per second',
          symbol: 'ft/s',
          factor: 0.3048,
        ),
      ],
    ),
    UnitCategory(
      id: 'data',
      name: 'Data',
      units: [
        UnitDefinition(id: 'b', name: 'Byte', symbol: 'B', factor: 1),
        UnitDefinition(id: 'kb', name: 'Kilobyte', symbol: 'KB', factor: 1000),
        UnitDefinition(
          id: 'mb',
          name: 'Megabyte',
          symbol: 'MB',
          factor: 1000000,
        ),
        UnitDefinition(
          id: 'gb',
          name: 'Gigabyte',
          symbol: 'GB',
          factor: 1000000000,
        ),
        UnitDefinition(
          id: 'tb',
          name: 'Terabyte',
          symbol: 'TB',
          factor: 1000000000000,
        ),
        UnitDefinition(
          id: 'kib',
          name: 'Kibibyte',
          symbol: 'KiB',
          factor: 1024,
        ),
        UnitDefinition(
          id: 'mib',
          name: 'Mebibyte',
          symbol: 'MiB',
          factor: 1048576,
        ),
        UnitDefinition(
          id: 'gib',
          name: 'Gibibyte',
          symbol: 'GiB',
          factor: 1073741824,
        ),
      ],
    ),
  ];

  static UnitCategory categoryById(String id) => categories.firstWhere(
    (category) => category.id == id,
    orElse: () => categories.first,
  );

  /// Converts [value] from [from] to [to] (both from the same category).
  static double convert(double value, UnitDefinition from, UnitDefinition to) {
    if (from.id == to.id) return value;
    return to.fromBase(from.toBase(value));
  }
}
