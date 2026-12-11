import '../../core/constants/app_constants.dart';
import '../../core/utils/game_validators.dart';
import '../entities/custom_word_pack.dart';
import '../entities/game_config.dart';
import '../entities/word_category.dart';

/// Validates a [GameConfig] before starting a match.
class ValidateGameConfigUseCase {
  const ValidateGameConfigUseCase();

  String? call({
    required GameConfig config,
    CustomWordPack? selectedCustomPack,
  }) {
    final String? countError = GameValidators.validateCounts(
      playerCount: config.playerCount,
      imposterCount: config.imposterCount,
    );
    if (countError != null) {
      return countError;
    }

    final String? nameError = GameValidators.validatePlayerNames(
      config.playerNames,
    );
    if (nameError != null) {
      return nameError;
    }

    if (config.clueRounds < AppConstants.minClueRounds ||
        config.clueRounds > AppConstants.maxClueRounds) {
      return 'Clue rounds must be between ${AppConstants.minClueRounds} and ${AppConstants.maxClueRounds}.';
    }

    if (config.category == WordCategory.custom) {
      if (selectedCustomPack == null) {
        return 'Select or create a custom word pack first.';
      }
      if (selectedCustomPack.words.isEmpty) {
        return 'The selected custom word pack has no words.';
      }
    }

    return null;
  }
}
