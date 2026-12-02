import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:users_api/core/api/api_client.dart';
import 'package:users_api/core/api/api_exception.dart';
import 'package:users_api/features/users/user.dart';
import 'package:users_api/features/users/user_repository.dart';
import 'package:users_api/features/users/users_cache.dart';

const _user1 = r'''
{"id":1,"name":"Leanne Graham","username":"Bret","email":"Sincere@april.biz",
"address":{"street":"Kulas Light","suite":"Apt. 556","city":"Gwenborough",
"zipcode":"92998-3874","geo":{"lat":"-37.3159","lng":"81.1496"}},
"phone":"1-770-736-8031 x56442","website":"hildegard.org",
"company":{"name":"Romaguera-Crona","catchPhrase":"Multi-layered client-server neural-net","bs":"harness real-time e-markets"}}
''';

class _MemoryCache extends UsersCache {
  List<User>? _saved;

  @override
  Future<void> save(List<User> users) async {
    _saved = users;
  }

  @override
  Future<List<User>?> load() async => _saved;
}

HttpUserRepository _repo(MockClientHandler h) =>
    HttpUserRepository(ApiClient(MockClient(h)), cache: _MemoryCache());

http.Response _json(String body, [int status = 200]) => http.Response(
  body,
  status,
  headers: {'content-type': 'application/json; charset=utf-8'},
);

void main() {
  group('HttpUserRepository', () {
    test('getAll parses a list', () async {
      final repo = _repo((_) async => _json('[$_user1,$_user1]'));
      final result = await repo.getAll();
      expect(result.items, hasLength(2));
      expect(result.fromCache, isFalse);
    });

    test('404 on getById(99) -> NotFoundException', () async {
      final repo = _repo((_) async => _json('{"error":"gone"}', 404));
      expect(repo.getById(99), throwsA(isA<NotFoundException>()));
    });

    test('500 -> ServerException(500)', () async {
      final repo = _repo((_) async => _json('', 500));
      expect(
        repo.getAll(),
        throwsA(isA<ServerException>().having((e) => e.status, 'status', 500)),
      );
    });

    test('401 -> UnauthorizedException', () async {
      final repo = _repo((_) async => _json('{}', 401));
      expect(repo.getAll(), throwsA(isA<UnauthorizedException>()));
    });

    test('SocketException -> NoConnectionException', () async {
      final repo = _repo((_) async => throw const SocketException('down'));
      expect(repo.getAll(), throwsA(isA<NoConnectionException>()));
    });

    test('lat as double in JSON -> BadResponseException', () async {
      final bad = _user1.replaceFirst('"lat":"-37.3159"', '"lat":-37.3159');
      final repo = _repo((_) async => _json('[$bad]'));
      expect(repo.getAll(), throwsA(isA<BadResponseException>()));
    });

    test('create POSTs JSON and expects 201', () async {
      late http.Request seen;
      final repo = _repo((req) async {
        seen = req;
        final body = jsonDecode(req.body) as Map<String, dynamic>;
        return _json(jsonEncode({...body, 'id': 11}), 201);
      });
      final u = await repo.create(
        User.draft(name: 'Ali', username: 'ali', email: 'a@b.kz'),
      );
      expect(u.id, 11);
      expect(seen.method, 'POST');
    });
  });
}
