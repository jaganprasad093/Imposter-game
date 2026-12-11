import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../domain/entities/game_session.dart';
import '../../../shared/animations/confetti_overlay.dart';
import '../../../shared/animations/floating_particles_background.dart';
import '../../../shared/animations/pulsing_glow.dart';
import '../../../shared/animations/shimmer_title.dart';
import '../../../shared/widgets/animated_gradient_button.dart';
import '../../../shared/widgets/glass_card.dart';
import '../../../shared/widgets/neon_badge.dart';
import '../../../shared/widgets/status_view.dart';
import '../../reveal/viewmodels/reveal_viewmodel.dart';
import '../../settings/viewmodels/settings_viewmodel.dart';
import '../models/results_state.dart';
import '../viewmodels/results_viewmodel.dart';
import '../widgets/imposter_guess_card.dart';
import '../widgets/role_reveal_grid.dart';

/// Dramatic match outcome screen with imposter guess twist, confetti, and role reveals.
class ResultsScreen extends ConsumerWidget {
  const ResultsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppPalette palette = ref.watch(paletteProvider);
    final ResultsState state = ref.watch(resultsViewModelProvider);
    final ResultsViewModel vm = ref.read(resultsViewModelProvider.notifier);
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
            message: 'No completed match data found.',
            onRetry: () => context.go(AppRoutes.home),
          ),
        ),
      );
    }

    final bool crewWon = session.winner == GameWinner.crew;
    final List<Color> confettiColors = crewWon
        ? <Color>[palette.crewGreen, palette.secondary, palette.primary]
        : <Color>[
            palette.imposterRed,
            palette.accentPink,
            palette.warningAmber,
          ];

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text('MATCH RESULTS'),
        automaticallyImplyLeading: false,
      ),
      body: FloatingParticlesBackground(
        palette: palette,
        intensity: intensity,
        child: Stack(
          fit: StackFit.expand,
          children: <Widget>[
            SafeArea(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 560),
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
                    child: state.needsImposterGuess
                        ? ImposterGuessCard(
                            palette: palette,
                            imposterName:
                                session.lastEliminatedPlayer?.name ??
                                'Imposter',
                            categoryLabel: session.resolvedCategoryLabel,
                            errorMessage: state.errorMessage,
                            onChanged: vm.updateGuessInput,
                            onSubmit: vm.submitImposterGuess,
                          )
                        : Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: <Widget>[
                              TweenAnimationBuilder<double>(
                                tween: Tween<double>(begin: 0.86, end: 1),
                                duration: const Duration(milliseconds: 450),
                                curve: Curves.easeOutBack,
                                builder:
                                    (
                                      BuildContext context,
                                      double scale,
                                      Widget? child,
                                    ) {
                                      return Transform.scale(
                                        scale: scale,
                                        child: child,
                                      );
                                    },
                                child: GlassCard(
                                  palette: palette,
                                  padding: const EdgeInsets.all(24),
                                  borderColor: crewWon
                                      ? palette.crewGreen
                                      : palette.imposterRed,
                                  glowColor: crewWon
                                      ? palette.crewGreen
                                      : palette.imposterRed,
                                  child: Column(
                                    children: <Widget>[
                                      Icon(
                                        crewWon
                                            ? LucideIcons.trophy
                                            : LucideIcons.venetianMask,
                                        size: 54,
                                        color: crewWon
                                            ? palette.crewGreen
                                            : palette.imposterRed,
                                      ),
                                      const SizedBox(height: 14),
                                      ShimmerTitle(
                                        text: crewWon
                                            ? 'CREWMATES WIN!'
                                            : 'IMPOSTERS WIN!',
                                        colors: crewWon
                                            ? <Color>[
                                                palette.crewGreen,
                                                palette.secondary,
                                                palette.textPrimary,
                                              ]
                                            : <Color>[
                                                palette.imposterRed,
                                                palette.accentPink,
                                                palette.warningAmber,
                                              ],
                                        style: Theme.of(context)
                                            .textTheme
                                            .displayMedium
                                            ?.copyWith(fontSize: 28),
                                      ),
                                      const SizedBox(height: 10),
                                      Text(
                                        session.winReason ?? '',
                                        textAlign: TextAlign.center,
                                        style: Theme.of(
                                          context,
                                        ).textTheme.bodyMedium,
                                      ),
                                      const SizedBox(height: 18),
                                      Container(
                                        width: double.infinity,
                                        padding: const EdgeInsets.all(16),
                                        decoration: BoxDecoration(
                                          borderRadius: BorderRadius.circular(
                                            18,
                                          ),
                                          color: palette.backgroundDeep
                                              .withValues(alpha: 0.65),
                                          border: Border.all(
                                            color: palette.secondary.withValues(
                                              alpha: 0.4,
                                            ),
                                          ),
                                        ),
                                        child: Column(
                                          children: <Widget>[
                                            NeonBadge(
                                              label:
                                                  'SECRET WORD • ${session.resolvedCategoryLabel.toUpperCase()}',
                                              color: palette.secondary,
                                            ),
                                            const SizedBox(height: 10),
                                            Text(
                                              session.secretWord,
                                              style: Theme.of(context)
                                                  .textTheme
                                                  .headlineLarge
                                                  ?.copyWith(
                                                    color: palette.textPrimary,
                                                  ),
                                            ),
                                            if (session.imposterGuess !=
                                                null) ...<Widget>[
                                              const SizedBox(height: 6),
                                              Text(
                                                'Imposter guessed: "${session.imposterGuess}"',
                                                style: Theme.of(
                                                  context,
                                                ).textTheme.bodyMedium,
                                              ),
                                            ],
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              const SizedBox(height: 22),
                              Text(
                                'PLAYER IDENTITIES',
                                style: Theme.of(context).textTheme.labelSmall,
                              ),
                              const SizedBox(height: 10),
                              RoleRevealGrid(
                                palette: palette,
                                players: session.players,
                              ),
                              const SizedBox(height: 18),
                              PulsingGlow(
                                color: palette.primary,
                                borderRadius: 20,
                                child: AnimatedGradientButton(
                                  label: 'PLAY AGAIN',
                                  icon: LucideIcons.rotateCcw,
                                  palette: palette,
                                  onPressed: () async {
                                    final bool started = await vm.playAgain();
                                    if (started && context.mounted) {
                                      ref
                                          .read(
                                            revealViewModelProvider.notifier,
                                          )
                                          .syncFromRepository();
                                      context.go(AppRoutes.reveal);
                                    }
                                  },
                                ),
                              ),
                              const SizedBox(height: 12),
                              GestureDetector(
                                onTap: () => context.go(AppRoutes.home),
                                child: GlassCard(
                                  palette: palette,
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 16,
                                  ),
                                  borderRadius: 18,
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: <Widget>[
                                      Icon(
                                        LucideIcons.house,
                                        size: 18,
                                        color: palette.secondary,
                                      ),
                                      const SizedBox(width: 8),
                                      Text(
                                        'BACK TO HOME',
                                        style: Theme.of(
                                          context,
                                        ).textTheme.labelLarge,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                  ),
                ),
              ),
            ),
            if (state.isMatchComplete)
              ConfettiOverlay(colors: confettiColors, active: true),
          ],
        ),
      ),
    );
  }
}
