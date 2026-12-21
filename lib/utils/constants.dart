/// App-wide constants for Hisab BD.
abstract final class AppConstants {
  static const String appName = 'Hisab BD';
  static const String appTagline = 'Modern Calculator';
  static const String author = 'Md Rabbi Rayhan';
  static const String version = '1.0.0';

  /// Maximum number of history entries kept on device.
  static const int maxHistoryEntries = 200;

  /// Selectable decimal-place options in Settings.
  static const List<int> decimalPlaceOptions = [2, 4, 6, 8, 10, 12];
  static const int defaultDecimalPlaces = 10;
}
