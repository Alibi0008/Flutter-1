import 'dart:async';
import 'dart:convert';
import 'dart:developer' as dev;
import 'dart:io';

import 'package:cinelog/core/api/api_exception.dart';
import 'package:cinelog/core/storage/secure_store.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

/// Single HTTPS JSON client owning timeouts, Bearer auth, logging, and error mapping (R5, R9, R11).
class ApiClient {
  ApiClient({
    http.Client? client,
    required this.host,
    this._secureStore,
    this.timeout = const Duration(seconds: 10),
  }) : _client = client ?? http.Client();

  final http.Client _client;
  final String host;
  final SecureStore? _secureStore;
  final Duration timeout;

  Future<dynamic> getJson(
    String path, {
    Map<String, String>? queryParameters,
    bool includeAuth = false,
  }) async {
    final uri = Uri.https(host, path, queryParameters);
    final headers = await _headers(includeAuth: includeAuth);
    final response = await _send(
      'GET',
      uri,
      () => _client.get(uri, headers: headers),
    );
    return _decode(response.body, path);
  }

  Future<dynamic> postJson(
    String path, {
    required Map<String, dynamic> body,
    bool includeAuth = true,
  }) async {
    final uri = Uri.https(host, path);
    final headers = await _headers(includeAuth: includeAuth, hasBody: true);
    final response = await _send(
      'POST',
      uri,
      () => _client.post(uri, headers: headers, body: jsonEncode(body)),
    );
    return _decode(response.body, path);
  }

  Future<dynamic> putJson(
    String path, {
    required Map<String, dynamic> body,
    bool includeAuth = true,
  }) async {
    final uri = Uri.https(host, path);
    final headers = await _headers(includeAuth: includeAuth, hasBody: true);
    final response = await _send(
      'PUT',
      uri,
      () => _client.put(uri, headers: headers, body: jsonEncode(body)),
    );
    return _decode(response.body, path);
  }

  Future<void> delete(String path, {bool includeAuth = true}) async {
    final uri = Uri.https(host, path);
    final headers = await _headers(includeAuth: includeAuth);
    await _send('DELETE', uri, () => _client.delete(uri, headers: headers));
  }

  Future<Map<String, String>> _headers({
    required bool includeAuth,
    bool hasBody = false,
  }) async {
    final headers = <String, String>{'Accept': 'application/json'};
    if (hasBody) {
      headers['Content-Type'] = 'application/json';
    }
    if (includeAuth && _secureStore != null) {
      final token = await _secureStore.readToken();
      if (token != null && token.isNotEmpty) {
        headers['Authorization'] = 'Bearer $token';
      }
    }
    return headers;
  }

  Future<http.Response> _send(
    String method,
    Uri uri,
    Future<http.Response> Function() request,
  ) async {
    final watch = Stopwatch()..start();
    try {
      final response = await request().timeout(timeout);
      watch.stop();
      _logDebug(
        method,
        uri.path,
        response.statusCode,
        watch.elapsedMilliseconds,
      );
      _check(response);
      return response;
    } on SocketException catch (e) {
      watch.stop();
      _logDebug(method, uri.path, 0, watch.elapsedMilliseconds);
      throw NoConnectionException(e.message);
    } on TimeoutException {
      watch.stop();
      _logDebug(method, uri.path, 0, watch.elapsedMilliseconds);
      throw const NoConnectionException('Request timed out');
    } on http.ClientException catch (e) {
      watch.stop();
      _logDebug(method, uri.path, 0, watch.elapsedMilliseconds);
      throw NoConnectionException(e.message);
    }
  }

  void _check(http.Response response) {
    final code = response.statusCode;
    if (code >= 200 && code < 300) {
      return;
    }
    if (code == 401) {
      throw const UnauthorizedException();
    }
    if (code == 404) {
      throw const NotFoundException();
    }
    if (code >= 400 && code < 500) {
      throw ClientException(code, 'Client error ($code)');
    }
    throw ServerException(code, 'Server error ($code)');
  }

  dynamic _decode(String body, String path) {
    if (body.trim().isEmpty) {
      return null;
    }
    try {
      return jsonDecode(body);
    } on FormatException catch (e) {
      throw BadResponseException(
        'Invalid JSON format: ${e.message}',
        resource: path,
        field: 'body',
      );
    }
  }

  void _logDebug(String method, String path, int status, int elapsedMs) {
    if (kDebugMode) {
      dev.log('$method $path -> $status (${elapsedMs}ms)', name: 'api');
    }
  }
}
