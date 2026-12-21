import '../models/history_entry.dart';
import '../utils/constants.dart';
import 'storage_service.dart';

/// Persists calculation history to `history.json` via [StorageService].
class HistoryRepository {
  HistoryRepository(this._storage);

  final StorageService _storage;

  static const String _fileName = 'history.json';

  Future<List<HistoryEntry>> load() async {
    final decoded = await _storage.readJson(_fileName);
    if (decoded is! List) return const [];
    return decoded
        .whereType<Map<String, dynamic>>()
        .map(HistoryEntry.fromJson)
        .toList();
  }

  Future<void> save(List<HistoryEntry> entries) async {
    final trimmed = entries.take(AppConstants.maxHistoryEntries).toList();
    await _storage.writeJson(
      _fileName,
      trimmed.map((entry) => entry.toJson()).toList(),
    );
  }
}
