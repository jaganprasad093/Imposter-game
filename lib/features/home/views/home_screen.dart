import 'dart:async';
import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:imposter_party/features/home/widgets/Pressable_scale.dart';
import 'package:imposter_party/features/home/widgets/orbit_ring.dart';
import 'package:imposter_party/features/home/widgets/staggered_reveal.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/constants/app_routes.dart';
import '../../../core/services/audio_service.dart';
import '../../../core/services/haptic_service.dart';
import '../../../core/services/providers.dart';
import '../../../core/theme/app_colors.dart';
import '../../../shared/animations/floating_particles_background.dart';
import '../../../shared/animations/pulsing_glow.dart';
import '../../../shared/animations/shimmer_title.dart';
import '../../../shared/widgets/animated_gradient_button.dart';
import '../../../shared/widgets/glass_card.dart';
import '../../settings/viewmodels/settings_viewmodel.dart';
import '../models/home_state.dart';
import '../viewmodels/home_viewmodel.dart';
import '../widgets/how_to_play_sheet.dart';
import '../widgets/stats_summary_card.dart';

/// Main landing screen with staggered entrance, orbiting emblem, rotating
/// tagline, primary actions, and arena statistics.
class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen>
    with SingleTickerProviderStateMixin {
  static const List<String> _taglines = <String>[
    'One secret word. Hidden imposters.',
    'Drop a clue. Read the room.',
    'Trust nobody at the table.',
  ];

  late final AnimationController _loop;
  final ValueNotifier<int> _taglineIndex = ValueNotifier<int>(0);
  Timer? _taglineTimer;

  @override
  void initState() {
    super.initState();
    _loop = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 8),
    )..repeat();
    _taglineTimer = Timer.periodic(const Duration(milliseconds: 3000), (_) {
      if (mounted) {
        _taglineIndex.value = (_taglineIndex.value + 1) % _taglines.length;
      }
    });
  }

  @override
  void dispose() {
    _taglineTimer?.cancel();
    _taglineIndex.dispose();
    _loop.dispose();
    super.dispose();
  }

  void _feedback(HapticType type) {
    ref.read(hapticServiceProvider).trigger(type);
    ref.read(audioServiceProvider).playEffect(GameSound.tap);
  }

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = ref.watch(paletteProvider);
    final HomeState homeState = ref.watch(homeViewModelProvider);
    final bool soundEnabled = ref.watch(
      settingsViewModelProvider.select((s) => s.settings.soundEnabled),
    );
    final double intensity = ref.watch(
      settingsViewModelProvider.select(
        (s) => s.settings.animationIntensity.multiplier,
      ),
    );
    final bool animate = intensity > 0;
    final TextTheme textTheme = Theme.of(context).textTheme;

    Duration delay(int ms) => Duration(milliseconds: ms);

    return Scaffold(
      body: FloatingParticlesBackground(
        palette: palette,
        intensity: intensity,
        child: SafeArea(
          child: LayoutBuilder(
            builder: (BuildContext context, BoxConstraints constraints) {
              return SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(22, 14, 22, 24),
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minHeight: math.max(0, constraints.maxHeight - 38),
                  ),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 520),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: <Widget>[
                          StaggeredReveal(
                            animate: animate,
                            offsetY: -12,
                            child: _buildTopBar(
                              palette,
                              textTheme,
                              soundEnabled,
                            ),
                          ),
                          const SizedBox(height: 16),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: <Widget>[
                              StaggeredReveal(
                                animate: animate,
                                delay: delay(80),
                                duration: const Duration(milliseconds: 750),
                                offsetY: 0,
                                child: Center(
                                  child: _buildEmblem(palette, intensity),
                                ),
                              ),
                              const SizedBox(height: 10),
                              StaggeredReveal(
                                animate: animate,
                                delay: delay(180),
                                child: ShimmerTitle(
                                  text: AppConstants.appName,
                                  colors: <Color>[
                                    palette.textPrimary,
                                    palette.secondary,
                                    palette.primary,
                                    palette.textPrimary,
                                  ],
                                  style: textTheme.displayLarge?.copyWith(
                                    fontSize: 40,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 8),
                              StaggeredReveal(
                                animate: animate,
                                delay: delay(260),
                                child: _buildTagline(palette, textTheme),
                              ),
                              const SizedBox(height: 28),
                              StaggeredReveal(
                                animate: animate,
                                delay: delay(340),
                                child: PulsingGlow(
                                  color: palette.primary,
                                  borderRadius: 22,
                                  child: AnimatedGradientButton(
                                    label: 'PLAY GAME',
                                    icon: LucideIcons.play,
                                    palette: palette,
                                    height: 62,
                                    borderRadius: 22,
                                    onPressed: () {
                                      _feedback(HapticType.medium);
                                      context.push(AppRoutes.setup);
                                    },
                                  ),
                                ),
                              ),
                              const SizedBox(height: 12),
                              StaggeredReveal(
                                animate: animate,
                                delay: delay(420),
                                child: Row(
                                  children: <Widget>[
                                    Expanded(
                                      child: _ActionCard(
                                        palette: palette,
                                        icon: LucideIcons.bookOpen,
                                        iconColor: palette.secondary,
                                        label: 'HOW TO PLAY',
                                        onTap: () {
                                          _feedback(HapticType.light);
                                          HowToPlaySheet.show(context, palette);
                                        },
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: _ActionCard(
                                        palette: palette,
                                        icon: LucideIcons.slidersHorizontal,
                                        iconColor: palette.primary,
                                        label: 'SETTINGS',
                                        onTap: () {
                                          _feedback(HapticType.light);
                                          context.push(AppRoutes.settings);
                                        },
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 22),
                          StaggeredReveal(
                            animate: animate,
                            delay: delay(500),
                            child: StatsSummaryCard(
                              palette: palette,
                              statistics: homeState.statistics,
                              isLoading: homeState.isLoading,
                              errorMessage: homeState.errorMessage,
                              onRetry: () => ref
                                  .read(homeViewModelProvider.notifier)
                                  .refresh(),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildTopBar(
    AppPalette palette,
    TextTheme textTheme,
    bool soundEnabled,
  ) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: <Widget>[
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
          decoration: BoxDecoration(
            color: palette.surfaceElevated.withValues(alpha: 0.72),
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: palette.glassBorder),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Icon(LucideIcons.users, size: 14, color: palette.secondary),
              const SizedBox(width: 7),
              Text(
                'PASS & PLAY • ${AppConstants.minPlayers}–${AppConstants.maxPlayers} PLAYERS',
                style: textTheme.labelSmall,
              ),
            ],
          ),
        ),
        PressableScale(
          onTap: () => ref
              .read(settingsViewModelProvider.notifier)
              .toggleSound(!soundEnabled),
          child: Tooltip(
            message: soundEnabled ? 'Mute sound' : 'Unmute sound',
            child: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: palette.surfaceElevated.withValues(alpha: 0.75),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: palette.glassBorder),
              ),
              child: Icon(
                soundEnabled ? LucideIcons.volume2 : LucideIcons.volumeX,
                size: 19,
                color: soundEnabled
                    ? palette.textPrimary
                    : palette.textSecondary,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildEmblem(AppPalette palette, double intensity) {
    return SizedBox(
      width: 204,
      height: 204,
      child: Stack(
        alignment: Alignment.center,
        children: <Widget>[
          // Soft radial halo behind the emblem.
          Container(
            width: 204,
            height: 204,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: <Color>[
                  palette.primary.withValues(alpha: 0.24),
                  palette.primary.withValues(alpha: 0.0),
                ],
              ),
            ),
          ),
          OrbitRing(
            animation: _loop,
            size: 178,
            ringColor: palette.secondary,
            crewColor: palette.textPrimary,
            imposterColor: palette.accentPink,
          ),
          AnimatedBuilder(
            animation: _loop,
            builder: (BuildContext context, Widget? child) {
              final double t = _loop.value * 2 * math.pi;
              // Integer multiples of the loop keep the motion seamless.
              return Transform.translate(
                offset: Offset(0, math.sin(t * 4) * 4 * intensity),
                child: Transform.rotate(
                  angle: math.sin(t * 2) * 0.04 * intensity,
                  child: child,
                ),
              );
            },
            child: Hero(
              tag: 'imposter_emblem',
              child: PulsingGlow(
                color: palette.primary,
                borderRadius: 28,
                child: Container(
                  width: 82,
                  height: 82,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(28),
                    gradient: palette.primaryGradient,
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.24),
                      width: 1.5,
                    ),
                  ),
                  child: Icon(
                    LucideIcons.venetianMask,
                    size: 40,
                    color: palette.textPrimary,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTagline(AppPalette palette, TextTheme textTheme) {
    return SizedBox(
      height: 24,
      child: ValueListenableBuilder<int>(
        valueListenable: _taglineIndex,
        builder: (BuildContext context, int index, Widget? _) {
          return AnimatedSwitcher(
            duration: const Duration(milliseconds: 420),
            transitionBuilder: (Widget child, Animation<double> anim) {
              return FadeTransition(
                opacity: anim,
                child: SlideTransition(
                  position: Tween<Offset>(
                    begin: const Offset(0, 0.45),
                    end: Offset.zero,
                  ).animate(anim),
                  child: child,
                ),
              );
            },
            child: Text(
              _taglines[index],
              key: ValueKey<int>(index),
              textAlign: TextAlign.center,
              style: textTheme.bodyMedium?.copyWith(
                color: palette.textPrimary.withValues(alpha: 0.82),
                letterSpacing: 0.3,
              ),
            ),
          );
        },
      ),
    );
  }
}

class _ActionCard extends StatelessWidget {
  const _ActionCard({
    required this.palette,
    required this.icon,
    required this.iconColor,
    required this.label,
    required this.onTap,
  });

  final AppPalette palette;
  final IconData icon;
  final Color iconColor;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return PressableScale(
      onTap: onTap,
      child: GlassCard(
        palette: palette,
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 16),
        borderRadius: 18,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            Container(
              padding: const EdgeInsets.all(7),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: iconColor.withValues(alpha: 0.16),
              ),
              child: Icon(icon, size: 16, color: iconColor),
            ),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(
                  context,
                ).textTheme.labelLarge?.copyWith(fontSize: 13),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
