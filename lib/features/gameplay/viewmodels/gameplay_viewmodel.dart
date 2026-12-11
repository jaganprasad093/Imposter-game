import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/services/audio_service.dart';
import '../../../core/services/haptic_service.dart';
import '../../../core/services/providers.dart';
import '../../../domain/entities/game_session.dart';
import '../../../domain/entities/player.dart';
import '../models/gameplay_state.dart';

final NotifierProvider<GameplayViewModel, GameplayState>
gameplayViewModelProvider = NotifierProvider<GameplayViewModel, GameplayState>(
  GameplayViewModel.new,
);

/// ViewModel managing player turn rotation, clue rounds, and discussion timers.
class GameplayViewModel extends Notifier<GameplayState> {
  Timer? _timer;
  bool _timerRegistered = false;

  AudioService get _audio => ref.read(audioServiceProvider);
  HapticService get _haptics => ref.read(hapticServiceProvider);

  @override
  GameplayState build() {
    if (!_timerRegistered) {
      _timerRegistered = true;
      ref.onDispose(() {
        _timer?.cancel();
        _timer = null;
      });
    }
    final GameSession? session = ref
        .read(gameRepositoryProvider)
        .currentSession;
    return _initialStateFor(session);
  }

  GameplayState _initialStateFor(GameSession? session) {
    if (session == null) {
      return const GameplayState();
    }
    final Map<String, Player> byId = <String, Player>{
      for (final Player p in session.activePlayers) p.id: p,
    };
    final List<Player> ordered = session.turnOrderIds
        .where(byId.containsKey)
        .map((String id) => byId[id]!)
        .toList();

    return GameplayState(
      session: session,
      orderedActivePlayers: ordered,
      currentClueRound: 1,
      currentTurnIndex: 0,
      turnRemainingSeconds: session.config.turnDurationSeconds,
      discussionRemainingSeconds: session.config.discussionDurationSeconds,
      subPhase: GameplaySubPhase.givingClues,
      isPaused: false,
    );
  }

  void startFromRepository({bool startTimer = true}) {
    _timer?.cancel();
    final GameSession? session = ref
        .read(gameRepositoryProvider)
        .currentSession;
    state = _initialStateFor(session);
    if (startTimer && session != null) {
      _startTicking();
    }
  }

  void _startTicking() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => tick());
  }

  void stopTimer() {
    _timer?.cancel();
    _timer = null;
  }

  /// Exposed for deterministic timer unit testing.
  void tick() {
    if (state.isPaused || state.session == null) {
      return;
    }

    if (state.subPhase == GameplaySubPhase.givingClues) {
      if (state.turnRemainingSeconds > 1) {
        final int next = state.turnRemainingSeconds - 1;
        if (next <= 5) {
          _audio.playEffect(GameSound.tick);
        }
        state = state.copyWith(turnRemainingSeconds: next);
      } else {
        nextTurn(autoAdvance: true);
      }
      return;
    }

    if (state.discussionRemainingSeconds > 0) {
      final int next = state.discussionRemainingSeconds - 1;
      if (next <= 5 && next > 0) {
        _audio.playEffect(GameSound.tick);
      }
      state = state.copyWith(discussionRemainingSeconds: next);
      if (next == 0) {
        _haptics.trigger(HapticType.heavy);
      }
    }
  }

  void togglePause() {
    _haptics.trigger(HapticType.selection);
    state = state.copyWith(isPaused: !state.isPaused);
  }

  void nextTurn({bool autoAdvance = false}) {
    final GameSession? session = state.session;
    if (session == null || state.orderedActivePlayers.isEmpty) {
      return;
    }

    if (!autoAdvance) {
      _haptics.trigger(HapticType.light);
      _audio.playEffect(GameSound.tap);
    } else {
      _haptics.trigger(HapticType.medium);
    }

    if (state.subPhase == GameplaySubPhase.discussion) {
      return;
    }

    final int nextIndex = state.currentTurnIndex + 1;
    if (nextIndex < state.orderedActivePlayers.length) {
      state = state.copyWith(
        currentTurnIndex: nextIndex,
        turnRemainingSeconds: session.config.turnDurationSeconds,
      );
      return;
    }

    if (state.currentClueRound < state.totalClueRounds) {
      state = state.copyWith(
        currentClueRound: state.currentClueRound + 1,
        currentTurnIndex: 0,
        turnRemainingSeconds: session.config.turnDurationSeconds,
      );
      return;
    }

    jumpToDiscussion();
  }

  void jumpToDiscussion() {
    _haptics.trigger(HapticType.medium);
    _audio.playEffect(GameSound.vote);
    state = state.copyWith(
      subPhase: GameplaySubPhase.discussion,
      isPaused: false,
    );
  }
}
