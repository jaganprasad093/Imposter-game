import '../entities/game_settings.dart';

/// Persists and retrieves user preferences.
abstract class SettingsRepository {
  Future<GameSettings> loadSettings();
  Future<void> saveSettings(GameSettings settings);
}
