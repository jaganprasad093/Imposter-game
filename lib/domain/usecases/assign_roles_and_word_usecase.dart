import 'dart:math';

import '../entities/custom_word_pack.dart';
import '../entities/game_config.dart';
import '../entities/game_session.dart';
import '../entities/player.dart';
import '../entities/word_category.dart';
import '../repositories/word_pack_repository.dart';

/// Creates a new [GameSession] with randomly assigned imposters, secret word, and clue turn order.
class AssignRolesAndWordUseCase {
  AssignRolesAndWordUseCase({
    required WordPackRepository wordPackRepository,
    Random? random,
  }) : _wordPackRepository = wordPackRepository,
       _random = random ?? Random();

  final WordPackRepository _wordPackRepository;
  final Random _random;

  GameSession call({required GameConfig config, CustomWordPack? customPack}) {
    final ({String word, String categoryLabel}) wordSelection = _pickSecretWord(
      config: config,
      customPack: customPack,
    );

    // Shuffle player indices to guarantee unique imposter selection without duplicates.
    final List<int> indices = List<int>.generate(
      config.playerCount,
      (int i) => i,
    )..shuffle(_random);
    final Set<int> imposterIndices = indices.take(config.imposterCount).toSet();

    final List<Player> players = List<Player>.generate(config.playerCount, (
      int i,
    ) {
      return Player(
        id: 'player_$i',
        name: config.playerNames[i].trim(),
        isImposter: imposterIndices.contains(i),
        colorIndex: i,
      );
    });

    final List<String> turnOrderIds = players.map((Player p) => p.id).toList()
      ..shuffle(_random);

    return GameSession(
      sessionId: DateTime.now().microsecondsSinceEpoch.toString(),
      config: config,
      players: players,
      turnOrderIds: turnOrderIds,
      secretWord: wordSelection.word,
      resolvedCategoryLabel: wordSelection.categoryLabel,
    );
  }

  ({String word, String categoryLabel}) _pickSecretWord({
    required GameConfig config,
    CustomWordPack? customPack,
  }) {
    if (config.category == WordCategory.custom &&
        customPack != null &&
        customPack.words.isNotEmpty) {
      final List<String> pool = customPack.words
          .map((String w) => w.trim())
          .where((String w) => w.isNotEmpty)
          .toList();
      if (pool.isNotEmpty) {
        return (
          word: pool[_random.nextInt(pool.length)],
          categoryLabel: 'Custom: ${customPack.name}',
        );
      }
    }

    final WordCategory targetCategory;
    if (config.category == WordCategory.random ||
        config.category == WordCategory.custom) {
      final List<WordCategory> standard = WordCategory.standardCategories;
      targetCategory = standard[_random.nextInt(standard.length)];
    } else {
      targetCategory = config.category;
    }

    final List<String> words = _wordPackRepository.getBuiltInWords(
      category: targetCategory,
      difficulty: config.difficulty,
    );
    if (words.isEmpty) {
      throw StateError(
        'No words available for ${targetCategory.label} (${config.difficulty.label}).',
      );
    }

    return (
      word: words[_random.nextInt(words.length)],
      categoryLabel: targetCategory.label,
    );
  }
}
