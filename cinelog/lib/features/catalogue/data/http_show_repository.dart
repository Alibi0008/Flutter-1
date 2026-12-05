import 'package:cinelog/core/api/api_client.dart';
import 'package:cinelog/core/api/api_exception.dart';
import 'package:cinelog/core/storage/cache_store.dart';
import 'package:cinelog/features/catalogue/data/show_repository.dart';
import 'package:cinelog/features/catalogue/models/cast_member.dart';
import 'package:cinelog/features/catalogue/models/show_item.dart';
import 'package:cinelog/features/catalogue/models/show_page.dart';

/// TVMaze API v1 repository with durable offline cache fallback, cast, and actor credits.
class HttpShowRepository implements ShowRepository {
  HttpShowRepository({required this._client, required this._cacheStore});

  static const String cacheKey = 'catalogue_last_good';
  static const int _pageSliceSize = 24;

  final ApiClient _client;
  final CacheStore _cacheStore;

  @override
  Future<ShowPage> fetchShows({int page = 0, String query = ''}) async {
    final trimmed = query.trim();
    if (trimmed.isNotEmpty) {
      return _searchShows(trimmed);
    }
    return _browseShows(page);
  }

  @override
  Future<ShowItem> fetchShowDetail(int id) async {
    final decoded = await _client.getJson('/shows/$id');
    if (decoded is! Map<String, dynamic>) {
      throw const BadResponseException(
        'Expected JSON object for show detail',
        resource: 'shows',
        field: 'root',
      );
    }
    return ShowItem.fromJson(decoded);
  }

  @override
  Future<List<CastMember>> fetchShowCast(int showId) async {
    final decoded = await _client.getJson('/shows/$showId/cast');
    if (decoded is! List<dynamic>) {
      throw const BadResponseException(
        'Expected JSON array for show cast',
        resource: 'cast',
        field: 'root',
      );
    }
    final seenIds = <int>{};
    final cast = <CastMember>[];
    for (final raw in decoded) {
      if (raw is Map<String, dynamic>) {
        final member = CastMember.fromJson(raw);
        if (seenIds.add(member.personId)) {
          cast.add(member);
        }
      }
    }
    return cast;
  }

  @override
  Future<List<ShowItem>> fetchPersonCredits(int personId) async {
    final decoded = await _client.getJson(
      '/people/$personId/castcredits',
      queryParameters: <String, String>{'embed': 'show'},
    );
    if (decoded is! List<dynamic>) {
      throw const BadResponseException(
        'Expected JSON array for person castcredits',
        resource: 'castcredits',
        field: 'root',
      );
    }
    final seenShowIds = <int>{};
    final credits = <ShowItem>[];
    for (final entry in decoded) {
      if (entry is Map<String, dynamic>) {
        final embedded = entry['_embedded'];
        if (embedded is Map<String, dynamic>) {
          final showJson = embedded['show'];
          if (showJson is Map<String, dynamic>) {
            final show = ShowItem.fromJson(showJson);
            if (seenShowIds.add(show.id)) {
              credits.add(show);
            }
          }
        }
      }
    }
    credits.sort((a, b) => (b.rating ?? 0).compareTo(a.rating ?? 0));
    return credits;
  }

  Future<ShowPage> _searchShows(String query) async {
    final decoded = await _client.getJson(
      '/search/shows',
      queryParameters: <String, String>{'q': query},
    );
    if (decoded is! List<dynamic>) {
      throw const BadResponseException(
        'Expected JSON array for search results',
        resource: 'search/shows',
        field: 'root',
      );
    }
    final items = <ShowItem>[];
    for (final entry in decoded) {
      if (entry is Map<String, dynamic>) {
        final show = entry['show'];
        if (show is Map<String, dynamic>) {
          items.add(ShowItem.fromJson(show));
        }
      }
    }
    return ShowPage(items: items, page: 0, hasNextPage: false);
  }

  Future<ShowPage> _browseShows(int page) async {
    try {
      final decoded = await _client.getJson(
        '/shows',
        queryParameters: <String, String>{'page': '$page'},
      );
      if (decoded is! List<dynamic>) {
        throw const BadResponseException(
          'Expected JSON array for shows index',
          resource: 'shows',
          field: 'root',
        );
      }
      final parsed = _parseShowList(decoded);
      if (page == 0 && parsed.isNotEmpty) {
        final cachePayload = parsed
            .take(_pageSliceSize)
            .map((e) => e.toJson())
            .toList(growable: false);
        await _cacheStore.writeJson(cacheKey, cachePayload);
      }
      final slice = parsed.take(_pageSliceSize).toList(growable: false);
      return ShowPage(
        items: slice,
        page: page,
        hasNextPage: parsed.length >= _pageSliceSize,
      );
    } on NoConnectionException {
      if (page == 0) {
        final cached = await _cacheStore.readJson(cacheKey);
        if (cached != null && cached.data is List<dynamic>) {
          final items = _parseShowList(cached.data as List<dynamic>);
          if (items.isNotEmpty) {
            return ShowPage(
              items: items,
              page: 0,
              hasNextPage: false,
              isFromCache: true,
              cachedAt: cached.savedAt,
            );
          }
        }
      }
      rethrow;
    }
  }

  List<ShowItem> _parseShowList(List<dynamic> rawList) {
    final shows = <ShowItem>[];
    for (final item in rawList) {
      if (item is! Map<String, dynamic>) {
        throw const BadResponseException(
          'Expected JSON object in shows array',
          resource: 'shows',
          field: 'item',
        );
      }
      shows.add(ShowItem.fromJson(item));
    }
    return shows;
  }
}
