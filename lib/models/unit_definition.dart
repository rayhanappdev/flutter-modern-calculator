/// A single unit inside a [UnitCategory].
///
/// Conversion goes through the category base unit:
/// `base = (value + offset) * factor` and back with
/// `value = base / factor - offset`. The [offset] is only non-zero for
/// temperature (°F and K), everything else is a plain ratio.
class UnitDefinition {
  const UnitDefinition({
    required this.id,
    required this.name,
    required this.symbol,
    required this.factor,
    this.offset = 0,
  });

  final String id;
  final String name;
  final String symbol;

  /// Multiplier from this unit to the category base unit.
  final double factor;

  /// Added before scaling (temperature only).
  final double offset;

  double toBase(double value) => (value + offset) * factor;

  double fromBase(double base) => base / factor - offset;

  @override
  bool operator ==(Object other) => other is UnitDefinition && other.id == id;

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() => '$name ($symbol)';
}

/// A group of convertible units, e.g. Length or Mass.
class UnitCategory {
  const UnitCategory({
    required this.id,
    required this.name,
    required this.units,
  });

  final String id;
  final String name;
  final List<UnitDefinition> units;

  UnitDefinition unitById(String unitId) =>
      units.firstWhere((unit) => unit.id == unitId, orElse: () => units.first);
}
