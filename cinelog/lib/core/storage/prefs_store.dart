import 'package:shared_preferences/shared_preferences.dart';

/// Non-sensitive user preferences loaded before [runApp] (R20, R32).
class PrefsStore {
  const PrefsStore(this._prefs);

  static const String _darkModeKey = 'cinelog_dark_mode';
  static const String _defaultFilterKey = 'cinelog_default_filter';
  static const String _onboardingKey = 'cinelog_seen_onboarding';
  static const String _photoPathKey = 'cinelog_profile_photo_path';

  final SharedPreferences _prefs;

  bool get isDarkMode => _prefs.getBool(_darkModeKey) ?? true;

  Future<void> setDarkMode(bool value) => _prefs.setBool(_darkModeKey, value);

  String get defaultWatchlistFilter =>
      _prefs.getString(_defaultFilterKey) ?? 'all';

  Future<void> setDefaultWatchlistFilter(String value) =>
      _prefs.setString(_defaultFilterKey, value);

  bool get hasSeenOnboarding => _prefs.getBool(_onboardingKey) ?? false;

  Future<void> setHasSeenOnboarding(bool value) =>
      _prefs.setBool(_onboardingKey, value);

  String? get profilePhotoPath => _prefs.getString(_photoPathKey);

  Future<void> setProfilePhotoPath(String? path) {
    if (path == null) {
      return _prefs.remove(_photoPathKey);
    }
    return _prefs.setString(_photoPathKey, path);
  }
}
