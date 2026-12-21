import 'package:flutter_modern_calculator/providers/converter_provider.dart';
import 'package:flutter_modern_calculator/services/unit_converter.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  double convert(String categoryId, double value, String fromId, String toId) {
    final category = UnitConverter.categoryById(categoryId);
    return UnitConverter.convert(
      value,
      category.unitById(fromId),
      category.unitById(toId),
    );
  }

  group('UnitConverter', () {
    test('has all seven categories', () {
      expect(
        UnitConverter.categories.map((category) => category.id),
        containsAll([
          'length',
          'mass',
          'temperature',
          'area',
          'volume',
          'speed',
          'data',
        ]),
      );
    });

    test('length conversions', () {
      expect(convert('length', 1, 'km', 'm'), 1000);
      expect(convert('length', 100, 'cm', 'm'), 1);
      expect(convert('length', 1, 'mi', 'km'), closeTo(1.609344, 1e-9));
      expect(convert('length', 12, 'in', 'ft'), closeTo(1, 1e-12));
    });

    test('mass conversions', () {
      expect(convert('mass', 1, 'kg', 'g'), 1000);
      expect(convert('mass', 1, 'lb', 'kg'), closeTo(0.45359237, 1e-12));
      expect(convert('mass', 16, 'oz', 'lb'), closeTo(1, 1e-12));
    });

    test('temperature conversions use offsets', () {
      expect(convert('temperature', 0, 'c', 'f'), 32);
      expect(convert('temperature', 100, 'c', 'f'), 212);
      expect(convert('temperature', 32, 'f', 'c'), 0);
      expect(convert('temperature', 0, 'c', 'k'), 273.15);
      expect(convert('temperature', -40, 'c', 'f'), -40);
    });

    test('area, volume, speed, data', () {
      expect(convert('area', 1, 'ha', 'm2'), 10000);
      expect(convert('volume', 1, 'l', 'ml'), 1000);
      expect(convert('speed', 36, 'kmh', 'ms'), closeTo(10, 1e-12));
      expect(convert('data', 1, 'gb', 'mb'), 1000);
      expect(convert('data', 1, 'gib', 'mib'), 1024);
    });

    test('same unit is identity and round-trips hold', () {
      expect(convert('length', 42, 'm', 'm'), 42);
      final there = convert('mass', 7.5, 'kg', 'lb');
      expect(convert('mass', there, 'lb', 'kg'), closeTo(7.5, 1e-12));
    });
  });

  group('ConverterProvider', () {
    test('defaults to 1 m = 100 cm', () {
      final provider = ConverterProvider();
      expect(provider.category.id, 'length');
      expect(provider.result, 100);
      expect(provider.summary, '1 m = 100 cm');
    });

    test('swap exchanges from and to', () {
      final provider = ConverterProvider();
      provider.swap();
      expect(provider.from.id, 'cm');
      expect(provider.to.id, 'm');
      expect(provider.result, 0.01);
    });

    test('changing category resets units and invalid input is null', () {
      final provider = ConverterProvider();
      provider.setCategory(UnitConverter.categoryById('temperature'));
      expect(provider.from.id, 'c');
      expect(provider.to.id, 'f');
      provider.setInput('abc');
      expect(provider.result, isNull);
      provider.setInput('100');
      expect(provider.result, 212);
    });
  });
}
