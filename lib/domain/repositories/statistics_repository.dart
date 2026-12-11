import '../entities/game_session.dart';
import '../entities/game_statistics.dart';

/// Persists and updates local party game statistics.
abstract class StatisticsRepository {
  Future<GameStatistics> loadStatistics();
  Future<GameStatistics> recordMatchResult(GameSession session);
  Future<void> resetStatistics();
}
