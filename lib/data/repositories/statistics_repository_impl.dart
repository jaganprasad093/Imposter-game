import 'dart:convert';

import '../../domain/entities/game_session.dart';
import '../../domain/entities/game_statistics.dart';
import '../../domain/entities/player.dart';
import '../../domain/repositories/statistics_repository.dart';
import '../datasources/local_storage_datasource.dart';

/// Persists [GameStatistics] in local storage and updates per-player win tallies.
class StatisticsRepositoryImpl implements StatisticsRepository {
  StatisticsRepositoryImpl(this._storage);

  static const String _storageKey = 'imposter_party_stats_v1';
  final LocalStorageDataSource _storage;

  @override
  Future<GameStatistics> loadStatistics() async {
    final String? raw = await _storage.getString(_storageKey);
    if (raw == null || raw.isEmpty) {
      return const GameStatistics();
    }
    try {
      final Map<String, dynamic> decoded =
          jsonDecode(raw) as Map<String, dynamic>;
      return GameStatistics.fromJson(decoded);
    } catch (_) {
      return const GameStatistics();
    }
  }

  @override
  Future<GameStatistics> recordMatchResult(GameSession session) async {
    final GameWinner? winner = session.winner;
    if (winner == null) {
      return loadStatistics();
    }

    final GameStatistics current = await loadStatistics();
    final Map<String, int> updatedPlayerWins = Map<String, int>.from(
      current.playerWins,
    );

    for (final Player player in session.players) {
      final bool playerWon =
          (winner == GameWinner.imposters && player.isImposter) ||
          (winner == GameWinner.crew && !player.isImposter);
      if (playerWon) {
        updatedPlayerWins[player.name] =
            (updatedPlayerWins[player.name] ?? 0) + 1;
      }
    }

    final GameStatistics next = current.copyWith(
      totalGames: current.totalGames + 1,
      imposterWins:
          current.imposterWins + (winner == GameWinner.imposters ? 1 : 0),
      crewWins: current.crewWins + (winner == GameWinner.crew ? 1 : 0),
      playerWins: updatedPlayerWins,
    );

    await _storage.setString(_storageKey, jsonEncode(next.toJson()));
    return next;
  }

  @override
  Future<void> resetStatistics() async {
    await _storage.remove(_storageKey);
  }
}
