import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'app.dart';
import 'providers/calculator_provider.dart';
import 'providers/converter_provider.dart';
import 'providers/history_provider.dart';
import 'providers/settings_provider.dart';
import 'services/history_repository.dart';
import 'services/storage_service.dart';

/// Hisab BD — modern calculator by Md Rabbi Rayhan.
///
/// History and settings are stored as JSON files in the app documents
/// directory (see [StorageService]), so the app works fully offline.
void main() {
  WidgetsFlutterBinding.ensureInitialized();
  final storage = StorageService();
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => SettingsProvider(storage)..load(),
        ),
        ChangeNotifierProvider(
          create: (_) => HistoryProvider(HistoryRepository(storage))..load(),
        ),
        ChangeNotifierProvider(create: (_) => CalculatorProvider()),
        ChangeNotifierProvider(create: (_) => ConverterProvider()),
      ],
      child: const HisabBdApp(),
    ),
  );
}
