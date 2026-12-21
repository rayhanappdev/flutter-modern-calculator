import 'package:material_ui/material_ui.dart';

import '../utils/constants.dart';

/// User preferences, persisted as JSON on the device.
class AppSettings {
  const AppSettings({
    this.themeMode = ThemeMode.system,
    this.hapticsEnabled = true,
    this.decimalPlaces = AppConstants.defaultDecimalPlaces,
    this.scientificByDefault = false,
  });

  factory AppSettings.fromJson(Map<String, dynamic> json) {
    return AppSettings(
      themeMode: ThemeMode.values.firstWhere(
        (mode) => mode.name == json['themeMode'],
        orElse: () => ThemeMode.system,
      ),
      hapticsEnabled: json['hapticsEnabled'] as bool? ?? true,
      decimalPlaces:
          (json['decimalPlaces'] as num?)?.toInt() ??
          AppConstants.defaultDecimalPlaces,
      scientificByDefault: json['scientificByDefault'] as bool? ?? false,
    );
  }

  final ThemeMode themeMode;
  final bool hapticsEnabled;

  /// Maximum fractional digits shown for results.
  final int decimalPlaces;

  /// Open the calculator with the scientific pad already expanded.
  final bool scientificByDefault;

  AppSettings copyWith({
    ThemeMode? themeMode,
    bool? hapticsEnabled,
    int? decimalPlaces,
    bool? scientificByDefault,
  }) {
    return AppSettings(
      themeMode: themeMode ?? this.themeMode,
      hapticsEnabled: hapticsEnabled ?? this.hapticsEnabled,
      decimalPlaces: decimalPlaces ?? this.decimalPlaces,
      scientificByDefault: scientificByDefault ?? this.scientificByDefault,
    );
  }

  Map<String, dynamic> toJson() => {
    'themeMode': themeMode.name,
    'hapticsEnabled': hapticsEnabled,
    'decimalPlaces': decimalPlaces,
    'scientificByDefault': scientificByDefault,
  };

  @override
  bool operator ==(Object other) =>
      other is AppSettings &&
      other.themeMode == themeMode &&
      other.hapticsEnabled == hapticsEnabled &&
      other.decimalPlaces == decimalPlaces &&
      other.scientificByDefault == scientificByDefault;

  @override
  int get hashCode => Object.hash(
    themeMode,
    hapticsEnabled,
    decimalPlaces,
    scientificByDefault,
  );
}
