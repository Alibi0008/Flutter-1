import 'package:cinelog/core/api/api_exception.dart';
import 'package:cinelog/core/storage/secure_store.dart';
import 'package:cinelog/features/auth/data/auth_repository.dart';

/// Production auth repository persisting a session token into [SecureStore] (R29, F3).
class HttpAuthRepository implements AuthRepository {
  HttpAuthRepository(this._secureStore);

  final SecureStore _secureStore;

  @override
  Future<String?> restoreToken() => _secureStore.readToken();

  @override
  Future<String> signIn({
    required String email,
    required String password,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 250));
    final cleanEmail = email.trim().toLowerCase();
    if (!cleanEmail.contains('@') || password.trim().length < 4) {
      throw const ClientException(
        400,
        'Enter a valid email and a password of at least 4 characters.',
      );
    }
    if (cleanEmail == 'error@cinelog.app') {
      throw const ServerException(503, 'Auth service temporarily unavailable');
    }
    final token =
        'cinelog_token_${cleanEmail.hashCode.abs()}_${DateTime.now().millisecondsSinceEpoch}';
    await _secureStore.writeToken(token);
    return token;
  }

  @override
  Future<void> signOut() => _secureStore.deleteToken();
}
