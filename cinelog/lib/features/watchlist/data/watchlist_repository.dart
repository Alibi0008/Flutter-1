import 'package:cinelog/features/watchlist/models/watch_item.dart';

/// CRUD repository contract for the personal cinema watchlist (R7, R10).
abstract interface class WatchlistRepository {
  Future<List<WatchItem>> fetchAll();
  Future<WatchItem> create(WatchItem item);
  Future<WatchItem> update(WatchItem item);
  Future<void> delete(String id);
}
