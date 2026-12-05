import 'dart:convert';
import 'dart:io';

import 'package:cinelog/core/api/api_client.dart';
import 'package:cinelog/core/api/api_exception.dart';
import 'package:cinelog/core/storage/in_memory_cache_store.dart';
import 'package:cinelog/features/catalogue/data/http_show_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  group('HttpShowRepository offline cache', () {
    test(
      'writes cache on success and serves stale data when offline',
      () async {
        var failNetwork = false;
        final mockHttp = MockClient((request) async {
          if (failNetwork) {
            throw const SocketException('No internet');
          }
          return http.Response(
            jsonEncode(<Map<String, dynamic>>[
              <String, dynamic>{
                'id': 169,
                'name': 'Breaking Bad',
                'summary': '<p>Classic drama.</p>',
                'rating': <String, dynamic>{'average': 9.2},
                'genres': <String>['Drama'],
              },
            ]),
            200,
          );
        });

        final repo = HttpShowRepository(
          client: ApiClient(client: mockHttp, host: 'api.tvmaze.com'),
          cacheStore: InMemoryCacheStore(),
        );

        final live = await repo.fetchShows(page: 0);
        expect(live.isFromCache, isFalse);
        expect(live.items.single.name, 'Breaking Bad');

        failNetwork = true;
        final cached = await repo.fetchShows(page: 0);
        expect(cached.isFromCache, isTrue);
        expect(cached.cachedAt, isNotNull);
        expect(cached.items.single.name, 'Breaking Bad');
      },
    );

    test('rethrows NoConnectionException when cache is empty', () async {
      final mockHttp = MockClient(
        (_) async => throw const SocketException('Offline'),
      );
      final repo = HttpShowRepository(
        client: ApiClient(client: mockHttp, host: 'api.tvmaze.com'),
        cacheStore: InMemoryCacheStore(),
      );

      await expectLater(
        repo.fetchShows(page: 0),
        throwsA(isA<NoConnectionException>()),
      );
    });
  });
}
