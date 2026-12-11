import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/services/audio_service.dart';
import '../../../core/services/haptic_service.dart';
import '../../../core/services/providers.dart';
import '../../../domain/entities/custom_word_pack.dart';
import '../../../domain/entities/game_session.dart';
import '../../home/viewmodels/home_viewmodel.dart';
import '../models/results_state.dart';

final NotifierProvider<ResultsViewModel, ResultsState>
resultsViewModelProvider = NotifierProvider<ResultsViewModel, ResultsState>(
  ResultsViewModel.new,
);

/// ViewModel handling final imposter word guessing, winner reveal, stats recording, and replay.
class ResultsViewModel extends Notifier<ResultsState> {
  AudioService get _audio => ref.read(audioServiceProvider);
  HapticService get _haptics => ref.read(hapticServiceProvider);

  @override
  ResultsState build() {
    final GameSession? session = ref
        .read(gameRepositoryProvider)
        .currentSession;
    return ResultsState(session: session);
  }

  Future<void> syncFromRepository() async {
    final GameSession? session = ref
        .read(gameRepositoryProvider)
        .currentSession;
    state = ResultsState(session: session);
    if (session != null && session.winner != null) {
      await _playOutcomeSound(session.winner!);
      await _recordStatsIfNeeded(session);
    }
  }

  void updateGuessInput(String value) {
    state = state.copyWith(guessInput: value, clearError: true);
  }

  Future<void> submitImposterGuess() async {
    final GameSession? session = state.session;
    if (session == null || state.needsImposterGuess == false) {
      return;
    }
    final String guess = state.guessInput.trim();
    if (guess.isEmpty) {
      await _haptics.trigger(HapticType.heavy);
      state = state.copyWith(errorMessage: 'Enter a guess before locking in.');
      return;
    }

    final GameSession evaluated = ref.read(
      evaluateImposterGuessUseCaseProvider,
    )(session: session, guess: guess);
    ref.read(gameRepositoryProvider).saveSession(evaluated);
    state = state.copyWith(session: evaluated, clearError: true);

    if (evaluated.winner != null) {
      await _haptics.trigger(HapticType.heavy);
      await _playOutcomeSound(evaluated.winner!);
      await _recordStatsIfNeeded(evaluated);
    }
  }

  Future<void> _playOutcomeSound(GameWinner winner) {
    return _audio.playEffect(
      winner == GameWinner.crew ? GameSound.victory : GameSound.defeat,
    );
  }

  Future<void> _recordStatsIfNeeded(GameSession session) async {
    if (session.statsRecorded || session.winner == null) {
      return;
    }
    state = state.copyWith(isRecordingStats: true);
    try {
      await ref.read(statisticsRepositoryProvider).recordMatchResult(session);
      final GameSession marked = session.copyWith(statsRecorded: true);
      ref.read(gameRepositoryProvider).saveSession(marked);
      await ref.read(homeViewModelProvider.notifier).refresh();
      state = state.copyWith(session: marked, isRecordingStats: false);
    } catch (_) {
      state = state.copyWith(isRecordingStats: false);
    }
  }

  /// Creates a brand new match using the same roster and configuration.
  Future<bool> playAgain() async {
    final GameSession? session = state.session;
    if (session == null) {
      return false;
    }
    final List<CustomWordPack> packs = await ref
        .read(wordPackRepositoryProvider)
        .loadCustomPacks();
    final CustomWordPack? customPack = packs
        .where(
          (CustomWordPack p) => p.id == session.config.selectedCustomPackId,
        )
        .firstOrNull;
    final GameSession fresh = ref.read(assignRolesAndWordUseCaseProvider)(
      config: session.config,
      customPack: customPack,
    );
    ref.read(gameRepositoryProvider).saveSession(fresh);
    await _haptics.trigger(HapticType.medium);
    await _audio.playEffect(GameSound.vote);
    return true;
  }
}
