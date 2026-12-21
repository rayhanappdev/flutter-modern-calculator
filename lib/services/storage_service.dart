import 'dart:convert';
import 'dart:io';

import 'package:path_provider/path_provider.dart';

/// Tiny JSON-file storage in the app documents directory.
///
/// Used for history and settings instead of a key-value plugin, so the
/// app needs no extra dependencies. A [directory] can be injected in
/// tests to point at a temporary folder.
class StorageService {
  StorageService({this._directory});

  final Directory? _directory;

  Future<Directory> _resolveDirectory() async {
    final injected = _directory;
    if (injected != null) return injected;
    return getApplicationDocumentsDirectory();
  }

  Future<File> _file(String name) async {
    final directory = await _resolveDirectory();
    return File('${directory.path}/$name');
  }

  /// Reads and decodes a JSON file. Returns `null` when the file does
  /// not exist yet or cannot be parsed (first launch, corrupted data).
  Future<Object?> readJson(String name) async {
    try {
      final file = await _file(name);
      if (!await file.exists()) return null;
      final content = await file.readAsString();
      if (content.trim().isEmpty) return null;
      return jsonDecode(content);
    } on FileSystemException {
      return null;
    } on FormatException {
      return null;
    }
  }

  /// Encodes [value] as JSON and writes it, replacing any old file.
  Future<void> writeJson(String name, Object value) async {
    final file = await _file(name);
    await file.parent.create(recursive: true);
    await file.writeAsString(jsonEncode(value), flush: true);
  }
}
