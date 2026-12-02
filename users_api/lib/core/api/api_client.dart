import 'dart:async';
import 'dart:convert';
import 'dart:developer';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../../core/storage/secure_store.dart';
import 'api_exception.dart';

/// Knows http. Everything above it gets decoded JSON or an [ApiException].
class ApiClient {
  ApiClient(
    this._client, {
    this.host = 'jsonplaceholder.typicode.com',
    this._store,
  });

  ApiClient.live({
    this.host = 'jsonplaceholder.typicode.com',
    SecureStore? store,
  }) : _client = http.Client(),
       _store = store;

  final http.Client _client;
  final String host;
  final SecureStore? _store;

  static const _timeout = Duration(seconds: 10);

  /// Headers in one place — adds Authorization when a token is stored.
  Future<Map<String, String>> get _headers async {
    final base = {'Accept': 'application/json'};
    if (_store != null) {
      if (await _store.readToken() case final String t) {
        base['Authorization'] = 'Bearer $t';
      }
    }
    return base;
  }

  Future<dynamic> getJson(String path, {Map<String, String>? query}) async {
    final r = await _send(
      () async =>
          _client.get(Uri.https(host, path, query), headers: await _headers),
    );
    _check(r);
    return _decode(r);
  }

  Future<dynamic> postJson(
    String path,
    Object body, {
    int expectStatus = 201,
  }) async {
    final h = await _headers;
    final r = await _send(
      () => _client.post(
        Uri.https(host, path),
        headers: {...h, 'Content-Type': 'application/json'},
        body: jsonEncode(body),
      ),
    );
    _check(r);
    if (r.statusCode != expectStatus) {
      throw BadResponseException(
        'POST $path: expected $expectStatus, got ${r.statusCode}',
      );
    }
    return _decode(r);
  }

  Future<http.Response> _send(Future<http.Response> Function() call) async {
    try {
      final r = await call().timeout(_timeout);
      if (kDebugMode) {
        log(
          '${r.request?.method} ${r.request?.url} -> ${r.statusCode}',
          name: 'api',
        );
      }
      return r;
    } on SocketException {
      throw const NoConnectionException();
    } on TimeoutException {
      throw const NoConnectionException();
    } on http.ClientException {
      throw const NoConnectionException();
    }
  }

  void _check(http.Response r) {
    final s = r.statusCode;
    if (s == 401) throw const UnauthorizedException();
    if (s == 404) throw const NotFoundException();
    if (s >= 500) throw ServerException(s);
    if (s < 200 || s >= 300) throw BadResponseException('HTTP $s');
  }

  dynamic _decode(http.Response r) {
    try {
      return jsonDecode(utf8.decode(r.bodyBytes));
    } on FormatException catch (e) {
      throw BadResponseException(e.message);
    }
  }
}
