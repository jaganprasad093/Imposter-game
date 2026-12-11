import '../../core/constants/app_constants.dart';
import 'word_category.dart';

/// Immutable match configuration selected on the Setup screen.
class GameConfig {
  const GameConfig({
    required this.playerNames,
    required this.imposterCount,
    required this.category,
    required this.difficulty,
    this.clueRounds = 1,
    this.turnDurationSeconds = AppConstants.defaultTurnDurationSeconds,
    this.discussionDurationSeconds =
        AppConstants.defaultDiscussionDurationSeconds,
    this.selectedCustomPackId,
  });

  final List<String> playerNames;
  final int imposterCount;
  final WordCategory category;
  final GameDifficulty difficulty;
  final int clueRounds;
  final int turnDurationSeconds;
  final int discussionDurationSeconds;
  final String? selectedCustomPackId;

  int get playerCount => playerNames.length;

  GameConfig copyWith({
    List<String>? playerNames,
    int? imposterCount,
    WordCategory? category,
    GameDifficulty? difficulty,
    int? clueRounds,
    int? turnDurationSeconds,
    int? discussionDurationSeconds,
    String? selectedCustomPackId,
    bool clearCustomPack = false,
  }) {
    return GameConfig(
      playerNames: playerNames ?? this.playerNames,
      imposterCount: imposterCount ?? this.imposterCount,
      category: category ?? this.category,
      difficulty: difficulty ?? this.difficulty,
      clueRounds: clueRounds ?? this.clueRounds,
      turnDurationSeconds: turnDurationSeconds ?? this.turnDurationSeconds,
      discussionDurationSeconds:
          discussionDurationSeconds ?? this.discussionDurationSeconds,
      selectedCustomPackId: clearCustomPack
          ? null
          : (selectedCustomPackId ?? this.selectedCustomPackId),
    );
  }
}
