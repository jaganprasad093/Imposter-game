import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/services/audio_service.dart';
import '../../../core/services/haptic_service.dart';
import '../../../core/services/providers.dart';
import '../../../core/theme/app_colors.dart';
import '../../../domain/entities/game_settings.dart';
import '../../../domain/repositories/settings_repository.dart';
import '../../../domain/repositories/statistics_repository.dart';
import '../../home/viewmodels/home_viewmodel.dart';
import '../models/settings_state.dart';

final NotifierProvider<SettingsViewModel, SettingsState>
settingsViewModelProvider = NotifierProvider<SettingsViewModel, SettingsState>(
  SettingsViewModel.new,
);

final Provider<AppPalette> paletteProvider = Provider<AppPalette>((Ref ref) {
  final AppAccentTheme preset = ref.watch(
    settingsViewModelProvider.select(
      (SettingsState s) => s.settings.accentTheme,
    ),
  );
  return AppPalette.fromPreset(preset);
});

/// ViewModel managing user preferences, audio/haptics toggles, and stats reset.
class SettingsViewModel extends Notifier<SettingsState> {
  SettingsRepository get _settingsRepo => ref.read(settingsRepositoryProvider);
  StatisticsRepository get _statsRepo => ref.read(statisticsRepositoryProvider);
  AudioService get _audio => ref.read(audioServiceProvider);
  HapticService get _haptics => ref.read(hapticServiceProvider);

  @override
  SettingsState build() {
    Future<void>.microtask(_load);
    return const SettingsState();
  }

  Future<void> _load() async {
    try {
      final GameSettings loaded = await _settingsRepo.loadSettings();
      await _applyHardwareSettings(loaded);
      state = state.copyWith(
        settings: loaded,
        isLoading: false,
        clearError: true,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Could not load settings: $e',
      );
    }
  }

  Future<void> _applyHardwareSettings(GameSettings settings) async {
    _haptics.setEnabled(settings.hapticsEnabled);
    await _audio.setSoundEnabled(settings.soundEnabled);
    await _audio.setMusicEnabled(settings.musicEnabled);
  }

  Future<void> _update(GameSettings next) async {
    state = state.copyWith(
      settings: next,
      clearError: true,
      statsResetSuccess: false,
    );
    await _applyHardwareSettings(next);
    try {
      await _settingsRepo.saveSettings(next);
    } catch (e) {
      state = state.copyWith(errorMessage: 'Failed to save settings: $e');
    }
  }

  Future<void> toggleSound(bool value) async {
    await _haptics.trigger(HapticType.selection);
    await _update(state.settings.copyWith(soundEnabled: value));
    if (value) {
      await _audio.playEffect(GameSound.tap);
    }
  }

  Future<void> toggleHaptics(bool value) async {
    await _update(state.settings.copyWith(hapticsEnabled: value));
    if (value) {
      await _haptics.trigger(HapticType.medium);
    }
    await _audio.playEffect(GameSound.tap);
  }

  Future<void> toggleMusic(bool value) async {
    await _haptics.trigger(HapticType.selection);
    await _update(state.settings.copyWith(musicEnabled: value));
  }

  Future<void> setAnimationIntensity(AnimationIntensity intensity) async {
    await _haptics.trigger(HapticType.selection);
    await _audio.playEffect(GameSound.tap);
    await _update(state.settings.copyWith(animationIntensity: intensity));
  }

  Future<void> setAccentTheme(AppAccentTheme preset) async {
    await _haptics.trigger(HapticType.selection);
    await _audio.playEffect(GameSound.tap);
    await _update(state.settings.copyWith(accentTheme: preset));
  }

  Future<void> resetStatistics() async {
    try {
      await _haptics.trigger(HapticType.heavy);
      await _statsRepo.resetStatistics();
      await ref.read(homeViewModelProvider.notifier).refresh();
      state = state.copyWith(statsResetSuccess: true, clearError: true);
    } catch (e) {
      state = state.copyWith(errorMessage: 'Failed to reset statistics: $e');
    }
  }

  void clearResetFlag() {
    if (state.statsResetSuccess) {
      state = state.copyWith(statsResetSuccess: false);
    }
  }
}
