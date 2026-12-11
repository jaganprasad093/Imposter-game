import '../../core/constants/word_bank.dart';
import '../../domain/entities/word_category.dart';

/// Provides built-in word lists from [WordBank].
class WordPackDataSource {
  const WordPackDataSource();

  List<String> getBuiltInWords({
    required WordCategory category,
    required GameDifficulty difficulty,
  }) {
    final Map<GameDifficulty, List<String>>? byDifficulty =
        WordBank.words[category];
    if (byDifficulty == null) {
      return const <String>[];
    }
    return byDifficulty[difficulty] ?? const <String>[];
  }
}
