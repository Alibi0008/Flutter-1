/// Abstract authentication repository interface (R7, F3).
abstract interface class AuthRepository {
  Future<String?> restoreToken();
  Future<String> signIn({required String email, required String password});
  Future<void> signOut();
}
