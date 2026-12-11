import '../../../domain/entities/game_session.dart';
import '../../../domain/entities/player.dart';

/// Immutable UI state for the Secret Word Reveal pass-and-play flow.
class RevealState {
  const RevealState({
    this.session,
    this.currentPlayerIndex = 0,
    this.isRevealing = false,
    this.hasCurrentPlayerRevealed = false,
    this.isPrivacyLockActive = false,
  });

  final GameSession? session;
  final int currentPlayerIndex;
  final bool isRevealing;
  final bool hasCurrentPlayerRevealed;
  final bool isPrivacyLockActive;

  Player? get currentPlayer {
    final GameSession? active = session;
    if (active == null ||
        currentPlayerIndex < 0 ||
        currentPlayerIndex >= active.players.length) {
      return null;
    }
    return active.players[currentPlayerIndex];
  }

  int get totalPlayers => session?.players.length ?? 0;
  bool get isLastPlayer =>
      totalPlayers > 0 && currentPlayerIndex >= totalPlayers - 1;

  RevealState copyWith({
    GameSession? session,
    int? currentPlayerIndex,
    bool? isRevealing,
    bool? hasCurrentPlayerRevealed,
    bool? isPrivacyLockActive,
  }) {
    return RevealState(
      session: session ?? this.session,
      currentPlayerIndex: currentPlayerIndex ?? this.currentPlayerIndex,
      isRevealing: isRevealing ?? this.isRevealing,
      hasCurrentPlayerRevealed:
          hasCurrentPlayerRevealed ?? this.hasCurrentPlayerRevealed,
      isPrivacyLockActive: isPrivacyLockActive ?? this.isPrivacyLockActive,
    );
  }
}
