import 'dart:io';

import 'package:cinelog/core/api/api_client.dart';
import 'package:cinelog/core/api/api_exception.dart';
import 'package:cinelog/core/storage/in_memory_secure_store.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  group('ApiClient', () {
    test('maps 404 to NotFoundException', () async {
      final client = ApiClient(
        client: MockClient((_) async => http.Response('not found', 404)),
        host: 'example.com',
      );
      await expectLater(
        () => client.getJson('/v4/anime/999'),
        throwsA(isA<NotFoundException>()),
      );
    });

    test('maps 500 to ServerException with status code', () async {
      final client = ApiClient(
        client: MockClient((_) async => http.Response('boom', 500)),
        host: 'example.com',
      );
      await expectLater(
        () => client.getJson('/v4/anime'),
        throwsA(
          isA<ServerException>().having((e) => e.statusCode, 'statusCode', 500),
        ),
      );
    });

    test('maps 401 to UnauthorizedException', () async {
      final client = ApiClient(
        client: MockClient((_) async => http.Response('unauthorized', 401)),
        host: 'example.com',
      );
      await expectLater(
        () => client.getJson('/api/v1/shelfItems', includeAuth: true),
        throwsA(isA<UnauthorizedException>()),
      );
    });

    test('maps SocketException to NoConnectionException', () async {
      final client = ApiClient(
        client: MockClient((_) async => throw const SocketException('offline')),
        host: 'example.com',
      );
      await expectLater(
        () => client.getJson('/v4/anime'),
        throwsA(isA<NoConnectionException>()),
      );
    });

    test('maps invalid JSON to BadResponseException', () async {
      final client = ApiClient(
        client: MockClient((_) async => http.Response('{broken json', 200)),
        host: 'example.com',
      );
      await expectLater(
        () => client.getJson('/v4/anime'),
        throwsA(isA<BadResponseException>()),
      );
    });

    test(
      'attaches Bearer token from SecureStore when includeAuth is true',
      () async {
        String? capturedAuth;
        final store = InMemorySecureStore(initialToken: 'secret-token');
        final client = ApiClient(
          client: MockClient((request) async {
            capturedAuth = request.headers['Authorization'];
            return http.Response('[]', 200);
          }),
          host: 'example.com',
          secureStore: store,
        );

        await client.getJson('/api/v1/shelfItems', includeAuth: true);
        expect(capturedAuth, 'Bearer secret-token');
      },
    );
  });
}
