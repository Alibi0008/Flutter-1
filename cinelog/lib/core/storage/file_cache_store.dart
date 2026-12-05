import 'dart:convert';
import 'dart:developer' as dev;
import 'dart:io';

import 'package:cinelog/core/storage/cache_store.dart';
import 'package:cinelog/core/storage/cached_payload.dart';
import 'package:path_provider/path_provider.dart';

/// File-backed JSON cache inside [getApplicationDocumentsDirectory] (R30, R32).
class FileCacheStore implements CacheStore {
  const FileCacheStore();

  Future<File> _fileForKey(String key) async {
    final dir = await getApplicationDocumentsDirectory();
    final safeName = key.replaceAll(RegExp(r'[^a-zA-Z0-9_-]'), '_');
    return File('${dir.path}/cache_$safeName.json');
  }

  @override
  Future<void> writeJson(String key, dynamic data) async {
    final file = await _fileForKey(key);
    final envelope = <String, dynamic>{
      'savedAt': DateTime.now().toUtc().toIso8601String(),
      'data': data,
    };
    await file.writeAsString(jsonEncode(envelope));
  }

  @override
  Future<CachedPayload?> readJson(String key) async {
    try {
      final file = await _fileForKey(key);
      if (!await file.exists()) {
        return null;
      }
      final raw = await file.readAsString();
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, dynamic>) {
        return null;
      }
      final savedAtRaw = decoded['savedAt'];
      final savedAt = savedAtRaw is String
          ? DateTime.tryParse(savedAtRaw)
          : null;
      if (savedAt == null) {
        return null;
      }
      return CachedPayload(data: decoded['data'], savedAt: savedAt);
    } on Exception catch (e) {
      dev.log('Cache read failed for $key: $e', name: 'storage');
      return null;
    }
  }

  @override
  Future<void> clear(String key) async {
    final file = await _fileForKey(key);
    if (await file.exists()) {
      await file.delete();
    }
  }
}
