import 'package:cinelog/core/api/api_exception.dart';
import 'package:cinelog/features/watchlist/data/watchlist_repository.dart';
import 'package:cinelog/features/watchlist/models/watch_item.dart';
import 'package:cinelog/features/watchlist/models/watch_status.dart';

/// Deterministic offline watchlist CRUD store for USE_FAKES=true and tests (R7, F11).
class FakeWatchlistRepository implements WatchlistRepository {
  FakeWatchlistRepository({List<WatchItem>? seed, this.nextError})
    : _items = List<WatchItem>.from(seed ?? _defaultSeed);

  final List<WatchItem> _items;
  ApiException? nextError;
  int _nextId = 100;

  static final List<WatchItem> _defaultSeed = <WatchItem>[
    WatchItem(
      id: '1',
      showId: 169,
      title: 'Breaking Bad',
      posterUrl: 'https://static.tvmaze.com/uploads/images/medium_portrait/501/1253519.jpg',
      status: WatchStatus.completed,
      episodesWatched: 62,
      totalEpisodes: 62,
      userRating: 10,
      startedAt: DateTime.utc(2025, 11, 4),
      notes: 'Masterclass in tension and character arc.',
    ),
    WatchItem(
      id: '2',
      showId: 44933,
      title: 'Severance',
      posterUrl: 'https://static.tvmaze.com/uploads/images/medium_portrait/549/1372692.jpg',
      status: WatchStatus.watching,
      episodesWatched: 6,
      totalEpisodes: 9,
      userRating: 9,
      startedAt: DateTime.utc(2026, 2, 12),
      notes: 'Incredible cinematography and eerie office aesthetic.',
    ),
    WatchItem(
      id: '3',
      showId: 30770,
      title: 'Chernobyl',
      posterUrl: 'https://static.tvmaze.com/uploads/images/medium_portrait/193/482599.jpg',
      status: WatchStatus.completed,
      episodesWatched: 5,
      totalEpisodes: 5,
      userRating: 10,
      startedAt: DateTime.utc(2026, 1, 18),
      notes: 'Unforgettable miniseries.',
    ),
    WatchItem(
      id: '4',
      showId: 17861,
      title: 'Dark',
      posterUrl: 'https://static.tvmaze.com/uploads/images/medium_portrait/504/1262352.jpg',
      status: WatchStatus.planToWatch,
      episodesWatched: 0,
      totalEpisodes: 26,
      userRating: 0,
      startedAt: DateTime.utc(2026, 3, 1),
      notes: 'Weekend binge list.',
    ),
  ];

  void _checkError() {
    final err = nextError;
    if (err != null) {
      nextError = null;
      throw err;
    }
  }

  @override
  Future<List<WatchItem>> fetchAll() async {
    _checkError();
    return List<WatchItem>.unmodifiable(_items);
  }

  @override
  Future<WatchItem> create(WatchItem item) async {
    _checkError();
    final created = item.copyWith(id: '${++_nextId}');
    _items.insert(0, created);
    return created;
  }

  @override
  Future<WatchItem> update(WatchItem item) async {
    _checkError();
    final index = _items.indexWhere((e) => e.id == item.id);
    if (index == -1) {
      throw const NotFoundException();
    }
    _items[index] = item;
    return item;
  }

  @override
  Future<void> delete(String id) async {
    _checkError();
    final before = _items.length;
    _items.removeWhere((e) => e.id == id);
    if (_items.length == before) {
      throw const NotFoundException();
    }
  }
}
