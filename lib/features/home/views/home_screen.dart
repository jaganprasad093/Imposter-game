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

/// Main landing screen: top utility bar, orbiting emblem, rotating
/// tagline, primary CTA, rules entry, and arena stats.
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
    final bool soundEnabled = ref.watch(
      settingsViewModelProvider.select((s) => s.settings.soundEnabled),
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
                padding: const EdgeInsets.fromLTRB(22, 14, 22, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    StaggeredReveal(
                      animate: animate,
                      offsetY: -16,
                      child: _buildTopBar(palette, textTheme, soundEnabled),
                    ),
                    const SizedBox(height: 14),
                    StaggeredReveal(
                      animate: animate,
                      delay: delay(100),
                      duration: const Duration(milliseconds: 850),
                      offsetY: 0,
                      child: Center(child: _buildEmblem(palette, intensity)),
                    ),
                    const SizedBox(height: 6),
                    StaggeredReveal(
                      animate: animate,
                      delay: delay(260),
                      child: ShimmerTitle(
                        text: AppConstants.appName,
                        colors: <Color>[
                          palette.textPrimary,
                          palette.secondary,
                          palette.primary,
                          palette.textPrimary,
                        ],
                        style: textTheme.displayLarge?.copyWith(fontSize: 40),
                      ),
                    ),
                    const SizedBox(height: 8),
                    StaggeredReveal(
                      animate: animate,
                      delay: delay(360),
                      child: _buildTagline(palette, textTheme),
                    ),
                    const SizedBox(height: 26),
                    StaggeredReveal(
                      animate: animate,
                      delay: delay(460),
                      child: PulsingGlow(
                        enabled: animate,
                        color: palette.primary,
                        borderRadius: 20,
                        child: AnimatedGradientButton(
                          label: 'PLAY GAME',
                          icon: LucideIcons.play,
                          palette: palette,
                          height: 62,
                          borderRadius: 20,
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
                      delay: delay(560),
                      child: _HowToPlayCard(
                        palette: palette,
                        onTap: () {
                          _feedback(HapticType.light);
                          HowToPlaySheet.show(context, palette);
                        },
                      ),
                    ),
                    const SizedBox(height: 16),
                    StaggeredReveal(
                      animate: animate,
                      delay: delay(660),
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
            color: palette.surfaceElevated.withValues(alpha: 0.7),
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: palette.glassBorder),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Icon(LucideIcons.users, size: 14, color: palette.secondary),
              const SizedBox(width: 6),
              Text('PASS & PLAY • 3–12', style: textTheme.labelSmall),
            ],
          ),
        ),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            _TopIconButton(
              palette: palette,
              icon: soundEnabled ? LucideIcons.volume2 : LucideIcons.volumeX,
              iconColor: soundEnabled
                  ? palette.textPrimary
                  : palette.textSecondary,
              tooltip: soundEnabled ? 'Mute Sound' : 'Unmute Sound',
              onTap: () => ref
                  .read(settingsViewModelProvider.notifier)
                  .toggleSound(!soundEnabled),
            ),
            const SizedBox(width: 10),
            _TopIconButton(
              palette: palette,
              icon: LucideIcons.settings,
              iconColor: palette.textPrimary,
              tooltip: 'Settings',
              onTap: () {
                _feedback(HapticType.light);
                context.push(AppRoutes.settings);
              },
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildEmblem(AppPalette palette, double intensity) {
    final bool animate = intensity > 0;
    return SizedBox(
      width: 184,
      height: 184,
      child: Stack(
        alignment: Alignment.center,
        children: <Widget>[
          // Soft radial halo behind the emblem.
          Container(
            width: 184,
            height: 184,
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
            size: 162,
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
                enabled: animate,
                color: palette.primary,
                borderRadius: 26,
                child: Container(
                  width: 82,
                  height: 82,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(26),
                    gradient: palette.primaryGradient,
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.24),
                      width: 1.4,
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

class _TopIconButton extends StatelessWidget {
  const _TopIconButton({
    required this.palette,
    required this.icon,
    required this.iconColor,
    required this.tooltip,
    required this.onTap,
  });

  final AppPalette palette;
  final IconData icon;
  final Color iconColor;
  final String tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return PressableScale(
      onTap: onTap,
      child: Tooltip(
        message: tooltip,
        child: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: palette.surfaceElevated.withValues(alpha: 0.75),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: palette.glassBorder),
          ),
          child: Icon(icon, size: 19, color: iconColor),
        ),
      ),
    );
  }
}

class _HowToPlayCard extends StatelessWidget {
  const _HowToPlayCard({
    required this.palette,
    required this.onTap,
  });

  final AppPalette palette;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;
    return PressableScale(
      onTap: onTap,
      child: GlassCard(
        palette: palette,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        borderRadius: 18,
        child: Row(
          children: <Widget>[
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                color: palette.secondary.withValues(alpha: 0.14),
                border: Border.all(
                  color: palette.secondary.withValues(alpha: 0.3),
                ),
              ),
              child: Icon(
                LucideIcons.bookOpen,
                size: 18,
                color: palette.secondary,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    'HOW TO PLAY',
                    style: textTheme.labelLarge?.copyWith(fontSize: 13),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '4 quick rules • 30 sec setup',
                    style: textTheme.bodyMedium?.copyWith(fontSize: 12),
                  ),
                ],
              ),
            ),
            Icon(
              LucideIcons.chevronRight,
              size: 18,
              color: palette.textSecondary,
            ),
          ],
        ),
      ),
    );
  }
}
