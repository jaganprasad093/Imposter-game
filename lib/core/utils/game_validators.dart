import '../constants/app_constants.dart';

/// Pure validation helpers for game setup and player configuration.
abstract final class GameValidators {
  /// Returns the maximum allowed number of imposters for [playerCount].
  ///
  /// Normal players must always outnumber imposters at the start of a game.
  static int maxAllowedImposters(int playerCount) {
    if (playerCount < AppConstants.minPlayers) {
      return AppConstants.minImposters;
    }
    if (playerCount <= 5) {
      return 1;
    }
    if (playerCount <= 8) {
      return 2;
    }
    return AppConstants.maxImposters;
  }

  /// Validates that [playerCount] and [imposterCount] form a fair game.
  static String? validateCounts({
    required int playerCount,
    required int imposterCount,
  }) {
    if (playerCount < AppConstants.minPlayers ||
        playerCount > AppConstants.maxPlayers) {
      return 'Players must be between ${AppConstants.minPlayers} and ${AppConstants.maxPlayers}.';
    }
    final int maxImposters = maxAllowedImposters(playerCount);
    if (imposterCount < AppConstants.minImposters ||
        imposterCount > maxImposters) {
      return 'With $playerCount players, choose 1 to $maxImposters imposter${maxImposters > 1 ? 's' : ''}.';
    }
    if (imposterCount * 2 >= playerCount) {
      return 'Crewmates must outnumber imposters.';
    }
    return null;
  }

  /// Validates and normalizes player names, ensuring non-empty unique display names.
  static String? validatePlayerNames(List<String> names) {
    final Set<String> seen = <String>{};
    for (int i = 0; i < names.length; i++) {
      final String trimmed = names[i].trim();
      if (trimmed.isEmpty) {
        return 'Player ${i + 1} needs a name.';
      }
      final String normalized = trimmed.toLowerCase();
      if (!seen.add(normalized)) {
        return 'Player names must be unique ("$trimmed" is duplicated).';
      }
    }
    return null;
  }
}
