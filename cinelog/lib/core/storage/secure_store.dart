/// Interface for persisting sensitive credentials (R29).
abstract interface class SecureStore {
  Future<String?> readToken();
  Future<void> writeToken(String token);
  Future<void> deleteToken();
}
