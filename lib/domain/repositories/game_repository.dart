import '../entities/game_session.dart';

/// Repository holding the active in-memory match session.
abstract class GameRepository {
  GameSession? get currentSession;
  void saveSession(GameSession session);
  void clearSession();
}
