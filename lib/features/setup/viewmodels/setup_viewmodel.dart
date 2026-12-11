import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/services/audio_service.dart';
import '../../../core/services/haptic_service.dart';
import '../../../core/services/providers.dart';
import '../../../core/utils/game_validators.dart';
import '../../../domain/entities/custom_word_pack.dart';
import '../../../domain/entities/game_config.dart';
import '../../../domain/entities/game_session.dart';
import '../../../domain/entities/word_category.dart';
import '../../../domain/repositories/word_pack_repository.dart';
import '../models/setup_state.dart';

final NotifierProvider<SetupViewModel, SetupState> setupViewModelProvider =
    NotifierProvider<SetupViewModel, SetupState>(SetupViewModel.new);

/// ViewModel handling player roster, categories, custom word packs, and match launch.
class SetupViewModel extends Notifier<SetupState> {
  WordPackRepository get _wordPackRepo => ref.read(wordPackRepositoryProvider);
  AudioService get _audio => ref.read(audioServiceProvider);
  HapticService get _haptics => ref.read(hapticServiceProvider);

  @override
  SetupState build() {
    Future<void>.microtask(loadCustomPacks);
    return SetupState.initial();
  }

  Future<void> loadCustomPacks() async {
    try {
      final List<CustomWordPack> packs = await _wordPackRepo.loadCustomPacks();
      final String? selectedId =
          state.selectedCustomPackId ??
          (packs.isNotEmpty ? packs.first.id : null);
      state = state.copyWith(
        customPacks: packs,
        selectedCustomPackId: selectedId,
        isLoadingPacks: false,
      );
    } catch (_) {
      state = state.copyWith(isLoadingPacks: false);
    }
  }

  void setPlayerCount(int count) {
    final int clampedCount = count.clamp(
      AppConstants.minPlayers,
      AppConstants.maxPlayers,
    );
    final List<String> updatedNames = List<String>.from(state.playerNames);

    while (updatedNames.length < clampedCount) {
      final int idx = updatedNames.length;
      final String fallback = idx < AppConstants.defaultPlayerNames.length
          ? AppConstants.defaultPlayerNames[idx]
          : 'Player ${idx + 1}';
      updatedNames.add(fallback);
    }
    while (updatedNames.length > clampedCount) {
      updatedNames.removeLast();
    }

    final int maxImposters = GameValidators.maxAllowedImposters(clampedCount);
    final int adjustedImposters = state.imposterCount.clamp(
      AppConstants.minImposters,
      maxImposters,
    );

    _haptics.trigger(HapticType.selection);
    _audio.playEffect(GameSound.tap);

    state = state.copyWith(
      playerNames: updatedNames,
      imposterCount: adjustedImposters,
      clearError: true,
    );
  }

  void updatePlayerName(int index, String name) {
    if (index < 0 || index >= state.playerNames.length) {
      return;
    }
    final List<String> updated = List<String>.from(state.playerNames);
    updated[index] = name;
    state = state.copyWith(playerNames: updated, clearError: true);
  }

  void setImposterCount(int count) {
    final int maxImposters = GameValidators.maxAllowedImposters(
      state.playerCount,
    );
    final int clamped = count.clamp(AppConstants.minImposters, maxImposters);
    _haptics.trigger(HapticType.selection);
    _audio.playEffect(GameSound.tap);
    state = state.copyWith(imposterCount: clamped, clearError: true);
  }

  void setCategory(WordCategory category) {
    _haptics.trigger(HapticType.selection);
    _audio.playEffect(GameSound.tap);
    state = state.copyWith(category: category, clearError: true);
  }

  void setDifficulty(GameDifficulty difficulty) {
    _haptics.trigger(HapticType.selection);
    _audio.playEffect(GameSound.tap);
    state = state.copyWith(difficulty: difficulty, clearError: true);
  }

  void setClueRounds(int rounds) {
    final int clamped = rounds.clamp(
      AppConstants.minClueRounds,
      AppConstants.maxClueRounds,
    );
    _haptics.trigger(HapticType.selection);
    _audio.playEffect(GameSound.tap);
    state = state.copyWith(clueRounds: clamped, clearError: true);
  }

  void selectCustomPack(String packId) {
    _haptics.trigger(HapticType.selection);
    state = state.copyWith(
      selectedCustomPackId: packId,
      category: WordCategory.custom,
      clearError: true,
    );
  }

  Future<void> saveCustomPack({
    String? id,
    required String name,
    required List<String> words,
  }) async {
    final List<String> cleanedWords = words
        .map((String w) => w.trim())
        .where((String w) => w.isNotEmpty)
        .toSet()
        .toList();
    final CustomWordPack pack = CustomWordPack(
      id: id ?? 'pack_${DateTime.now().microsecondsSinceEpoch}',
      name: name.trim().isEmpty ? 'Custom Pack' : name.trim(),
      words: cleanedWords,
    );
    await _wordPackRepo.saveCustomPack(pack);
    final List<CustomWordPack> packs = await _wordPackRepo.loadCustomPacks();
    state = state.copyWith(
      customPacks: packs,
      selectedCustomPackId: pack.id,
      category: WordCategory.custom,
      clearError: true,
    );
  }

  Future<void> deleteCustomPack(String packId) async {
    await _wordPackRepo.deleteCustomPack(packId);
    final List<CustomWordPack> packs = await _wordPackRepo.loadCustomPacks();
    final String? nextSelected = packs.isNotEmpty ? packs.first.id : null;
    state = state.copyWith(
      customPacks: packs,
      selectedCustomPackId: nextSelected,
      clearSelectedPack: nextSelected == null,
      category: packs.isEmpty && state.category == WordCategory.custom
          ? WordCategory.movies
          : state.category,
      clearError: true,
    );
  }

  /// Validates setup, generates a randomized [GameSession], and persists it in [GameRepository].
  bool startMatch() {
    final GameConfig config = state.toGameConfig();
    final String? error = ref.read(validateGameConfigUseCaseProvider)(
      config: config,
      selectedCustomPack: state.selectedCustomPack,
    );
    if (error != null) {
      _haptics.trigger(HapticType.heavy);
      state = state.copyWith(validationError: error);
      return false;
    }

    final GameSession session = ref.read(assignRolesAndWordUseCaseProvider)(
      config: config,
      customPack: state.selectedCustomPack,
    );
    ref.read(gameRepositoryProvider).saveSession(session);
    _haptics.trigger(HapticType.medium);
    _audio.playEffect(GameSound.vote);
    state = state.copyWith(clearError: true);
    return true;
  }
}
