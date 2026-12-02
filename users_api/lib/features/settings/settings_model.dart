import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsModel extends ChangeNotifier {
  SettingsModel(
    this._prefs, {
    required this._dark,
    this._city,
    this._debugHost,
  });

  final SharedPreferencesAsync _prefs;
  bool _dark;
  String? _city;
  String? _debugHost;

  bool get dark => _dark;
  String? get city => _city;
  String? get debugHost => _debugHost;

  Future<void> setDark(bool v) async {
    _dark = v;
    notifyListeners(); // screen updates immediately
    await _prefs.setBool('darkMode', v); // disk write in background
  }

  Future<void> setCity(String? c) async {
    _city = c;
    notifyListeners();
    if (c == null) {
      await _prefs.remove('cityFilter');
    } else {
      await _prefs.setString('cityFilter', c);
    }
  }

  Future<void> setDebugHost(String? host) async {
    final trimmed = host?.trim();
    _debugHost = (trimmed == null || trimmed.isEmpty) ? null : trimmed;
    notifyListeners();
    if (_debugHost == null) {
      await _prefs.remove('debugApiHost');
    } else {
      await _prefs.setString('debugApiHost', _debugHost!);
    }
  }
}
