// UserService - stores and retrieves the user's name locally using Hive.
// Uses a plain Box<dynamic> so no adapter/codegen is needed.
import 'package:hive_flutter/hive_flutter.dart';

class UserService {
  static const String _boxName = 'settings';
  static const String _usernameKey = 'username';

  /// Open the settings box. Called once from HiveService.init().
  static Future<void> openBox() async {
    if (!Hive.isBoxOpen(_boxName)) {
      await Hive.openBox(_boxName);
    }
  }

  static Box get _box => Hive.box(_boxName);

  /// Returns the saved username, or null if not set yet.
  static String? getUsername() {
    final value = _box.get(_usernameKey);
    if (value == null || (value as String).trim().isEmpty) return null;
    return value as String;
  }

  /// Returns true when a username has already been saved.
  static bool get hasUsername => getUsername() != null;

  /// Persist the username locally.
  static Future<void> saveUsername(String name) async {
    await _box.put(_usernameKey, name.trim());
  }
}
