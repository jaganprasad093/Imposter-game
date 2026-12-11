import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../domain/entities/game_session.dart';
import '../../../domain/entities/player.dart';
import '../../../shared/animations/floating_particles_background.dart';
import '../../../shared/animations/pulsing_glow.dart';
import '../../../shared/widgets/animated_gradient_button.dart';
import '../../../shared/widgets/glass_card.dart';
import '../../../shared/widgets/neon_badge.dart';
import '../../../shared/widgets/status_view.dart';
import '../../settings/viewmodels/settings_viewmodel.dart';
import '../../voting/viewmodels/voting_viewmodel.dart';
import '../models/gameplay_state.dart';
import '../viewmodels/gameplay_viewmodel.dart';
import '../widgets/circular_timer_ring.dart';
import '../widgets/player_turn_carousel.dart';

/// Gameplay and discussion screen tracking turn order, timers, and progress without leaking roles.
class GameplayScreen extends ConsumerWidget {
  const GameplayScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppPalette palette = ref.watch(paletteProvider);
    final GameplayState state = ref.watch(gameplayViewModelProvider);
    final GameplayViewModel vm = ref.read(gameplayViewModelProvider.notifier);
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
            message: 'No active match in progress.',
            onRetry: () => context.go(AppRoutes.home),
          ),
        ),
      );
    }

    final bool isDiscussion = state.subPhase == GameplaySubPhase.discussion;
    final Player? speaker = state.currentTurnPlayer;
    final double clueProgress = state.totalClueTurns == 0
        ? 0
        : state.completedClueTurns / state.totalClueTurns;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: Text('ROUND ${session.roundNumber}'),
        automaticallyImplyLeading: false,
        actions: <Widget>[
          IconButton(
            tooltip: state.isPaused ? 'Resume Timer' : 'Pause Timer',
            icon: Icon(state.isPaused ? LucideIcons.play : LucideIcons.pause),
            onPressed: vm.togglePause,
          ),
        ],
      ),
      body: FloatingParticlesBackground(
        palette: palette,
        intensity: intensity,
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 22),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      spacing: 8,
                      runSpacing: 8,
                      children: <Widget>[
                        NeonBadge(
                          label: isDiscussion
                              ? 'OPEN DISCUSSION'
                              : 'CLUE ROUND ${state.currentClueRound}/${state.totalClueRounds}',
                          color: isDiscussion
                              ? palette.accentPink
                              : palette.secondary,
                          icon: isDiscussion
                              ? LucideIcons.messageSquare
                              : LucideIcons.mic,
                        ),
                        NeonBadge(
                          label: session.resolvedCategoryLabel.toUpperCase(),
                          color: palette.primary,
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(999),
                      child: LinearProgressIndicator(
                        value: clueProgress.clamp(0.0, 1.0),
                        minHeight: 5,
                        backgroundColor: palette.surfaceElevated,
                        valueColor: AlwaysStoppedAnimation<Color>(
                          palette.primary,
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),
                    GlassCard(
                      palette: palette,
                      padding: const EdgeInsets.all(20),
                      glowColor: isDiscussion
                          ? palette.accentPink
                          : palette.secondary,
                      child: Column(
                        children: <Widget>[
                          AnimatedSwitcher(
                            duration: const Duration(milliseconds: 280),
                            child: isDiscussion
                                ? Column(
                                    key: const ValueKey<String>('discussion'),
                                    children: <Widget>[
                                      Text(
                                        'WHO IS THE IMPOSTER?',
                                        style: Theme.of(
                                          context,
                                        ).textTheme.headlineMedium,
                                      ),
                                      const SizedBox(height: 6),
                                      Text(
                                        'Debate the clues and call out suspicious behavior before voting.',
                                        textAlign: TextAlign.center,
                                        style: Theme.of(
                                          context,
                                        ).textTheme.bodyMedium,
                                      ),
                                    ],
                                  )
                                : Column(
                                    key: ValueKey<String>(
                                      'turn_${speaker?.id}_${state.currentClueRound}',
                                    ),
                                    children: <Widget>[
                                      Text(
                                        'CURRENT SPEAKER',
                                        style: Theme.of(context)
                                            .textTheme
                                            .labelSmall
                                            ?.copyWith(
                                              color: palette.secondary,
                                            ),
                                      ),
                                      const SizedBox(height: 6),
                                      Text(
                                        speaker?.name ?? '',
                                        style: Theme.of(
                                          context,
                                        ).textTheme.displayMedium,
                                      ),
                                      const SizedBox(height: 6),
                                      Text(
                                        'Give a one-sentence or one-word verbal clue without giving away the secret word!',
                                        textAlign: TextAlign.center,
                                        style: Theme.of(
                                          context,
                                        ).textTheme.bodyMedium,
                                      ),
                                    ],
                                  ),
                          ),
                          const SizedBox(height: 20),
                          CircularTimerRing(
                            palette: palette,
                            remainingSeconds: state.activeTimerSeconds,
                            totalSeconds: state.activeTimerTotalSeconds,
                            subtitle: isDiscussion
                                ? 'Discussion'
                                : 'Clue Timer',
                            isPaused: state.isPaused,
                            size: 184,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),
                    Text(
                      'TURN ORDER (${state.orderedActivePlayers.length} ACTIVE)',
                      style: Theme.of(context).textTheme.labelSmall,
                    ),
                    const SizedBox(height: 10),
                    PlayerTurnCarousel(
                      palette: palette,
                      players: state.orderedActivePlayers,
                      activeIndex: state.currentTurnIndex,
                      isDiscussion: isDiscussion,
                    ),
                    const Spacer(),
                    if (!isDiscussion) ...<Widget>[
                      Row(
                        children: <Widget>[
                          Expanded(
                            child: GestureDetector(
                              onTap: vm.jumpToDiscussion,
                              child: GlassCard(
                                palette: palette,
                                padding: const EdgeInsets.symmetric(
                                  vertical: 16,
                                ),
                                borderRadius: 18,
                                child: Center(
                                  child: Text(
                                    'DISCUSSION',
                                    style: Theme.of(
                                      context,
                                    ).textTheme.labelLarge,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            flex: 2,
                            child: AnimatedGradientButton(
                              label: 'NEXT SPEAKER',
                              icon: LucideIcons.arrowRight,
                              palette: palette,
                              onPressed: vm.nextTurn,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                    ],
                    PulsingGlow(
                      color: palette.accentPink,
                      borderRadius: 20,
                      child: AnimatedGradientButton(
                        label: 'START VOTING',
                        icon: LucideIcons.vote,
                        palette: palette,
                        gradient: palette.imposterGradient,
                        glowColor: palette.accentPink,
                        onPressed: () {
                          vm.stopTimer();
                          ref
                              .read(votingViewModelProvider.notifier)
                              .syncFromRepository();
                          context.go(AppRoutes.voting);
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
