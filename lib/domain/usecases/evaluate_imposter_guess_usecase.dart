import '../../core/utils/word_matcher.dart';
import '../entities/game_session.dart';

/// Evaluates the caught Imposter's last-chance secret word guess.
class EvaluateImposterGuessUseCase {
  const EvaluateImposterGuessUseCase();

  GameSession call({required GameSession session, required String guess}) {
    final bool correct = WordMatcher.isMatch(
      guess: guess,
      secretWord: session.secretWord,
    );

    if (correct) {
      return session.copyWith(
        imposterGuess: guess.trim(),
        imposterGuessedCorrectly: true,
        winner: GameWinner.imposters,
        winReason:
            'Caught, but guessed "${session.secretWord}" to steal the victory!',
      );
    }

    return session.copyWith(
      imposterGuess: guess.trim(),
      imposterGuessedCorrectly: false,
      winner: GameWinner.crew,
      winReason:
          'Imposter eliminated and failed to guess "${session.secretWord}". Crewmates win!',
    );
  }
}
