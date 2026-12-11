import '../../../domain/entities/game_settings.dart';

/// Immutable UI state for the Settings screen.
class SettingsState {
  const SettingsState({
    this.settings = const GameSettings(),
    this.isLoading = true,
    this.errorMessage,
    this.statsResetSuccess = false,
  });

  final GameSettings settings;
  final bool isLoading;
  final String? errorMessage;
  final bool statsResetSuccess;

  SettingsState copyWith({
    GameSettings? settings,
    bool? isLoading,
    String? errorMessage,
    bool clearError = false,
    bool? statsResetSuccess,
  }) {
    return SettingsState(
      settings: settings ?? this.settings,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      statsResetSuccess: statsResetSuccess ?? this.statsResetSuccess,
    );
  }
}
