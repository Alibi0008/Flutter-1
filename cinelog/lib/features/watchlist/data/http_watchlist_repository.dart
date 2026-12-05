import 'package:cinelog/core/api/api_client.dart';
import 'package:cinelog/core/api/api_exception.dart';
import 'package:cinelog/features/watchlist/data/watchlist_repository.dart';
import 'package:cinelog/features/watchlist/models/watch_item.dart';

/// MockAPI.io HTTPS CRUD repository for personal watchlist items (R10, F4).
class HttpWatchlistRepository implements WatchlistRepository {
  HttpWatchlistRepository({required this._client, required String basePath})
    : _resourcePath = '$basePath/watchItems';

  final ApiClient _client;
  final String _resourcePath;

  @override
  Future<List<WatchItem>> fetchAll() async {
    final decoded = await _client.getJson(_resourcePath, includeAuth: true);
    if (decoded is! List<dynamic>) {
      throw const BadResponseException(
        'Expected JSON array for watchItems',
        resource: 'watchItems',
        field: 'root',
      );
    }
    final items = <WatchItem>[];
    for (final raw in decoded) {
      if (raw is! Map<String, dynamic>) {
        throw const BadResponseException(
          'Expected JSON object inside watchItems',
          resource: 'watchItems',
          field: 'item',
        );
      }
      items.add(WatchItem.fromJson(raw));
    }
    return items;
  }

  @override
  Future<WatchItem> create(WatchItem item) async {
    final payload = item.toJson()..remove('id');
    final decoded = await _client.postJson(_resourcePath, body: payload);
    if (decoded is! Map<String, dynamic>) {
      throw const BadResponseException(
        'Expected JSON object after create',
        resource: 'watchItems',
        field: 'root',
      );
    }
    return WatchItem.fromJson(decoded);
  }

  @override
  Future<WatchItem> update(WatchItem item) async {
    final decoded = await _client.putJson(
      '$_resourcePath/${item.id}',
      body: item.toJson(),
    );
    if (decoded is! Map<String, dynamic>) {
      throw const BadResponseException(
        'Expected JSON object after update',
        resource: 'watchItems',
        field: 'root',
      );
    }
    return WatchItem.fromJson(decoded);
  }

  @override
  Future<void> delete(String id) => _client.delete('$_resourcePath/$id');
}
