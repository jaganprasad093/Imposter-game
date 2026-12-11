import '../entities/game_session.dart';
import '../entities/player.dart';
import '../entities/vote_result.dart';

/// Outcome step after applying a [VoteResult] to the current [GameSession].
enum PostVoteResolution {
  /// A tie occurred on the first ballot; run a tie-breaker revote.
  needsTieBreaker,

  /// All imposters were caught; give the final caught imposter a word-guess chance.
  needsImposterWordGuess,

  /// A player was eliminated, but the match continues to the next round.
  continueNextRound,

  /// The match has ended with a winner.
  matchFinished,
}

/// Applies voting results to [GameSession] and determines next game phase or winner.
class EvaluateEliminationAndWinnerUseCase {
  const EvaluateEliminationAndWinnerUseCase();

  ({GameSession session, PostVoteResolution resolution}) call({
    required GameSession session,
    required VoteResult voteResult,
  }) {
    if (voteResult.isTie) {
      if (!voteResult.isTieBreakRound) {
        return (
          session: session.copyWith(lastVoteResult: voteResult),
          resolution: PostVoteResolution.needsTieBreaker,
        );
      }
      // Second consecutive tie: deadlocked vote lets remaining imposters escape.
      return (
        session: session.copyWith(
          lastVoteResult: voteResult,
          winner: GameWinner.imposters,
          winReason: 'Deadlocked tie-breaker! The Imposters slipped away.',
        ),
        resolution: PostVoteResolution.matchFinished,
      );
    }

    final String eliminatedId = voteResult.eliminatedPlayerId!;
    final List<Player> updatedPlayers = session.players.map((Player p) {
      if (p.id == eliminatedId) {
        return p.copyWith(isEliminated: true);
      }
      return p;
    }).toList();

    final Player eliminatedPlayer = updatedPlayers.firstWhere(
      (Player p) => p.id == eliminatedId,
    );

    final GameSession updatedSession = session.copyWith(
      players: updatedPlayers,
      lastVoteResult: voteResult,
      lastEliminatedPlayer: eliminatedPlayer,
    );

    final int remainingImposters = updatedSession.activeImposters.length;
    final int remainingCrewmates = updatedSession.activeCrewmates.length;

    if (eliminatedPlayer.isImposter) {
      if (remainingImposters == 0) {
        // Special rule: caught imposter gets one final chance to guess the secret word.
        return (
          session: updatedSession,
          resolution: PostVoteResolution.needsImposterWordGuess,
        );
      }
      if (remainingCrewmates <= remainingImposters) {
        return (
          session: updatedSession.copyWith(
            winner: GameWinner.imposters,
            winReason: 'The remaining Imposters gained parity with the crew!',
          ),
          resolution: PostVoteResolution.matchFinished,
        );
      }
      return (
        session: updatedSession.copyWith(roundNumber: session.roundNumber + 1),
        resolution: PostVoteResolution.continueNextRound,
      );
    }

    // Eliminated an innocent crewmate.
    if (remainingCrewmates <= remainingImposters) {
      return (
        session: updatedSession.copyWith(
          winner: GameWinner.imposters,
          winReason:
              '${eliminatedPlayer.name} was innocent. Imposters outnumber or match the crew!',
        ),
        resolution: PostVoteResolution.matchFinished,
      );
    }

    return (
      session: updatedSession.copyWith(roundNumber: session.roundNumber + 1),
      resolution: PostVoteResolution.continueNextRound,
    );
  }
}
