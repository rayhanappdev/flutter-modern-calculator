import 'dart:io';

import 'package:flutter_modern_calculator/app.dart';
import 'package:flutter_modern_calculator/providers/calculator_provider.dart';
import 'package:flutter_modern_calculator/providers/converter_provider.dart';
import 'package:flutter_modern_calculator/providers/history_provider.dart';
import 'package:flutter_modern_calculator/providers/settings_provider.dart';
import 'package:flutter_modern_calculator/services/history_repository.dart';
import 'package:flutter_modern_calculator/services/storage_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

void main() {
  late Directory tempDir;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('hisab_bd_widget_test');
  });

  tearDown(() async {
    await tempDir.delete(recursive: true);
  });

  Future<void> pumpApp(WidgetTester tester) async {
    final storage = StorageService(directory: tempDir);
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => SettingsProvider(storage)),
          ChangeNotifierProvider(
            create: (_) => HistoryProvider(HistoryRepository(storage)),
          ),
          ChangeNotifierProvider(create: (_) => CalculatorProvider()),
          ChangeNotifierProvider(create: (_) => ConverterProvider()),
        ],
        child: const HisabBdApp(),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('calculator keypad computes 7 + 8 = 15', (tester) async {
    await pumpApp(tester);
    expect(find.text('Hisab BD'), findsOneWidget);

    await tester.tap(find.text('7'));
    await tester.tap(find.text('+'));
    await tester.tap(find.text('8'));
    await tester.pump();
    expect(find.text('7+8'), findsOneWidget);
    expect(find.text('= 15'), findsOneWidget);

    await tester.tap(find.text('='));
    await tester.pumpAndSettle();
    expect(find.text('15'), findsWidgets);
  });

  testWidgets('scientific toggle reveals function keys', (tester) async {
    await pumpApp(tester);
    expect(find.text('sin'), findsNothing);

    await tester.tap(find.byIcon(Icons.science_outlined));
    await tester.pumpAndSettle();
    expect(find.text('sin'), findsOneWidget);
    expect(find.text('DEG'), findsWidgets);
  });

  testWidgets('bottom navigation switches tabs', (tester) async {
    await pumpApp(tester);

    await tester.tap(find.text('Converter'));
    await tester.pumpAndSettle();
    expect(find.text('Discount calculator'), findsOneWidget);

    await tester.tap(find.text('History'));
    await tester.pumpAndSettle();
    expect(find.text('No calculations yet'), findsOneWidget);

    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();
    expect(find.text('Haptic feedback'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Md Rabbi Rayhan'), 200);
    expect(find.text('Md Rabbi Rayhan'), findsOneWidget);
  });
}
