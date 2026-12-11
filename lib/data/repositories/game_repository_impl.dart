import '../../domain/entities/game_session.dart';
import '../../domain/repositories/game_repository.dart';

/// In-memory repository holding the current active [GameSession].
class GameRepositoryImpl implements GameRepository {
  GameSession? _session;

  @override
  GameSession? get currentSession => _session;

  @override
  void saveSession(GameSession session) {
    _session = session;
  }

  @override
  void clearSession() {
    _session = null;
  }
}
