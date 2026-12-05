import 'package:cinelog/core/api/api_exception.dart';
import 'package:cinelog/core/storage/prefs_store.dart';
import 'package:cinelog/features/auth/data/auth_repository.dart';
import 'package:flutter/foundation.dart';

/// Feature state for onboarding and authentication gating (R17, F2, F3).
class AuthNotifier extends ChangeNotifier {
  AuthNotifier(
    this._repository,
    this._prefs, {
    bool initialAuthenticated = false,
  }) : _isAuthenticated = initialAuthenticated,
       _hasSeenOnboarding = _prefs.hasSeenOnboarding;

  final AuthRepository _repository;
  final PrefsStore _prefs;

  bool _isAuthenticated;
  bool _hasSeenOnboarding;
  bool _isSubmitting = false;
  ApiException? _error;
  bool _disposed = false;

  bool get isAuthenticated => _isAuthenticated;
  bool get hasSeenOnboarding => _hasSeenOnboarding;
  bool get isSubmitting => _isSubmitting;
  ApiException? get error => _error;

  Future<void> restoreSession() async {
    final token = await _repository.restoreToken();
    _isAuthenticated = token != null && token.isNotEmpty;
    _safeNotify();
  }

  Future<void> completeOnboarding() async {
    _hasSeenOnboarding = true;
    await _prefs.setHasSeenOnboarding(true);
    _safeNotify();
  }

  Future<bool> signIn({required String email, required String password}) async {
    if (_isSubmitting) {
      return false;
    }
    _isSubmitting = true;
    _error = null;
    _safeNotify();
    try {
      await _repository.signIn(email: email, password: password);
      _isAuthenticated = true;
      return true;
    } on ApiException catch (e) {
      _error = e;
      return false;
    } finally {
      _isSubmitting = false;
      _safeNotify();
    }
  }

  Future<void> signOut() async {
    await _repository.signOut();
    _isAuthenticated = false;
    _error = null;
    _safeNotify();
  }

  Future<void> handleUnauthorized() async {
    await _repository.signOut();
    _isAuthenticated = false;
    _error = const UnauthorizedException();
    _safeNotify();
  }

  void _safeNotify() {
    if (!_disposed) {
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
