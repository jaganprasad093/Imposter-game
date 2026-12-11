import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';

class _Particle {
  _Particle({
    required this.x,
    required this.y,
    required this.radius,
    required this.speedY,
    required this.driftX,
    required this.phase,
    required this.color,
    required this.opacity,
  });

  final double x;
  final double y;
  final double radius;
  final double speedY;
  final double driftX;
  final double phase;
  final Color color;
  final double opacity;
}

/// Ambient floating particle and radial glow background painted at 60 FPS.
class FloatingParticlesBackground extends StatefulWidget {
  const FloatingParticlesBackground({
    super.key,
    required this.palette,
    required this.child,
    this.intensity = 1.0,
  });

  final AppPalette palette;
  final Widget child;

  /// Scales particle count and motion amplitude (e.g. 0.4 low, 1.0 medium, 1.4 high).
  final double intensity;

  @override
  State<FloatingParticlesBackground> createState() =>
      _FloatingParticlesBackgroundState();
}

class _FloatingParticlesBackgroundState
    extends State<FloatingParticlesBackground>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late List<_Particle> _particles;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 18),
    )..repeat();
    _particles = _generateParticles();
  }

  @override
  void didUpdateWidget(covariant FloatingParticlesBackground oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.palette != widget.palette ||
        oldWidget.intensity != widget.intensity) {
      _particles = _generateParticles();
    }
  }

  List<_Particle> _generateParticles() {
    final math.Random rng = math.Random(42);
    final int count = (28 * widget.intensity).round().clamp(8, 48);
    final List<Color> colors = <Color>[
      widget.palette.primary,
      widget.palette.secondary,
      widget.palette.accentPink,
    ];
    return List<_Particle>.generate(count, (int i) {
      return _Particle(
        x: rng.nextDouble(),
        y: rng.nextDouble(),
        radius: 1.5 + rng.nextDouble() * 3.5,
        speedY: 0.12 + rng.nextDouble() * 0.25,
        driftX: 0.015 + rng.nextDouble() * 0.03,
        phase: rng.nextDouble() * math.pi * 2,
        color: colors[i % colors.length],
        opacity: 0.18 + rng.nextDouble() * 0.42,
      );
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: RadialGradient(
          center: const Alignment(0, -0.65),
          radius: 1.3,
          colors: <Color>[
            widget.palette.surfaceElevated.withValues(alpha: 0.48),
            widget.palette.background,
            widget.palette.backgroundDeep,
          ],
        ),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: <Widget>[
          Positioned.fill(
            child: IgnorePointer(
              child: RepaintBoundary(
                child: AnimatedBuilder(
                  animation: _controller,
                  builder: (BuildContext context, Widget? _) {
                    return CustomPaint(
                      painter: _ParticlesPainter(
                        particles: _particles,
                        progress: _controller.value,
                        palette: widget.palette,
                        intensity: widget.intensity,
                      ),
                    );
                  },
                ),
              ),
            ),
          ),
          widget.child,
        ],
      ),
    );
  }
}

class _ParticlesPainter extends CustomPainter {
  _ParticlesPainter({
    required this.particles,
    required this.progress,
    required this.palette,
    required this.intensity,
  });

  final List<_Particle> particles;
  final double progress;
  final AppPalette palette;
  final double intensity;

  @override
  void paint(Canvas canvas, Size size) {
    // Subtle corner ambient orbs
    final Paint orbPaint = Paint()
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 70);

    orbPaint.color = palette.primary.withValues(alpha: 0.12);
    canvas.drawCircle(
      Offset(size.width * 0.15, size.height * 0.18),
      size.width * 0.32,
      orbPaint,
    );

    orbPaint.color = palette.accentPink.withValues(alpha: 0.09);
    canvas.drawCircle(
      Offset(size.width * 0.85, size.height * 0.82),
      size.width * 0.36,
      orbPaint,
    );

    final Paint dotPaint = Paint()..style = PaintingStyle.fill;
    for (final _Particle p in particles) {
      final double yNorm = (p.y - progress * p.speedY * intensity) % 1.0;
      final double y = (yNorm < 0 ? yNorm + 1.0 : yNorm) * size.height;
      final double x =
          (p.x + math.sin(progress * math.pi * 2 + p.phase) * p.driftX) *
          size.width;
      dotPaint.color = p.color.withValues(alpha: p.opacity);
      canvas.drawCircle(Offset(x, y), p.radius, dotPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _ParticlesPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.palette != palette ||
        oldDelegate.particles.length != particles.length;
  }
}
