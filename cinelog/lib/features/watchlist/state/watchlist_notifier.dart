import 'package:cinelog/core/api/api_exception.dart';
import 'package:cinelog/features/watchlist/data/watchlist_repository.dart';
import 'package:cinelog/features/watchlist/models/watch_item.dart';
import 'package:cinelog/features/watchlist/models/watch_status.dart';
import 'package:flutter/foundation.dart';

/// Feature state for the personal cinema watchlist: CRUD, filter, +1 ep, 401 redirect (R17, R28).
class WatchlistNotifier extends ChangeNotifier {
  WatchlistNotifier(
    this._repository, {
    this._onUnauthorized,
    String initialFilter = 'all',
  }) : _filter = initialFilter;

  final WatchlistRepository _repository;
  final Future<void> Function()? _onUnauthorized;

  final List<WatchItem> _allItems = <WatchItem>[];
  String _filter;
  bool _isLoading = false;
  bool _isMutating = false;
  ApiException? _error;
  bool _disposed = false;

  List<WatchItem> get allItems => List<WatchItem>.unmodifiable(_allItems);
  int get totalCount => _allItems.length;
  int get watchingCount =>
      _allItems.where((e) => e.status == WatchStatus.watching).length;
  int get completedCount =>
      _allItems.where((e) => e.status == WatchStatus.completed).length;

  double get averageRating {
    final rated = _allItems.where((e) => e.userRating > 0).toList();
    if (rated.isEmpty) {
      return 0;
    }
    final sum = rated.fold<int>(0, (acc, e) => acc + e.userRating);
    return sum / rated.length;
  }

  List<WatchItem> get filteredItems {
    if (_filter == 'all') {
      return List<WatchItem>.unmodifiable(_allItems);
    }
    return List<WatchItem>.unmodifiable(
      _allItems.where((e) => e.status.wireValue == _filter),
    );
  }

  String get filter => _filter;
  bool get isLoading => _isLoading;
  bool get isMutating => _isMutating;
  ApiException? get error => _error;

  bool containsShow(int showId) => _allItems.any((e) => e.showId == showId);

  void setFilter(String wireValue) {
    if (_filter == wireValue) {
      return;
    }
    _filter = wireValue;
    _safeNotify();
  }

  Future<void> load() async {
    _isLoading = true;
    _error = null;
    _safeNotify();
    try {
      final fetched = await _repository.fetchAll();
      if (_disposed) {
        return;
      }
      _allItems
        ..clear()
        ..addAll(fetched);
    } on ApiException catch (e) {
      await _handleApiError(e);
    } finally {
      _isLoading = false;
      _safeNotify();
    }
  }

  Future<bool> addItem(WatchItem item) async {
    if (containsShow(item.showId)) {
      _error = const ClientException(
        409,
        'This title is already in your watchlist.',
      );
      _safeNotify();
      return false;
    }
    return _runMutation(() async {
      final created = await _repository.create(item);
      if (!_disposed) {
        _allItems.insert(0, created);
      }
    });
  }

  Future<bool> updateItem(WatchItem item) async {
    return _runMutation(() async {
      final updated = await _repository.update(item);
      if (!_disposed) {
        final index = _allItems.indexWhere((e) => e.id == updated.id);
        if (index != -1) {
          _allItems[index] = updated;
        }
      }
    });
  }

  Future<bool> incrementEpisode(String id) async {
    final index = _allItems.indexWhere((e) => e.id == id);
    if (index == -1) {
      return false;
    }
    final current = _allItems[index];
    final nextWatched = current.totalEpisodes > 0
        ? (current.episodesWatched + 1).clamp(0, current.totalEpisodes)
        : current.episodesWatched + 1;
    final reachedEnd =
        current.totalEpisodes > 0 && nextWatched >= current.totalEpisodes;
    final nextStatus = reachedEnd
        ? WatchStatus.completed
        : WatchStatus.watching;
    return updateItem(
      current.copyWith(episodesWatched: nextWatched, status: nextStatus),
    );
  }

  Future<bool> deleteItem(String id) async {
    return _runMutation(() async {
      await _repository.delete(id);
      if (!_disposed) {
        _allItems.removeWhere((e) => e.id == id);
      }
    });
  }

  Future<bool> _runMutation(Future<void> Function() action) async {
    if (_isMutating) {
      return false;
    }
    _isMutating = true;
    _error = null;
    _safeNotify();
    try {
      await action();
      return true;
    } on ApiException catch (e) {
      await _handleApiError(e);
      return false;
    } finally {
      _isMutating = false;
      _safeNotify();
    }
  }

  Future<void> _handleApiError(ApiException e) async {
    if (_disposed) {
      return;
    }
    _error = e;
    if (e is UnauthorizedException) {
      final callback = _onUnauthorized;
      if (callback != null) {
        await callback();
      }
    }
  }

  void _safeNotify() {
    if (!_disposed) {
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
