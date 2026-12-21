import 'package:material_ui/material_ui.dart';

/// Brand colours for Hisab BD.
///
/// The deep green + red accent is a quiet nod to the Bangladesh flag,
/// while everything else is derived from the Material 3 seed scheme so
/// light, dark and system themes stay consistent.
abstract final class AppColors {
  /// Material 3 seed colour (deep green).
  static const Color seed = Color(0xFF006A4E);

  /// Accent used for the equals key gradient and highlights.
  static const Color accent = Color(0xFFF42A41);

  /// Operator key foreground in light mode.
  static const Color operatorLight = Color(0xFF006A4E);

  /// Operator key foreground in dark mode.
  static const Color operatorDark = Color(0xFF5FD3AE);
}
