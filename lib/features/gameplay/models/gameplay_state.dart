import '../../../domain/entities/game_session.dart';
import '../../../domain/entities/player.dart';

/// Phase within the active gameplay screen.
enum GameplaySubPhase { givingClues, discussion }

/// Immutable UI state for the Gameplay & Discussion screen.
class GameplayState {
  const GameplayState({
    this.session,
    this.orderedActivePlayers = const <Player>[],
    this.currentClueRound = 1,
    this.currentTurnIndex = 0,
    this.turnRemainingSeconds = 30,
    this.discussionRemainingSeconds = 120,
    this.subPhase = GameplaySubPhase.givingClues,
    this.isPaused = false,
  });

  final GameSession? session;
  final List<Player> orderedActivePlayers;
  final int currentClueRound;
  final int currentTurnIndex;
  final int turnRemainingSeconds;
  final int discussionRemainingSeconds;
  final GameplaySubPhase subPhase;
  final bool isPaused;

  int get totalClueRounds => session?.config.clueRounds ?? 1;

  Player? get currentTurnPlayer {
    if (orderedActivePlayers.isEmpty ||
        currentTurnIndex < 0 ||
        currentTurnIndex >= orderedActivePlayers.length) {
      return null;
    }
    return orderedActivePlayers[currentTurnIndex];
  }

  int get totalClueTurns => orderedActivePlayers.length * totalClueRounds;

  int get completedClueTurns {
    if (subPhase == GameplaySubPhase.discussion) {
      return totalClueTurns;
    }
    return ((currentClueRound - 1) * orderedActivePlayers.length) +
        currentTurnIndex;
  }

  int get activeTimerSeconds => subPhase == GameplaySubPhase.givingClues
      ? turnRemainingSeconds
      : discussionRemainingSeconds;

  int get activeTimerTotalSeconds {
    if (session == null) {
      return 1;
    }
    return subPhase == GameplaySubPhase.givingClues
        ? session!.config.turnDurationSeconds
        : session!.config.discussionDurationSeconds;
  }

  GameplayState copyWith({
    GameSession? session,
    List<Player>? orderedActivePlayers,
    int? currentClueRound,
    int? currentTurnIndex,
    int? turnRemainingSeconds,
    int? discussionRemainingSeconds,
    GameplaySubPhase? subPhase,
    bool? isPaused,
  }) {
    return GameplayState(
      session: session ?? this.session,
      orderedActivePlayers: orderedActivePlayers ?? this.orderedActivePlayers,
      currentClueRound: currentClueRound ?? this.currentClueRound,
      currentTurnIndex: currentTurnIndex ?? this.currentTurnIndex,
      turnRemainingSeconds: turnRemainingSeconds ?? this.turnRemainingSeconds,
      discussionRemainingSeconds:
          discussionRemainingSeconds ?? this.discussionRemainingSeconds,
      subPhase: subPhase ?? this.subPhase,
      isPaused: isPaused ?? this.isPaused,
    );
  }
}
