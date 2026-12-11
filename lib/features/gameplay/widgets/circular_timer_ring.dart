import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';

/// Glowing circular countdown timer and progress ring rendered via [CustomPainter].
class CircularTimerRing extends StatelessWidget {
  const CircularTimerRing({
    super.key,
    required this.palette,
    required this.remainingSeconds,
    required this.totalSeconds,
    required this.subtitle,
    this.isPaused = false,
    this.size = 200,
  });

  final AppPalette palette;
  final int remainingSeconds;
  final int totalSeconds;
  final String subtitle;
  final bool isPaused;
  final double size;

  String _formatSeconds(int sec) {
    final int minutes = sec ~/ 60;
    final int rem = sec % 60;
    if (minutes > 0) {
      return '$minutes:${rem.toString().padLeft(2, '0')}';
    }
    return '${sec}s';
  }

  @override
  Widget build(BuildContext context) {
    final double progress = totalSeconds <= 0
        ? 0
        : (remainingSeconds / totalSeconds).clamp(0.0, 1.0);
    final bool isUrgent = remainingSeconds <= 5 && remainingSeconds > 0;
    final Color ringColor = isUrgent ? palette.imposterRed : palette.secondary;

    return SizedBox(
      width: size,
      height: size,
      child: TweenAnimationBuilder<double>(
        tween: Tween<double>(end: progress),
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeOut,
        builder:
            (BuildContext context, double animatedProgress, Widget? child) {
              return CustomPaint(
                painter: _TimerRingPainter(
                  progress: animatedProgress,
                  trackColor: palette.surfaceElevated,
                  activeColor: ringColor,
                  secondaryColor: palette.primary,
                ),
                child: child,
              );
            },
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Text(
                _formatSeconds(remainingSeconds),
                style: Theme.of(context).textTheme.displayMedium?.copyWith(
                  fontSize: 38,
                  color: isUrgent ? palette.imposterRed : palette.textPrimary,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                isPaused ? 'PAUSED' : subtitle.toUpperCase(),
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: isPaused ? palette.warningAmber : palette.secondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TimerRingPainter extends CustomPainter {
  _TimerRingPainter({
    required this.progress,
    required this.trackColor,
    required this.activeColor,
    required this.secondaryColor,
  });

  final double progress;
  final Color trackColor;
  final Color activeColor;
  final Color secondaryColor;

  @override
  void paint(Canvas canvas, Size size) {
    final Offset center = Offset(size.width / 2, size.height / 2);
    final double radius = (math.min(size.width, size.height) / 2) - 12;
    const double strokeWidth = 10;

    final Paint trackPaint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;

    canvas.drawCircle(center, radius, trackPaint);

    if (progress <= 0) {
      return;
    }

    final Rect arcRect = Rect.fromCircle(center: center, radius: radius);
    final Paint glowPaint = Paint()
      ..color = activeColor.withValues(alpha: 0.35)
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth + 6
      ..strokeCap = StrokeCap.round
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10);

    final Paint activePaint = Paint()
      ..shader = SweepGradient(
        startAngle: -math.pi / 2,
        endAngle: 1.5 * math.pi,
        colors: <Color>[secondaryColor, activeColor],
      ).createShader(arcRect)
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    final double sweep = math.pi * 2 * progress;
    canvas.drawArc(arcRect, -math.pi / 2, sweep, false, glowPaint);
    canvas.drawArc(arcRect, -math.pi / 2, sweep, false, activePaint);
  }

  @override
  bool shouldRepaint(covariant _TimerRingPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.activeColor != activeColor;
  }
}
