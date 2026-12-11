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

/// Main landing screen: staggered entrance, orbiting emblem, rotating
/// tagline, CTA buttons, quick-start steps and arena stats.
class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen>
    with SingleTickerProviderStateMixin {
  static const List<String> _taglines = <String>[
    'One secret word.',
    'Hidden imposters.',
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
    _taglineTimer = Timer.periodic(const Duration(milliseconds: 2800), (_) {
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
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(22, 14, 22, 28),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    StaggeredReveal(
                      animate: animate,
                      offsetY: -16,
                      child: _buildTopBar(palette, textTheme),
                    ),
                    const SizedBox(height: 8),
                    StaggeredReveal(
                      animate: animate,
                      delay: delay(120),
                      duration: const Duration(milliseconds: 900),
                      offsetY: 0,
                      child: Center(child: _buildEmblem(palette, intensity)),
                    ),
                    const SizedBox(height: 4),
                    StaggeredReveal(
                      animate: animate,
                      delay: delay(300),
                      child: ShimmerTitle(
                        text: AppConstants.appName,
                        colors: <Color>[
                          palette.textPrimary,
                          palette.secondary,
                          palette.accentPink,
                          palette.textPrimary,
                        ],
                        style: textTheme.displayLarge?.copyWith(fontSize: 42),
                      ),
                    ),
                    const SizedBox(height: 10),
                    StaggeredReveal(
                      animate: animate,
                      delay: delay(420),
                      child: _buildTagline(palette, textTheme),
                    ),
                    const SizedBox(height: 28),
                    StaggeredReveal(
                      animate: animate,
                      delay: delay(540),
                      child: PulsingGlow(
                        color: palette.accentPink,
                        borderRadius: 22,
                        child: AnimatedGradientButton(
                          label: 'PLAY GAME',
                          icon: LucideIcons.play,
                          palette: palette,
                          height: 64,
                          borderRadius: 22,
                          onPressed: () {
                            _feedback(HapticType.medium);
                            context.push(AppRoutes.setup);
                          },
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    StaggeredReveal(
                      animate: animate,
                      delay: delay(650),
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
                    const SizedBox(height: 22),
                    StaggeredReveal(
                      animate: animate,
                      delay: delay(760),
                      child: _buildQuickSteps(palette, textTheme),
                    ),
                    const SizedBox(height: 22),
                    StaggeredReveal(
                      animate: animate,
                      delay: delay(870),
                      child: StatsSummaryCard(
                        palette: palette,
                        statistics: homeState.statistics,
                        isLoading: homeState.isLoading,
                        errorMessage: homeState.errorMessage,
                        onRetry: () =>
                            ref.read(homeViewModelProvider.notifier).refresh(),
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

  Widget _buildTopBar(AppPalette palette, TextTheme textTheme) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: <Widget>[
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: palette.surfaceElevated.withValues(alpha: 0.7),
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: palette.glassBorder),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Icon(LucideIcons.users, size: 14, color: palette.secondary),
              const SizedBox(width: 6),
              Text('PASS & PLAY', style: textTheme.labelSmall),
            ],
          ),
        ),
        PressableScale(
          onTap: () {
            _feedback(HapticType.light);
            context.push(AppRoutes.settings);
          },
          child: Tooltip(
            message: 'Settings',
            child: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: palette.surfaceElevated.withValues(alpha: 0.75),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: palette.glassBorder),
              ),
              child: Icon(
                LucideIcons.settings,
                size: 20,
                color: palette.textPrimary,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildEmblem(AppPalette palette, double intensity) {
    return SizedBox(
      width: 230,
      height: 230,
      child: Stack(
        alignment: Alignment.center,
        children: <Widget>[
          // Soft radial halo behind the emblem.
          Container(
            width: 230,
            height: 230,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: <Color>[
                  palette.primary.withValues(alpha: 0.28),
                  palette.primary.withValues(alpha: 0.0),
                ],
              ),
            ),
          ),
          OrbitRing(
            animation: _loop,
            size: 200,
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
                offset: Offset(0, math.sin(t * 4) * 5 * intensity),
                child: Transform.rotate(
                  angle: math.sin(t * 2) * 0.05 * intensity,
                  child: child,
                ),
              );
            },
            child: Hero(
              tag: 'imposter_emblem',
              child: PulsingGlow(
                color: palette.primary,
                borderRadius: 30,
                child: Container(
                  width: 88,
                  height: 88,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(30),
                    gradient: palette.primaryGradient,
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.28),
                      width: 1.5,
                    ),
                  ),
                  child: Icon(
                    LucideIcons.venetianMask,
                    size: 44,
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
      height: 26,
      child: ValueListenableBuilder<int>(
        valueListenable: _taglineIndex,
        builder: (BuildContext context, int index, Widget? _) {
          return AnimatedSwitcher(
            duration: const Duration(milliseconds: 450),
            transitionBuilder: (Widget child, Animation<double> anim) {
              return FadeTransition(
                opacity: anim,
                child: SlideTransition(
                  position: Tween<Offset>(
                    begin: const Offset(0, 0.5),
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
                color: palette.textPrimary.withValues(alpha: 0.85),
                letterSpacing: 0.4,
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildQuickSteps(AppPalette palette, TextTheme textTheme) {
    const List<(IconData, String)> steps = <(IconData, String)>[
      (LucideIcons.smartphone, 'Pass the phone'),
      (LucideIcons.eye, 'See your word'),
      (LucideIcons.search, 'Spot the imposter'),
    ];

    return GlassCard(
      palette: palette,
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 16),
      borderRadius: 20,
      child: Row(
        children: <Widget>[
          for (int i = 0; i < steps.length; i++) ...<Widget>[
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: palette.primary.withValues(alpha: 0.18),
                      border: Border.all(
                        color: palette.primary.withValues(alpha: 0.4),
                      ),
                    ),
                    child: Icon(
                      steps[i].$1,
                      size: 18,
                      color: palette.secondary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    steps[i].$2,
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    style: textTheme.labelSmall,
                  ),
                ],
              ),
            ),
            if (i < steps.length - 1)
              Icon(
                LucideIcons.chevronRight,
                size: 16,
                color: palette.textPrimary.withValues(alpha: 0.35),
              ),
          ],
        ],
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
