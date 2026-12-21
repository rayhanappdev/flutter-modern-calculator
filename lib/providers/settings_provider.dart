import 'package:material_ui/material_ui.dart';

import '../models/app_settings.dart';
import '../services/storage_service.dart';

/// App settings, persisted to `settings.json` via [StorageService].
class SettingsProvider extends ChangeNotifier {
  SettingsProvider(this._storage);

  final StorageService _storage;

  static const String _fileName = 'settings.json';

  AppSettings _settings = const AppSettings();

  AppSettings get settings => _settings;
  ThemeMode get themeMode => _settings.themeMode;
  bool get hapticsEnabled => _settings.hapticsEnabled;
  int get decimalPlaces => _settings.decimalPlaces;

  Future<void> load() async {
    final decoded = await _storage.readJson(_fileName);
    if (decoded is Map<String, dynamic>) {
      _settings = AppSettings.fromJson(decoded);
      notifyListeners();
    }
  }

  Future<void> _update(AppSettings next) async {
    _settings = next;
    notifyListeners();
    await _storage.writeJson(_fileName, next.toJson());
  }

  Future<void> setThemeMode(ThemeMode mode) =>
      _update(_settings.copyWith(themeMode: mode));

  Future<void> setHapticsEnabled(bool enabled) =>
      _update(_settings.copyWith(hapticsEnabled: enabled));

  Future<void> setDecimalPlaces(int places) =>
      _update(_settings.copyWith(decimalPlaces: places));

  Future<void> setScientificByDefault(bool value) =>
      _update(_settings.copyWith(scientificByDefault: value));
}
