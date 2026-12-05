import 'package:cinelog/core/storage/secure_store.dart';

/// Deterministic in-memory [SecureStore] for tests and offline fakes.
class InMemorySecureStore implements SecureStore {
  InMemorySecureStore({String? initialToken}) : _token = initialToken;

  String? _token;

  @override
  Future<String?> readToken() async => _token;

  @override
  Future<void> writeToken(String token) async {
    _token = token;
  }

  @override
  Future<void> deleteToken() async {
    _token = null;
  }
}
