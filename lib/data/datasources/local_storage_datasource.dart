import 'package:shared_preferences/shared_preferences.dart';

/// Thin wrapper around [SharedPreferences] for key-value JSON persistence.
class LocalStorageDataSource {
  LocalStorageDataSource(this._prefsFuture);

  final Future<SharedPreferences> _prefsFuture;

  Future<String?> getString(String key) async {
    final SharedPreferences prefs = await _prefsFuture;
    return prefs.getString(key);
  }

  Future<void> setString(String key, String value) async {
    final SharedPreferences prefs = await _prefsFuture;
    await prefs.setString(key, value);
  }

  Future<void> remove(String key) async {
    final SharedPreferences prefs = await _prefsFuture;
    await prefs.remove(key);
  }
}
