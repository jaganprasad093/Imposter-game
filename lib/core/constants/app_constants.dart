/// Application-wide numeric and string constants for Imposter Party.
abstract final class AppConstants {
  static const String appName = 'IMPOSTER';
  static const String appTagline = 'BLUFF • DEDUCE • SURVIVE';

  static const int minPlayers = 3;
  static const int maxPlayers = 12;
  static const int minImposters = 1;
  static const int maxImposters = 3;
  static const int minClueRounds = 1;
  static const int maxClueRounds = 3;

  static const int defaultTurnDurationSeconds = 30;
  static const int defaultDiscussionDurationSeconds = 120;

  static const Duration splashDuration = Duration(milliseconds: 2200);
  static const Duration holdRevealDuration = Duration(milliseconds: 450);

  static const List<String> defaultPlayerNames = <String>[
    'Nova',
    'Cipher',
    'Vex',
    'Echo',
    'Orion',
    'Kairo',
    'Lyra',
    'Zeph',
    'Nyx',
    'Pulse',
    'Soren',
    'Astra',
  ];
}
