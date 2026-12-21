import 'dart:io';

import 'package:flutter_modern_calculator/models/app_settings.dart';
import 'package:flutter_modern_calculator/models/history_entry.dart';
import 'package:flutter_modern_calculator/providers/history_provider.dart';
import 'package:flutter_modern_calculator/services/history_repository.dart';
import 'package:flutter_modern_calculator/services/storage_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

HistoryEntry entry(String id, String expression, double result) {
  return HistoryEntry(
    id: id,
    expression: expression,
    result: result,
    createdAt: DateTime(2026, 12, 21, 10, 30),
  );
}

void main() {
  group('HistoryEntry', () {
    test('JSON round-trip', () {
      final original = entry('1', '2+3×4', 14);
      final restored = HistoryEntry.fromJson(original.toJson());
      expect(restored, original);
    });
  });

  group('AppSettings', () {
    test('JSON round-trip and defaults', () {
      const settings = AppSettings(
        themeMode: ThemeMode.dark,
        hapticsEnabled: false,
        decimalPlaces: 4,
        scientificByDefault: true,
      );
      expect(AppSettings.fromJson(settings.toJson()), settings);
      expect(AppSettings.fromJson(const {}), const AppSettings());
    });
  });

  group('HistoryProvider with JSON file storage', () {
    late Directory tempDir;
    late HistoryProvider provider;

    setUp(() async {
      tempDir = await Directory.systemTemp.createTemp('hisab_bd_test');
      provider = HistoryProvider(
        HistoryRepository(StorageService(directory: tempDir)),
      );
      await provider.load();
    });

    tearDown(() async {
      await tempDir.delete(recursive: true);
    });

    test('starts empty on first launch', () {
      expect(provider.isLoaded, isTrue);
      expect(provider.isEmpty, isTrue);
    });

    test('add keeps newest first and persists to disk', () async {
      await provider.add(entry('1', '1+1', 2));
      await provider.add(entry('2', '2+2', 4));
      expect(provider.entries.map((e) => e.id), ['2', '1']);

      final reloaded = HistoryProvider(
        HistoryRepository(StorageService(directory: tempDir)),
      );
      await reloaded.load();
      expect(reloaded.entries.length, 2);
      expect(reloaded.entries.first.expression, '2+2');
      expect(reloaded.entries.first.result, 4);
    });

    test('remove and clearAll persist', () async {
      await provider.add(entry('1', '1+1', 2));
      await provider.add(entry('2', '2+2', 4));
      await provider.remove('1');
      expect(provider.entries.map((e) => e.id), ['2']);

      await provider.clearAll();
      expect(provider.isEmpty, isTrue);

      final reloaded = HistoryProvider(
        HistoryRepository(StorageService(directory: tempDir)),
      );
      await reloaded.load();
      expect(reloaded.isEmpty, isTrue);
    });
  });
}
