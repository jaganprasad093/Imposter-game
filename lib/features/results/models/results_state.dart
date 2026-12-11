import '../../../domain/entities/game_session.dart';

/// Immutable UI state for the Results & Imposter Word Guess screen.
class ResultsState {
  const ResultsState({
    this.session,
    this.guessInput = '',
    this.isRecordingStats = false,
    this.errorMessage,
  });

  final GameSession? session;
  final String guessInput;
  final bool isRecordingStats;
  final String? errorMessage;

  bool get needsImposterGuess =>
      session != null &&
      session!.winner == null &&
      session!.lastEliminatedPlayer?.isImposter == true;

  bool get isMatchComplete => session != null && session!.winner != null;

  ResultsState copyWith({
    GameSession? session,
    String? guessInput,
    bool? isRecordingStats,
    String? errorMessage,
    bool clearError = false,
  }) {
    return ResultsState(
      session: session ?? this.session,
      guessInput: guessInput ?? this.guessInput,
      isRecordingStats: isRecordingStats ?? this.isRecordingStats,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}
