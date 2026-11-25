import 'dart:convert';
import 'dart:io';

import 'package:path_provider/path_provider.dart';

import 'user.dart';

/// Persists the user list to Documents/users.json.
class UsersCache {
  Future<File> _file() async {
    final dir = await getApplicationDocumentsDirectory();
    return File('${dir.path}/users.json');
  }

  Future<void> save(List<User> users) async {
    final f = await _file();
    await f.writeAsString(jsonEncode([for (final u in users) u.toJson()]));
  }

  /// Returns null when the file does not exist yet.
  Future<List<User>?> load() async {
    final f = await _file();
    if (!f.existsSync()) return null;
    try {
      final raw = await f.readAsString();
      final list = jsonDecode(raw) as List<dynamic>;
      return list.map((e) => User.fromJson(e as Map<String, dynamic>)).toList();
    } catch (_) {
      return null;
    }
  }
}
