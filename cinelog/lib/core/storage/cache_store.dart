import 'package:cinelog/core/storage/cached_payload.dart';

/// Interface for durable offline JSON caching (R30).
abstract interface class CacheStore {
  Future<void> writeJson(String key, dynamic data);
  Future<CachedPayload?> readJson(String key);
  Future<void> clear(String key);
}
