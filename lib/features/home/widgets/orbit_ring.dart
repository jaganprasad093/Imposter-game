import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// Faint ring with crew dots circling it; one dot is the glowing imposter.
///
/// Driven by an external [animation] (0..1, looping) so several widgets can
/// share a single controller.
class OrbitRing extends StatelessWidget {
  const OrbitRing({
    super.key,
    required this.animation,
    required this.size,
    required this.ringColor,
    required this.crewColor,
    required this.imposterColor,
    this.dotCount = 6,
    this.imposterIndex = 3,
  });

  final Animation<double> animation;
  final double size;
  final Color ringColor;
  final Color crewColor;
  final Color imposterColor;
  final int dotCount;
  final int imposterIndex;

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: CustomPaint(
        size: Size.square(size),
        painter: _OrbitPainter(
          animation: animation,
          ringColor: ringColor,
          crewColor: crewColor,
          imposterColor: imposterColor,
          dotCount: dotCount,
          imposterIndex: imposterIndex,
        ),
      ),
    );
  }
}

class _OrbitPainter extends CustomPainter {
  _OrbitPainter({
    required this.animation,
    required this.ringColor,
    required this.crewColor,
    required this.imposterColor,
    required this.dotCount,
    required this.imposterIndex,
  }) : super(repaint: animation);

  final Animation<double> animation;
  final Color ringColor;
  final Color crewColor;
  final Color imposterColor;
  final int dotCount;
  final int imposterIndex;

  @override
  void paint(Canvas canvas, Size size) {
    final Offset center = size.center(Offset.zero);
    final double radius = size.width / 2 - 10;
    final double rotation = animation.value * 2 * math.pi;

    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..color = ringColor.withValues(alpha: 0.22),
    );

    for (int i = 0; i < dotCount; i++) {
      final double angle = rotation + (2 * math.pi * i / dotCount);
      final Offset pos =
          center + Offset(math.cos(angle), math.sin(angle)) * radius;
      final bool isImposter = i == imposterIndex;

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
  bool shouldRepaint(_OrbitPainter old) =>
      old.ringColor != ringColor ||
      old.crewColor != crewColor ||
      old.imposterColor != imposterColor ||
      old.dotCount != dotCount ||
      old.imposterIndex != imposterIndex;
}
