import '../../../core/constants/app_constants.dart';
import '../../../domain/entities/custom_word_pack.dart';
import '../../../domain/entities/game_config.dart';
import '../../../domain/entities/word_category.dart';

/// Immutable UI state for the Game Setup screen.
class SetupState {
  const SetupState({
    required this.playerNames,
    this.imposterCount = 1,
    this.category = WordCategory.movies,
    this.difficulty = GameDifficulty.medium,
    this.clueRounds = 1,
    this.customPacks = const <CustomWordPack>[],
    this.selectedCustomPackId,
    this.isLoadingPacks = true,
    this.validationError,
  });

  factory SetupState.initial() {
    return SetupState(
      playerNames: List<String>.generate(4, AppConstants.defaultPlayerName),
    );
  }

  final List<String> playerNames;
  final int imposterCount;
  final WordCategory category;
  final GameDifficulty difficulty;
  final int clueRounds;
  final List<CustomWordPack> customPacks;
  final String? selectedCustomPackId;
  final bool isLoadingPacks;
  final String? validationError;

  int get playerCount => playerNames.length;

  CustomWordPack? get selectedCustomPack {
    if (selectedCustomPackId == null) {
      return null;
    }
    for (final CustomWordPack pack in customPacks) {
      if (pack.id == selectedCustomPackId) {
        return pack;
      }
    }
    return null;
  }

  GameConfig toGameConfig() {
    return GameConfig(
      playerNames: playerNames,
      imposterCount: imposterCount,
      category: category,
      difficulty: difficulty,
      clueRounds: clueRounds,
      turnDurationSeconds: difficulty.defaultTurnSeconds,
      discussionDurationSeconds: difficulty.defaultDiscussionSeconds,
      selectedCustomPackId: selectedCustomPackId,
    );
  }

  SetupState copyWith({
    List<String>? playerNames,
    int? imposterCount,
    WordCategory? category,
    GameDifficulty? difficulty,
    int? clueRounds,
    List<CustomWordPack>? customPacks,
    String? selectedCustomPackId,
    bool clearSelectedPack = false,
    bool? isLoadingPacks,
    String? validationError,
    bool clearError = false,
  }) {
    return SetupState(
      playerNames: playerNames ?? this.playerNames,
      imposterCount: imposterCount ?? this.imposterCount,
      category: category ?? this.category,
      difficulty: difficulty ?? this.difficulty,
      clueRounds: clueRounds ?? this.clueRounds,
      customPacks: customPacks ?? this.customPacks,
      selectedCustomPackId: clearSelectedPack
          ? null
          : (selectedCustomPackId ?? this.selectedCustomPackId),
      isLoadingPacks: isLoadingPacks ?? this.isLoadingPacks,
      validationError: clearError
          ? null
          : (validationError ?? this.validationError),
    );
  }
}
