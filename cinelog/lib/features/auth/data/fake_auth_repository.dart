import 'package:cinelog/core/api/api_exception.dart';
import 'package:cinelog/core/storage/secure_store.dart';
import 'package:cinelog/features/auth/data/auth_repository.dart';

/// Deterministic offline auth repository for USE_FAKES=true and tests (R7, F11).
class FakeAuthRepository implements AuthRepository {
  FakeAuthRepository(this._secureStore, {this.nextError});

  final SecureStore _secureStore;
  ApiException? nextError;

  @override
  Future<String?> restoreToken() => _secureStore.readToken();

  @override
  Future<String> signIn({
    required String email,
    required String password,
  }) async {
    final error = nextError;
    if (error != null) {
      nextError = null;
      throw error;
    }
    if (password.trim().length < 4) {
      throw const ClientException(400, 'Invalid email or password.');
    }
    final token = 'fake_jwt_${email.trim().toLowerCase().hashCode.abs()}';
    await _secureStore.writeToken(token);
    return token;
  }

  @override
  Future<void> signOut() => _secureStore.deleteToken();
}
