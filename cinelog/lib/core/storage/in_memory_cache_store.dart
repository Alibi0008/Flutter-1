import 'package:cinelog/core/storage/cache_store.dart';
import 'package:cinelog/core/storage/cached_payload.dart';

/// Deterministic in-memory [CacheStore] for tests and fake mode.
class InMemoryCacheStore implements CacheStore {
  final Map<String, CachedPayload> _store = <String, CachedPayload>{};

  @override
  Future<void> writeJson(String key, dynamic data) async {
    _store[key] = CachedPayload(data: data, savedAt: DateTime.now().toUtc());
  }

  @override
  Future<CachedPayload?> readJson(String key) async => _store[key];

  @override
  Future<void> clear(String key) async {
    _store.remove(key);
  }
}
