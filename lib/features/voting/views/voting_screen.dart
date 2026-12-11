import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../domain/entities/game_session.dart';
import '../../../domain/entities/player.dart';
import '../../../domain/usecases/evaluate_elimination_and_winner_usecase.dart';
import '../../../shared/animations/floating_particles_background.dart';
import '../../../shared/widgets/animated_gradient_button.dart';
import '../../../shared/widgets/glass_card.dart';
import '../../../shared/widgets/neon_badge.dart';
import '../../../shared/widgets/status_view.dart';
import '../../gameplay/viewmodels/gameplay_viewmodel.dart';
import '../../results/viewmodels/results_viewmodel.dart';
import '../../settings/viewmodels/settings_viewmodel.dart';
import '../models/voting_state.dart';
import '../viewmodels/voting_viewmodel.dart';
import '../widgets/vote_player_card.dart';
import '../widgets/vote_tally_overlay.dart';

/// Secret pass-and-play voting screen with tie-breaker and elimination reveal.
class VotingScreen extends ConsumerWidget {
  const VotingScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppPalette palette = ref.watch(paletteProvider);
    final VotingState state = ref.watch(votingViewModelProvider);
    final VotingViewModel vm = ref.read(votingViewModelProvider.notifier);
    final double intensity = ref.watch(
      settingsViewModelProvider.select(
        (s) => s.settings.animationIntensity.multiplier,
      ),
    );

    final GameSession? session = state.session;
    if (session == null) {
      return Scaffold(
        body: FloatingParticlesBackground(
          palette: palette,
          child: GameErrorView(
            palette: palette,
            message: 'No active voting session.',
            onRetry: () => context.go(AppRoutes.home),
          ),
        ),
      );
    }

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: Text(
          state.isTieBreakRound ? 'TIE-BREAKER VOTE' : 'ELIMINATION VOTE',
        ),
        automaticallyImplyLeading: false,
      ),
      body: FloatingParticlesBackground(
        palette: palette,
        intensity: intensity,
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 10, 20, 22),
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 300),
                  child: switch (state.phase) {
                    VotingPhase.passDevice => _PassVoterView(
                      key: ValueKey<String>(
                        'pass_${state.currentVoterIndex}_${state.isTieBreakRound}',
                      ),
                      palette: palette,
                      state: state,
                      onReady: vm.beginVoterTurn,
                    ),
                    VotingPhase.casting => _CastingView(
                      key: ValueKey<String>(
                        'cast_${state.currentVoterIndex}_${state.isTieBreakRound}',
                      ),
                      palette: palette,
                      state: state,
                      onSelect: vm.selectCandidate,
                      onConfirm: vm.confirmVote,
                    ),
                    VotingPhase.tally => _TallyView(
                      key: const ValueKey<String>('tally'),
                      palette: palette,
                      state: state,
                      onContinue: vm.proceedFromTally,
                    ),
                    VotingPhase.eliminatedReveal => _EliminatedRevealView(
                      key: const ValueKey<String>('elim'),
                      palette: palette,
                      state: state,
                      onContinue: () async {
                        final String nextRoute = vm.nextRouteAfterReveal();
                        if (nextRoute == AppRoutes.gameplay) {
                          ref
                              .read(gameplayViewModelProvider.notifier)
                              .startFromRepository();
                        } else {
                          await ref
                              .read(resultsViewModelProvider.notifier)
                              .syncFromRepository();
                        }
                        if (context.mounted) {
                          context.go(nextRoute);
                        }
                      },
                    ),
                  },
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _PassVoterView extends StatelessWidget {
  const _PassVoterView({
    super.key,
    required this.palette,
    required this.state,
    required this.onReady,
  });

  final AppPalette palette;
  final VotingState state;
  final VoidCallback onReady;

  @override
  Widget build(BuildContext context) {
    final Player? voter = state.currentVoter;
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Center(
          child: NeonBadge(
            label:
                'VOTER ${state.currentVoterIndex + 1} OF ${state.eligibleVoters.length}',
            color: palette.secondary,
          ),
        ),
        const SizedBox(height: 24),
        GlassCard(
          palette: palette,
          padding: const EdgeInsets.all(28),
          glowColor: palette.primary,
          child: Column(
            children: <Widget>[
              Icon(LucideIcons.shieldAlert, size: 52, color: palette.secondary),
              const SizedBox(height: 18),
              Text(
                'PASS TO ${voter?.name.toUpperCase() ?? ''}',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.headlineLarge,
              ),
              const SizedBox(height: 10),
              Text(
                state.isTieBreakRound
                    ? 'Tie-breaker revote! Keep your selection secret from other players.'
                    : 'Keep your ballot private. Tap below when only ${voter?.name ?? 'you'} can see the screen.',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ],
          ),
        ),
        const SizedBox(height: 28),
        AnimatedGradientButton(
          label: 'CAST MY VOTE',
          icon: LucideIcons.vote,
          palette: palette,
          onPressed: onReady,
        ),
      ],
    );
  }
}

class _CastingView extends StatelessWidget {
  const _CastingView({
    super.key,
    required this.palette,
    required this.state,
    required this.onSelect,
    required this.onConfirm,
  });

  final AppPalette palette;
  final VotingState state;
  final ValueChanged<String> onSelect;
  final VoidCallback onConfirm;

