/// Persistent local match and player leaderboard statistics.
class GameStatistics {
  const GameStatistics({
    this.totalGames = 0,
    this.imposterWins = 0,
    this.crewWins = 0,
    this.playerWins = const <String, int>{},
  });

  final int totalGames;
  final int imposterWins;
  final int crewWins;
  final Map<String, int> playerWins;

  double get imposterWinRate =>
      totalGames == 0 ? 0.0 : (imposterWins / totalGames) * 100.0;

  double get crewWinRate =>
      totalGames == 0 ? 0.0 : (crewWins / totalGames) * 100.0;

  List<MapEntry<String, int>> get topPlayers {
    final List<MapEntry<String, int>> sorted = playerWins.entries.toList()
      ..sort(
        (MapEntry<String, int> a, MapEntry<String, int> b) =>
            b.value.compareTo(a.value),
      );
    return sorted;
  }

  GameStatistics copyWith({
    int? totalGames,
    int? imposterWins,
    int? crewWins,
    Map<String, int>? playerWins,
  }) {
    return GameStatistics(
      totalGames: totalGames ?? this.totalGames,
      imposterWins: imposterWins ?? this.imposterWins,
      crewWins: crewWins ?? this.crewWins,
      playerWins: playerWins ?? this.playerWins,
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'totalGames': totalGames,
      'imposterWins': imposterWins,
      'crewWins': crewWins,
      'playerWins': playerWins,
    };
  }

  factory GameStatistics.fromJson(Map<String, dynamic> json) {
    final Map<String, dynamic> rawMap =
        (json['playerWins'] as Map<String, dynamic>?) ?? <String, dynamic>{};
    return GameStatistics(
      totalGames: json['totalGames'] as int? ?? 0,
      imposterWins: json['imposterWins'] as int? ?? 0,
      crewWins: json['crewWins'] as int? ?? 0,
      playerWins: rawMap.map(
        (String k, dynamic v) => MapEntry<String, int>(k, (v as num).toInt()),
      ),
    );
  }
}
