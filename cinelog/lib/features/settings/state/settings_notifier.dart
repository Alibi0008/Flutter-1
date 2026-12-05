import 'package:cinelog/core/storage/prefs_store.dart';
import 'package:flutter/foundation.dart';

/// Persisted settings state: dark mode, default watchlist filter, profile avatar (R20, R32).
class SettingsNotifier extends ChangeNotifier {
  SettingsNotifier(this._prefs)
    : _isDarkMode = _prefs.isDarkMode,
      _defaultFilter = _prefs.defaultWatchlistFilter,
      _profilePhotoPath = _prefs.profilePhotoPath;

  final PrefsStore _prefs;

  bool _isDarkMode;
  String _defaultFilter;
  String? _profilePhotoPath;

  bool get isDarkMode => _isDarkMode;
  String get defaultFilter => _defaultFilter;
  String? get profilePhotoPath => _profilePhotoPath;

  Future<void> setDarkMode(bool enabled) async {
    _isDarkMode = enabled;
    await _prefs.setDarkMode(enabled);
    notifyListeners();
  }

  Future<void> setDefaultFilter(String wireValue) async {
    _defaultFilter = wireValue;
    await _prefs.setDefaultWatchlistFilter(wireValue);
    notifyListeners();
  }

  Future<void> setProfilePhotoPath(String? path) async {
    _profilePhotoPath = path;
    await _prefs.setProfilePhotoPath(path);
    notifyListeners();
  }
}
