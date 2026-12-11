import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:imposter_party/core/services/audio_service.dart';
import 'package:imposter_party/core/services/haptic_service.dart';
import 'package:imposter_party/core/services/providers.dart';
import 'package:imposter_party/core/theme/app_colors.dart';
import 'package:imposter_party/domain/entities/game_session.dart';
import 'package:imposter_party/domain/entities/game_settings.dart';
import 'package:imposter_party/domain/entities/player.dart';
import 'package:imposter_party/features/gameplay/models/gameplay_state.dart';
import 'package:imposter_party/features/gameplay/viewmodels/gameplay_viewmodel.dart';
import 'package:imposter_party/features/results/viewmodels/results_viewmodel.dart';
import 'package:imposter_party/features/reveal/viewmodels/reveal_viewmodel.dart';
import 'package:imposter_party/features/settings/viewmodels/settings_viewmodel.dart';
import 'package:imposter_party/features/setup/viewmodels/setup_viewmodel.dart';
import 'package:imposter_party/features/voting/models/voting_state.dart';
import 'package:imposter_party/features/voting/viewmodels/voting_viewmodel.dart';
import 'package:shared_preferences/shared_preferences.dart';

ProviderContainer _createTestContainer() {
  SharedPreferences.setMockInitialValues(<String, Object>{});
  return ProviderContainer(
    overrides: [
      audioServiceProvider.overrideWithValue(NoopAudioService()),
      hapticServiceProvider.overrideWithValue(NoopHapticService()),
    ],
  );
}

void main() {
  test('SetupViewModel validates and starts match into RevealViewModel', () {
    final ProviderContainer container = _createTestContainer();
    addTearDown(container.dispose);

    final SetupViewModel setupVm = container.read(
      setupViewModelProvider.notifier,
    );
    setupVm.setPlayerCount(5);
    expect(container.read(setupViewModelProvider).playerCount, 5);

    setupVm.updatePlayerName(1, 'Nova'); // Duplicate of index 0
    expect(setupVm.startMatch(), isFalse);
    expect(container.read(setupViewModelProvider).validationError, isNotNull);

    setupVm.updatePlayerName(1, 'Cipher');
    expect(setupVm.startMatch(), isTrue);

    final RevealViewModel revealVm = container.read(
      revealViewModelProvider.notifier,
    );
    revealVm.syncFromRepository();

    for (int i = 0; i < 5; i++) {
      if (i > 0) {
        revealVm.unlockNextPlayerCard();
      }
      revealVm.beginHoldReveal();
      expect(container.read(revealViewModelProvider).isRevealing, isTrue);
      revealVm.endHoldReveal();
      final bool done = revealVm.confirmAndAdvance();
      expect(done, i == 4);
    }
  });

  test('GameplayViewModel advances clue turns and enters discussion', () {
    final ProviderContainer container = _createTestContainer();
    addTearDown(container.dispose);

    final SetupViewModel setupVm = container.read(
      setupViewModelProvider.notifier,
    );
    setupVm.setPlayerCount(3);
    expect(setupVm.startMatch(), isTrue);

    final GameplayViewModel gameplayVm = container.read(
      gameplayViewModelProvider.notifier,
    );
    gameplayVm.startFromRepository(startTimer: false);

    expect(
      container.read(gameplayViewModelProvider).subPhase,
      GameplaySubPhase.givingClues,
    );
    gameplayVm.nextTurn();
    expect(container.read(gameplayViewModelProvider).currentTurnIndex, 1);
    gameplayVm.nextTurn();
    expect(container.read(gameplayViewModelProvider).currentTurnIndex, 2);
    gameplayVm.nextTurn();
    expect(
      container.read(gameplayViewModelProvider).subPhase,
      GameplaySubPhase.discussion,
    );
  });

  test(
    'VotingViewModel & ResultsViewModel complete match and record stats',
    () async {
      final ProviderContainer container = _createTestContainer();
      addTearDown(container.dispose);

      final SetupViewModel setupVm = container.read(
        setupViewModelProvider.notifier,
      );
      setupVm.setPlayerCount(4);
      expect(setupVm.startMatch(), isTrue);

      final GameSession session = container
          .read(gameRepositoryProvider)
          .currentSession!;
      final Player imposter = session.players.firstWhere(
        (Player p) => p.isImposter,
      );
      final Player crewTarget = session.players.firstWhere(
        (Player p) => !p.isImposter,
      );

      final VotingViewModel votingVm = container.read(
        votingViewModelProvider.notifier,
      );
      votingVm.syncFromRepository();

      for (int i = 0; i < 4; i++) {
        votingVm.beginVoterTurn();
        final Player voter = container
            .read(votingViewModelProvider)
            .currentVoter!;
        final String target = voter.id == imposter.id
            ? crewTarget.id
            : imposter.id;
        votingVm.selectCandidate(target);
        votingVm.confirmVote();
      }

      expect(container.read(votingViewModelProvider).phase, VotingPhase.tally);
      votingVm.proceedFromTally();
      expect(
        container.read(votingViewModelProvider).phase,
        VotingPhase.eliminatedReveal,
      );

      final ResultsViewModel resultsVm = container.read(
        resultsViewModelProvider.notifier,
      );
      await resultsVm.syncFromRepository();
      expect(
        container.read(resultsViewModelProvider).needsImposterGuess,
        isTrue,
      );

      resultsVm.updateGuessInput('wrong guess');
      await resultsVm.submitImposterGuess();

      final GameSession? finished = container
          .read(resultsViewModelProvider)
          .session;
      expect(finished?.winner, GameWinner.crew);

      final bool replayed = await resultsVm.playAgain();
      expect(replayed, isTrue);
      final GameSession? nextSession = container
          .read(gameRepositoryProvider)
          .currentSession;
      expect(nextSession?.sessionId, isNot(finished?.sessionId));
    },
  );

  test('SettingsViewModel updates preferences and persists values', () async {
    final ProviderContainer container = _createTestContainer();
    addTearDown(container.dispose);

    final SettingsViewModel settingsVm = container.read(
      settingsViewModelProvider.notifier,
    );
    await Future<void>.delayed(Duration.zero);

    await settingsVm.toggleSound(false);
    await settingsVm.setAnimationIntensity(AnimationIntensity.high);
    await settingsVm.setAccentTheme(AppAccentTheme.crimsonNoir);

    final GameSettings updated = container
        .read(settingsViewModelProvider)
        .settings;
    expect(updated.soundEnabled, isFalse);
    expect(updated.animationIntensity, AnimationIntensity.high);
    expect(updated.accentTheme, AppAccentTheme.crimsonNoir);
  });
}
