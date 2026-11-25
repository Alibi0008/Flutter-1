import '../../core/api/api_client.dart';
import '../../core/api/api_exception.dart';
import 'user.dart';
import 'users_cache.dart';

typedef UsersResult = ({List<User> items, bool fromCache});

/// Screens ask for models and get models, or an [ApiException].
class UserRepository {
  UserRepository(this._api, {UsersCache? cache})
    : _cache = cache ?? UsersCache();

  final ApiClient _api;
  final UsersCache _cache;

  Future<UsersResult> getAll() async {
    try {
      final body = await _api.getJson('/users');
      final fresh = _parse(
        'users',
        () => (body as List<dynamic>)
            .map((e) => User.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
      await _cache.save(fresh);
      return (items: fresh, fromCache: false);
    } on NoConnectionException {
      final saved = await _cache.load();
      if (saved == null) rethrow;
      return (items: saved, fromCache: true);
    }
  }

  Future<User> getById(int id) async {
    final body = await _api.getJson('/users/$id');
    return _parse(
      'users/$id',
      () => User.fromJson(body as Map<String, dynamic>),
    );
  }

  /// POST /users, expects 201.
  Future<User> create(User draft) async {
    final json = draft.toJson()..remove('id');
    final body = await _api.postJson('/users', json);
    return _parse(
      'users (create)',
      () => User.fromJson(body as Map<String, dynamic>),
    );
  }

  T _parse<T>(String what, T Function() build) {
    try {
      return build();
    } on TypeError catch (e) {
      throw BadResponseException('$what: $e');
    } on FormatException catch (e) {
      throw BadResponseException('$what: $e');
    }
  }
}
