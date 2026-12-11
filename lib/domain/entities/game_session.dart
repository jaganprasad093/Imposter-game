import 'game_config.dart';
import 'player.dart';
import 'vote_result.dart';

/// Winning faction at the conclusion of a match.
enum GameWinner { crew, imposters }

/// Complete immutable state of an active or finished Imposter match.
class GameSession {
  const GameSession({
    required this.sessionId,
    required this.config,
    required this.players,
    required this.turnOrderIds,
    required this.secretWord,
    required this.resolvedCategoryLabel,
    this.roundNumber = 1,
    this.lastVoteResult,
    this.lastEliminatedPlayer,
    this.imposterGuess,
    this.imposterGuessedCorrectly,
    this.winner,
    this.winReason,
    this.statsRecorded = false,
  });

  final String sessionId;
  final GameConfig config;
  final List<Player> players;
  final List<String> turnOrderIds;
  final String secretWord;
  final String resolvedCategoryLabel;
  final int roundNumber;
  final VoteResult? lastVoteResult;
  final Player? lastEliminatedPlayer;
  final String? imposterGuess;
  final bool? imposterGuessedCorrectly;
  final GameWinner? winner;
  final String? winReason;
  final bool statsRecorded;

  List<Player> get activePlayers =>
      players.where((Player p) => !p.isEliminated).toList();

  List<Player> get activeImposters =>
      players.where((Player p) => !p.isEliminated && p.isImposter).toList();

  List<Player> get activeCrewmates =>
      players.where((Player p) => !p.isEliminated && !p.isImposter).toList();

  List<Player> get allImposters =>
      players.where((Player p) => p.isImposter).toList();

  bool get isMatchOver => winner != null;

  /// Returns the role-aware display word: crewmates receive [secretWord]; imposters never do.
  String? secretWordForPlayer(String playerId) {
    final Player player = players.firstWhere((Player p) => p.id == playerId);
    return player.isImposter ? null : secretWord;
  }

  GameSession copyWith({
    String? sessionId,
    GameConfig? config,
    List<Player>? players,
    List<String>? turnOrderIds,
    String? secretWord,
    String? resolvedCategoryLabel,
    int? roundNumber,
    VoteResult? lastVoteResult,
    Player? lastEliminatedPlayer,
    String? imposterGuess,
    bool? imposterGuessedCorrectly,
    GameWinner? winner,
    String? winReason,
    bool? statsRecorded,
    bool clearRoundOutcome = false,
  }) {
    return GameSession(
      sessionId: sessionId ?? this.sessionId,
      config: config ?? this.config,
      players: players ?? this.players,
      turnOrderIds: turnOrderIds ?? this.turnOrderIds,
      secretWord: secretWord ?? this.secretWord,
      resolvedCategoryLabel:
          resolvedCategoryLabel ?? this.resolvedCategoryLabel,
      roundNumber: roundNumber ?? this.roundNumber,
      lastVoteResult: clearRoundOutcome
          ? null
          : (lastVoteResult ?? this.lastVoteResult),
      lastEliminatedPlayer: clearRoundOutcome
          ? null
          : (lastEliminatedPlayer ?? this.lastEliminatedPlayer),
      imposterGuess: clearRoundOutcome
          ? null
          : (imposterGuess ?? this.imposterGuess),
      imposterGuessedCorrectly: clearRoundOutcome
          ? null
          : (imposterGuessedCorrectly ?? this.imposterGuessedCorrectly),
      winner: clearRoundOutcome ? null : (winner ?? this.winner),
      winReason: clearRoundOutcome ? null : (winReason ?? this.winReason),
      statsRecorded: statsRecorded ?? this.statsRecorded,
    );
  }
}
