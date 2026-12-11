/// Normalizes and compares an imposter's secret word guess against the true word.
abstract final class WordMatcher {
  static String normalize(String input) {
    return input
        .trim()
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9\s]'), '')
        .replaceAll(RegExp(r'\s+'), ' ');
  }

  /// Returns true if [guess] matches [secretWord] after normalization.
  static bool isMatch({required String guess, required String secretWord}) {
    final String normalizedGuess = normalize(guess);
    final String normalizedSecret = normalize(secretWord);
    if (normalizedGuess.isEmpty || normalizedSecret.isEmpty) {
      return false;
    }
    return normalizedGuess == normalizedSecret;
  }
}
