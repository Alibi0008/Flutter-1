import 'package:flutter/foundation.dart';

import '../../core/storage/secure_store.dart';

class AuthModel extends ChangeNotifier {
  AuthModel(this._store, {String? initialToken})
    : _token = initialToken,
      signedIn = initialToken != null;

  final SecureStore _store;
  String? _token;
  bool signedIn;

  String? get token => _token;

  /// Fake login: any password with 8+ characters succeeds after 1 s.
  Future<void> login(String email, String password) async {
    if (password.length < 8) {
      throw Exception('Password must be at least 8 characters');
    }
    await Future<void>.delayed(const Duration(seconds: 1));
    final tok = 'tok_${email.hashCode}';
    await _store.saveToken(tok);
    _token = tok;
    signedIn = true;
    notifyListeners();
  }

  Future<void> logout() async {
    await _store.clear();
    _token = null;
    signedIn = false;
    notifyListeners();
  }
}