  @override
  Widget build(BuildContext context) {
    final Player? voter = state.currentVoter;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: <Widget>[
            NeonBadge(
              label: '${voter?.name ?? ''}\'S BALLOT',
              color: palette.accentPink,
            ),
            Text(
              '${state.currentVoterIndex + 1}/${state.eligibleVoters.length}',
              style: Theme.of(context).textTheme.labelLarge,
            ),
          ],
        ),
        const SizedBox(height: 12),
        Text(
          'Who is the Imposter?',
          style: Theme.of(context).textTheme.headlineMedium,
        ),
        const SizedBox(height: 4),
        Text(
          'Select one suspect to eliminate.',
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        const SizedBox(height: 16),
        Expanded(
          child: ListView.separated(
            itemCount: state.eligibleCandidates.length,
            separatorBuilder: (BuildContext context, int _) =>
                const SizedBox(height: 10),
            itemBuilder: (BuildContext context, int index) {
              final Player candidate = state.eligibleCandidates[index];
              return VotePlayerCard(
                player: candidate,
                palette: palette,
                isSelected: state.selectedTargetId == candidate.id,
                isSelf: candidate.id == voter?.id,
                onTap: () => onSelect(candidate.id),
              );
            },
          ),
        ),
        if (state.errorMessage != null) ...<Widget>[
          const SizedBox(height: 8),
          Text(
            state.errorMessage!,
            textAlign: TextAlign.center,
            style: Theme.of(
              context,
            ).textTheme.bodyMedium?.copyWith(color: palette.imposterRed),
          ),
        ],
        const SizedBox(height: 12),
        AnimatedGradientButton(
          label: 'LOCK IN VOTE',
          icon: LucideIcons.check,
          palette: palette,
          gradient: palette.imposterGradient,
          glowColor: palette.imposterRed,
          enabled: state.selectedTargetId != null,
          onPressed: onConfirm,
        ),
      ],
    );
  }
}

class _TallyView extends StatelessWidget {
  const _TallyView({
    super.key,
    required this.palette,
    required this.state,
    required this.onContinue,
  });

  final AppPalette palette;
  final VotingState state;
  final VoidCallback onContinue;

  @override
  Widget build(BuildContext context) {
    final bool needsTieBreak =
        state.resolution == PostVoteResolution.needsTieBreaker;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Expanded(
          child: SingleChildScrollView(
            child: VoteTallyOverlay(
              palette: palette,
              candidates: state.eligibleCandidates,
              voteResult: state.voteResult!,
            ),
          ),
        ),
        const SizedBox(height: 14),
        AnimatedGradientButton(
          label: needsTieBreak
              ? 'START TIE-BREAKER REVOTE'
              : 'REVEAL ELIMINATED PLAYER',
          icon: needsTieBreak ? LucideIcons.repeat : LucideIcons.eye,
          palette: palette,
          gradient: needsTieBreak
              ? palette.buttonGradient
              : palette.imposterGradient,
          onPressed: onContinue,
        ),
      ],
    );
  }
}

class _EliminatedRevealView extends StatelessWidget {
  const _EliminatedRevealView({
    super.key,
    required this.palette,
    required this.state,
    required this.onContinue,
  });

  final AppPalette palette;
  final VotingState state;
  final VoidCallback onContinue;

  @override
  Widget build(BuildContext context) {
    final Player? eliminated = state.session?.lastEliminatedPlayer;
    final bool isDeadlock = eliminated == null;
    final bool isImposter = eliminated?.isImposter ?? false;
    final Color accent = isDeadlock
        ? palette.warningAmber
        : (isImposter ? palette.crewGreen : palette.imposterRed);

    String buttonLabel = 'VIEW RESULTS';
    if (state.resolution == PostVoteResolution.continueNextRound) {
      buttonLabel = 'NEXT ROUND';
    } else if (state.resolution == PostVoteResolution.needsImposterWordGuess) {
      buttonLabel = 'IMPOSTER FINAL GUESS';
    }

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        TweenAnimationBuilder<double>(
          tween: Tween<double>(begin: 0.85, end: 1.0),
          duration: const Duration(milliseconds: 420),
          curve: Curves.easeOutBack,
          builder: (BuildContext context, double scale, Widget? child) {
            return Transform.scale(scale: scale, child: child);
          },
          child: GlassCard(
            palette: palette,
            padding: const EdgeInsets.all(28),
            borderColor: accent,
            glowColor: accent,
            child: Column(
              children: <Widget>[
                Icon(
                  isDeadlock
                      ? LucideIcons.scale
                      : (isImposter
                            ? LucideIcons.venetianMask
                            : LucideIcons.userX),
                  size: 58,
                  color: accent,
                ),
                const SizedBox(height: 18),
                Text(
                  isDeadlock
                      ? 'VOTE DEADLOCKED'
                      : '${eliminated.name.toUpperCase()} WAS VOTED OUT',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                const SizedBox(height: 10),
                NeonBadge(
                  label: isDeadlock
                      ? 'IMPOSTERS ESCAPED'
                      : (isImposter
                            ? 'WAS AN IMPOSTER!'
                            : 'WAS INNOCENT CREWMATE'),
                  color: accent,
                ),
                const SizedBox(height: 14),
                Text(
                  isDeadlock
                      ? 'The tie-breaker deadlocked. Remaining Imposters slip away!'
                      : (state.resolution ==
                                PostVoteResolution.needsImposterWordGuess
                            ? 'All Imposters were caught — but the caught Imposter gets one shot to guess the secret word!'
                            : (state.resolution ==
                                      PostVoteResolution.continueNextRound
                                  ? 'The match isn’t over yet! Remaining players continue to the next clue round.'
                                  : state.session?.winReason ?? '')),
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 28),
        AnimatedGradientButton(
          label: buttonLabel,
          icon: LucideIcons.arrowRight,
          palette: palette,
          onPressed: onContinue,
        ),
      ],
    );
  }
}
