import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../domain/entities/game_session.dart';
import '../../../domain/entities/player.dart';
import '../../../shared/animations/floating_particles_background.dart';
import '../../../shared/widgets/animated_gradient_button.dart';
import '../../../shared/widgets/glass_card.dart';
import '../../../shared/widgets/neon_badge.dart';
import '../../../shared/widgets/status_view.dart';
import '../../gameplay/viewmodels/gameplay_viewmodel.dart';
import '../../settings/viewmodels/settings_viewmodel.dart';
import '../models/reveal_state.dart';
import '../viewmodels/reveal_viewmodel.dart';
import '../widgets/flip_secret_card.dart';

/// Pass-and-play secret word & role reveal screen with privacy lock transitions.
class SecretRevealScreen extends ConsumerWidget {
  const SecretRevealScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppPalette palette = ref.watch(paletteProvider);
    final RevealState state = ref.watch(revealViewModelProvider);
    final RevealViewModel vm = ref.read(revealViewModelProvider.notifier);
    final double intensity = ref.watch(
      settingsViewModelProvider.select(
        (s) => s.settings.animationIntensity.multiplier,
      ),
    );

    final GameSession? session = state.session;
    final Player? player = state.currentPlayer;

    if (session == null || player == null) {
      return Scaffold(
        body: FloatingParticlesBackground(
          palette: palette,
          child: GameErrorView(
            palette: palette,
            message: 'No active match session found.',
            onRetry: () => context.go(AppRoutes.setup),
          ),
        ),
      );
    }

    final String? visibleWord = session.secretWordForPlayer(player.id);

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text('SECRET BRIEFING'),
        automaticallyImplyLeading: false,
        actions: <Widget>[
          IconButton(
            tooltip: 'Back to Setup',
            icon: const Icon(LucideIcons.x),
            onPressed: () => context.go(AppRoutes.setup),
          ),
        ],
      ),
      body: FloatingParticlesBackground(
        palette: palette,
        intensity: intensity,
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(22, 10, 22, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      spacing: 8,
                      runSpacing: 8,
                      children: <Widget>[
                        NeonBadge(
                          label:
                              'PLAYER ${state.currentPlayerIndex + 1} OF ${state.totalPlayers}',
                          color: palette.secondary,
                        ),
                        NeonBadge(
                          label: session.resolvedCategoryLabel.toUpperCase(),
                          color: palette.primary,
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(999),
                      child: LinearProgressIndicator(
                        value:
                            (state.currentPlayerIndex + 1) / state.totalPlayers,
                        minHeight: 6,
                        backgroundColor: palette.surfaceElevated,
                        valueColor: AlwaysStoppedAnimation<Color>(
                          palette.secondary,
                        ),
                      ),
                    ),
                    const SizedBox(height: 22),
                    Text(
                      player.name,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.displayMedium,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      state.isPrivacyLockActive
                          ? 'Pass the device privately to ${player.name}'
                          : 'Hold the card below to inspect your role',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    const Spacer(),
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 280),
                      child: state.isPrivacyLockActive
                          ? GlassCard(
                              key: ValueKey<String>('lock_${player.id}'),
                              palette: palette,
                              padding: const EdgeInsets.all(28),
                              glowColor: palette.primary,
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: <Widget>[
                                  Icon(
                                    LucideIcons.eyeOff,
                                    size: 54,
                                    color: palette.secondary,
                                  ),
                                  const SizedBox(height: 18),
                                  Text(
                                    'EYES ONLY: ${player.name.toUpperCase()}',
                                    textAlign: TextAlign.center,
                                    style: Theme.of(
                                      context,
                                    ).textTheme.titleLarge,
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    'Previous player’s secret is wiped. Tap below when you are holding the phone.',
                                    textAlign: TextAlign.center,
                                    style: Theme.of(
                                      context,
                                    ).textTheme.bodyMedium,
                                  ),
                                  const SizedBox(height: 22),
                                  AnimatedGradientButton(
                                    label: 'I AM ${player.name.toUpperCase()}',
                                    icon: LucideIcons.lockOpen,
                                    palette: palette,
                                    onPressed: vm.unlockNextPlayerCard,
                                  ),
                                ],
                              ),
                            )
                          : FlipSecretCard(
                              key: ValueKey<String>('card_${player.id}'),
                              palette: palette,
                              playerName: player.name,
                              categoryLabel: session.resolvedCategoryLabel,
                              isImposter: player.isImposter,
                              secretWord: visibleWord,
                              isRevealing: state.isRevealing,
                              hasRevealedOnce: state.hasCurrentPlayerRevealed,
                              onRevealStart: vm.beginHoldReveal,
                              onRevealEnd: vm.endHoldReveal,
                            ),
                    ),
                    const Spacer(),
                    AnimatedGradientButton(
                      label: state.isLastPlayer
                          ? 'START CLUE ROUND'
                          : 'HIDE & PASS DEVICE',
                      icon: state.isLastPlayer
                          ? LucideIcons.play
                          : LucideIcons.arrowRight,
                      palette: palette,
                      enabled:
                          !state.isPrivacyLockActive &&
                          state.hasCurrentPlayerRevealed &&
                          !state.isRevealing,
                      onPressed: () {
                        final bool allDone = vm.confirmAndAdvance();
                        if (allDone) {
                          ref
                              .read(gameplayViewModelProvider.notifier)
                              .startFromRepository();
                          context.go(AppRoutes.gameplay);
                        }
                      },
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
