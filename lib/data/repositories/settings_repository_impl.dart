import 'dart:convert';

import '../../domain/entities/game_settings.dart';
import '../../domain/repositories/settings_repository.dart';
import '../datasources/local_storage_datasource.dart';

/// Persists [GameSettings] in local storage.
class SettingsRepositoryImpl implements SettingsRepository {
  SettingsRepositoryImpl(this._storage);

  static const String _storageKey = 'imposter_party_settings_v1';
  final LocalStorageDataSource _storage;

  @override
  Future<GameSettings> loadSettings() async {
    final String? raw = await _storage.getString(_storageKey);
    if (raw == null || raw.isEmpty) {
      return const GameSettings();
    }
    try {
      final Map<String, dynamic> decoded =
          jsonDecode(raw) as Map<String, dynamic>;
      return GameSettings.fromJson(decoded);
    } catch (_) {
      return const GameSettings();
    }
  }

  @override
  Future<void> saveSettings(GameSettings settings) async {
    await _storage.setString(_storageKey, jsonEncode(settings.toJson()));
  }
}
