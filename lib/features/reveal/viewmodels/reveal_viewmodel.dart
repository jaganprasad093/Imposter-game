import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/services/audio_service.dart';
import '../../../core/services/haptic_service.dart';
import '../../../core/services/providers.dart';
import '../../../domain/entities/game_session.dart';
import '../../../domain/entities/player.dart';
import '../models/reveal_state.dart';

final NotifierProvider<RevealViewModel, RevealState> revealViewModelProvider =
    NotifierProvider<RevealViewModel, RevealState>(RevealViewModel.new);

/// ViewModel orchestrating private hold-to-reveal turns for each player.
class RevealViewModel extends Notifier<RevealState> {
  AudioService get _audio => ref.read(audioServiceProvider);
  HapticService get _haptics => ref.read(hapticServiceProvider);

  @override
  RevealState build() {
    final GameSession? session = ref
        .read(gameRepositoryProvider)
        .currentSession;
    return RevealState(session: session);
  }

  void syncFromRepository() {
    final GameSession? session = ref
        .read(gameRepositoryProvider)
        .currentSession;
    state = RevealState(session: session);
  }

  void beginHoldReveal() {
    final Player? player = state.currentPlayer;
    if (player == null || state.isRevealing || state.isPrivacyLockActive) {
      return;
    }
    _haptics.trigger(player.isImposter ? HapticType.heavy : HapticType.medium);
    _audio.playEffect(
      player.isImposter ? GameSound.imposterReveal : GameSound.reveal,
    );
    state = state.copyWith(isRevealing: true, hasCurrentPlayerRevealed: true);
  }

  void endHoldReveal() {
    if (!state.isRevealing) {
      return;
    }
    _haptics.trigger(HapticType.light);
    state = state.copyWith(isRevealing: false);
  }

  /// Marks the current player as having seen their secret and advances or finishes.
  ///
  /// Returns `true` when all players have viewed their roles and gameplay should begin.
  bool confirmAndAdvance() {
    final GameSession? session = state.session;
    final Player? current = state.currentPlayer;
    if (session == null ||
        current == null ||
        !state.hasCurrentPlayerRevealed ||
        state.isRevealing) {
      return false;
    }

    _haptics.trigger(HapticType.selection);
    _audio.playEffect(GameSound.tap);

    final List<Player> updatedPlayers = session.players.map((Player p) {
      if (p.id == current.id) {
        return p.copyWith(hasViewedRole: true);
      }
      return p;
    }).toList();

    final GameSession updatedSession = session.copyWith(
      players: updatedPlayers,
    );
    ref.read(gameRepositoryProvider).saveSession(updatedSession);

    if (state.isLastPlayer) {
      state = state.copyWith(session: updatedSession, isRevealing: false);
      return true;
    }

    state = state.copyWith(
      session: updatedSession,
      currentPlayerIndex: state.currentPlayerIndex + 1,
      isRevealing: false,
      hasCurrentPlayerRevealed: false,
      isPrivacyLockActive: true,
    );
    return false;
  }

  void unlockNextPlayerCard() {
    if (!state.isPrivacyLockActive) {
      return;
    }
    _haptics.trigger(HapticType.light);
    state = state.copyWith(isPrivacyLockActive: false);
  }
}
