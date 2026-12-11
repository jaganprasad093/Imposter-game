import 'dart:async';
import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/constants/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../shared/animations/floating_particles_background.dart';
import '../../../shared/animations/pulsing_glow.dart';
import '../../../shared/animations/shimmer_title.dart';
import '../../settings/viewmodels/settings_viewmodel.dart';

/// Animated entry splash: staggered reveal, orbiting crew dots (one of them
/// is the imposter), floating mask emblem and a themed loading status.
class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen>
    with TickerProviderStateMixin {
  static const List<String> _statusMessages = <String>[
    'Gathering the crew...',
    'Shuffling roles...',
    'Picking an imposter...',
    'Trust no one.',
  ];

  late final AnimationController _entrance;
  late final AnimationController _loop;
  late final AnimationController _progress;

  late final Animation<double> _emblemScale;
  late final Animation<double> _emblemFade;
  late final Animation<double> _titleFade;
  late final Animation<Offset> _titleSlide;
  late final Animation<double> _taglineFade;
  late final Animation<double> _taglineSpacing;
  late final Animation<double> _footerFade;

  @override
  void initState() {
    super.initState();

    _entrance = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1600),
    );
    _loop = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 8),
    )..repeat();
    _progress = AnimationController(
      vsync: this,
      duration: AppConstants.splashDuration,
    );

    _emblemScale = CurvedAnimation(
      parent: _entrance,
      curve: const Interval(0.0, 0.5, curve: Curves.easeOutBack),
    );
    _emblemFade = CurvedAnimation(
      parent: _entrance,
      curve: const Interval(0.0, 0.3, curve: Curves.easeOut),
    );
    final CurvedAnimation titleCurve = CurvedAnimation(
      parent: _entrance,
      curve: const Interval(0.3, 0.7, curve: Curves.easeOutCubic),
    );
    _titleFade = titleCurve;
    _titleSlide = Tween<Offset>(
      begin: const Offset(0, 0.4),
      end: Offset.zero,
    ).animate(titleCurve);
    final CurvedAnimation taglineCurve = CurvedAnimation(
      parent: _entrance,
      curve: const Interval(0.5, 0.85, curve: Curves.easeOut),
    );
    _taglineFade = taglineCurve;
    _taglineSpacing = Tween<double>(begin: 10, end: 3).animate(taglineCurve);
    _footerFade = CurvedAnimation(
      parent: _entrance,
      curve: const Interval(0.7, 1.0, curve: Curves.easeOut),
    );

    _entrance.forward();
    _progress.forward().whenComplete(() {
      if (mounted) context.go(AppRoutes.home);
    });
  }

  @override
  void dispose() {
    _entrance.dispose();
    _loop.dispose();
    _progress.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = ref.watch(paletteProvider);
    final double intensity = ref.watch(
      settingsViewModelProvider.select(
        (s) => s.settings.animationIntensity.multiplier,
      ),
    );
    final TextTheme textTheme = Theme.of(context).textTheme;

    return Scaffold(
      body: FloatingParticlesBackground(
        palette: palette,
        intensity: intensity,
        child: SafeArea(
          child: Column(
            children: <Widget>[
              const Spacer(flex: 3),
              _buildEmblem(palette, intensity),
              const SizedBox(height: 20),
              FadeTransition(
                opacity: _titleFade,
                child: SlideTransition(
                  position: _titleSlide,
                  child: ShimmerTitle(
                    text: AppConstants.appName,
                    colors: <Color>[
                      palette.textPrimary,
                      palette.secondary,
                      palette.accentPink,
                      palette.textPrimary,
                    ],
                    style: textTheme.displayLarge,
                  ),
                ),
              ),
              const SizedBox(height: 10),
              FadeTransition(
                opacity: _taglineFade,
                child: AnimatedBuilder(
                  animation: _taglineSpacing,
                  builder: (BuildContext context, Widget? _) => Text(
                    AppConstants.appTagline,
                    textAlign: TextAlign.center,
                    style: textTheme.labelSmall?.copyWith(
                      color: palette.secondary,
                      letterSpacing: _taglineSpacing.value,
                    ),
                  ),
                ),
              ),
              const Spacer(flex: 3),
              FadeTransition(
                opacity: _footerFade,
                child: _buildLoader(palette, textTheme),
              ),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmblem(AppPalette palette, double intensity) {
    const double orbitSize = 240;

    return FadeTransition(
      opacity: _emblemFade,
      child: ScaleTransition(
        scale: _emblemScale,
        child: SizedBox(
          width: orbitSize,
          height: orbitSize,
          child: AnimatedBuilder(
            animation: _loop,
            builder: (BuildContext context, Widget? child) {
              final double t = _loop.value * 2 * math.pi;
              // 4 float cycles per loop keeps the motion seamless.
              final double floatY = math.sin(t * 4) * 6 * intensity;
              final double tilt = math.sin(t * 2) * 0.06 * intensity;
              return Stack(
                alignment: Alignment.center,
                children: <Widget>[
                  CustomPaint(
                    size: const Size.square(orbitSize),
                    painter: _OrbitPainter(
                      rotation: t,
                      ringColor: palette.secondary,
                      crewColor: palette.textPrimary,
                      imposterColor: palette.accentPink,
                    ),
                  ),
                  Transform.translate(
                    offset: Offset(0, floatY),
                    child: Transform.rotate(angle: tilt, child: child),
                  ),
                ],
              );
            },
            child: Hero(
              tag: 'imposter_emblem',
              child: PulsingGlow(
                color: palette.primary,
                borderRadius: 36,
                child: Container(
                  width: 112,
                  height: 112,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(36),
                    gradient: palette.primaryGradient,
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.3),
                      width: 1.5,
                    ),
                  ),
                  child: Icon(
                    LucideIcons.venetianMask,
                    size: 56,
                    color: palette.textPrimary,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLoader(AppPalette palette, TextTheme textTheme) {
    return AnimatedBuilder(
      animation: _progress,
      builder: (BuildContext context, Widget? _) {
        final double value = Curves.easeInOut.transform(_progress.value);
        final int index = (value * _statusMessages.length).floor().clamp(
          0,
          _statusMessages.length - 1,
        );
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            SizedBox(
              width: 180,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(999),
                  boxShadow: <BoxShadow>[
                    BoxShadow(
                      color: palette.secondary.withValues(alpha: 0.35),
                      blurRadius: 14,
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(999),
                  child: LinearProgressIndicator(
                    value: value,
                    minHeight: 5,
                    backgroundColor: palette.surfaceElevated,
                    valueColor: AlwaysStoppedAnimation<Color>(
                      palette.secondary,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 300),
              transitionBuilder: (Widget child, Animation<double> anim) =>
                  FadeTransition(opacity: anim, child: child),
              child: Text(
                _statusMessages[index],
                key: ValueKey<int>(index),
                style: textTheme.labelMedium?.copyWith(
                  color: palette.textPrimary.withValues(alpha: 0.6),
                  letterSpacing: 1.2,
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

/// Faint orbit ring with crew dots circling it; one dot is the imposter.
class _OrbitPainter extends CustomPainter {
  const _OrbitPainter({
    required this.rotation,
    required this.ringColor,
    required this.crewColor,
    required this.imposterColor,
  });

  final double rotation;
  final Color ringColor;
  final Color crewColor;
  final Color imposterColor;

  static const int _dotCount = 6;
  static const int _imposterIndex = 3;

  @override
  void paint(Canvas canvas, Size size) {
    final Offset center = size.center(Offset.zero);
    final double radius = size.width / 2 - 12;

    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..color = ringColor.withValues(alpha: 0.22),
    );

    for (int i = 0; i < _dotCount; i++) {
      final double angle = rotation + (2 * math.pi * i / _dotCount);
      final Offset pos = center + Offset(math.cos(angle), math.sin(angle)) * radius;
      final bool isImposter = i == _imposterIndex;

      if (isImposter) {
        canvas.drawCircle(
          pos,
          11,
          Paint()
            ..color = imposterColor.withValues(alpha: 0.45)
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8),
        );
      }
      canvas.drawCircle(
        pos,
        isImposter ? 5.5 : 3.5,
        Paint()
          ..color = isImposter
              ? imposterColor
              : crewColor.withValues(alpha: 0.55),
      );
    }
  }

  @override
  bool shouldRepaint(_OrbitPainter old) => old.rotation != rotation;
}