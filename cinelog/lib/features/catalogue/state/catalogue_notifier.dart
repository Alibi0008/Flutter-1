import 'dart:async';

import 'package:cinelog/core/api/api_exception.dart';
import 'package:cinelog/features/catalogue/data/show_repository.dart';
import 'package:cinelog/features/catalogue/models/cast_member.dart';
import 'package:cinelog/features/catalogue/models/show_item.dart';
import 'package:flutter/foundation.dart';

/// State manager for Discover catalogue: debounced search, pagination, genre filter (R17, R22).
class CatalogueNotifier extends ChangeNotifier {
  CatalogueNotifier(this._repository);

  final ShowRepository _repository;

  final List<ShowItem> _items = <ShowItem>[];
  String _query = '';
  String _selectedGenre = 'All';
  int _page = 0;
  bool _hasNextPage = true;
  bool _isLoading = false;
  bool _isLoadingMore = false;
  bool _isFromCache = false;
  DateTime? _cachedAt;
  ApiException? _error;
  Timer? _debounce;
  int _requestToken = 0;
  bool _disposed = false;

  List<ShowItem> get items => List<ShowItem>.unmodifiable(_items);
  List<ShowItem> get visibleItems {
    if (_selectedGenre == 'All') {
      return List<ShowItem>.unmodifiable(_items);
    }
    return List<ShowItem>.unmodifiable(
      _items.where((s) => s.genres.contains(_selectedGenre)),
    );
  }

  String get query => _query;
  String get selectedGenre => _selectedGenre;
  bool get hasNextPage => _hasNextPage;
  bool get isLoading => _isLoading;
  bool get isLoadingMore => _isLoadingMore;
  bool get isFromCache => _isFromCache;
  DateTime? get cachedAt => _cachedAt;
  ApiException? get error => _error;

  void selectGenre(String genre) {
    if (_selectedGenre == genre) {
      return;
    }
    _selectedGenre = genre;
    _safeNotify();
  }

  void updateQuery(String value) {
    _query = value;
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), loadInitial);
  }

  Future<void> loadInitial() async {
    final token = ++_requestToken;
    _isLoading = true;
    _error = null;
    _safeNotify();
    try {
      final result = await _repository.fetchShows(page: 0, query: _query);
      if (_disposed || token != _requestToken) {
        return;
      }
      _items
        ..clear()
        ..addAll(result.items);
      _page = result.page;
      _hasNextPage = result.hasNextPage;
      _isFromCache = result.isFromCache;
      _cachedAt = result.cachedAt;
    } on ApiException catch (e) {
      if (_disposed || token != _requestToken) {
        return;
      }
      _error = e;
    } finally {
      if (!_disposed && token == _requestToken) {
        _isLoading = false;
        _safeNotify();
      }
    }
  }

  Future<void> loadMore() async {
    if (_isLoading || _isLoadingMore || !_hasNextPage) {
      return;
    }
    final token = _requestToken;
    _isLoadingMore = true;
    _safeNotify();
    try {
      final result = await _repository.fetchShows(
        page: _page + 1,
        query: _query,
      );
      if (_disposed || token != _requestToken) {
        return;
      }
      _items.addAll(result.items);
      _page = result.page;
      _hasNextPage = result.hasNextPage;
    } on ApiException catch (e) {
      if (_disposed || token != _requestToken) {
        return;
      }
      _error = e;
    } finally {
      if (!_disposed && token == _requestToken) {
        _isLoadingMore = false;
        _safeNotify();
      }
    }
  }

  Future<ShowItem> fetchDetail(int id) => _repository.fetchShowDetail(id);

  Future<List<CastMember>> fetchCast(int showId) =>
      _repository.fetchShowCast(showId);

  Future<List<ShowItem>> fetchPersonShows(int personId) =>
      _repository.fetchPersonCredits(personId);

  void _safeNotify() {
    if (!_disposed) {
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    _debounce?.cancel();
    super.dispose();
  }
}
