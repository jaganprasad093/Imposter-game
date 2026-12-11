import '../entities/custom_word_pack.dart';
import '../entities/word_category.dart';

/// Provides built-in word lists and persisted custom word packs.
abstract class WordPackRepository {
  List<String> getBuiltInWords({
    required WordCategory category,
    required GameDifficulty difficulty,
  });

  Future<List<CustomWordPack>> loadCustomPacks();
  Future<void> saveCustomPack(CustomWordPack pack);
  Future<void> deleteCustomPack(String packId);
}
