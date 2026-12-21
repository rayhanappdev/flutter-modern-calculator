import 'package:material_ui/material_ui.dart';

import '../models/history_entry.dart';
import '../services/history_repository.dart';
import '../utils/constants.dart';

/// Calculation history, newest first, persisted to a JSON file.
class HistoryProvider extends ChangeNotifier {
  HistoryProvider(this._repository);

  final HistoryRepository _repository;

  List<HistoryEntry> _entries = const [];
  bool _loaded = false;

  List<HistoryEntry> get entries => List.unmodifiable(_entries);
  bool get isLoaded => _loaded;
  bool get isEmpty => _entries.isEmpty;

  Future<void> load() async {
    _entries = await _repository.load();
    _loaded = true;
    notifyListeners();
  }

  Future<void> add(HistoryEntry entry) async {
    _entries = [
      entry,
      ..._entries,
    ].take(AppConstants.maxHistoryEntries).toList();
    notifyListeners();
    await _repository.save(_entries);
  }

  Future<void> remove(String id) async {
    _entries = _entries.where((entry) => entry.id != id).toList();
    notifyListeners();
    await _repository.save(_entries);
  }

  Future<void> clearAll() async {
    _entries = const [];
    notifyListeners();
    await _repository.save(_entries);
  }
}
