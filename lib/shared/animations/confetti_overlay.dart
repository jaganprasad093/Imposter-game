import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

class _ConfettiPiece {
  _ConfettiPiece({
    required this.x,
    required this.delay,
    required this.speed,
    required this.size,
    required this.spinSpeed,
    required this.sway,
    required this.color,
  });

  final double x;
  final double delay;
  final double speed;
  final double size;
  final double spinSpeed;
  final double sway;
  final Color color;
}

/// Celebratory confetti burst overlay rendered via [CustomPainter].
class ConfettiOverlay extends StatefulWidget {
  const ConfettiOverlay({super.key, required this.colors, this.active = true});

  final List<Color> colors;
  final bool active;

  @override
  State<ConfettiOverlay> createState() => _ConfettiOverlayState();
}

class _ConfettiOverlayState extends State<ConfettiOverlay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final List<_ConfettiPiece> _pieces;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 5),
    );
    _pieces = _buildPieces();
    if (widget.active) {
      _controller.repeat();
    }
  }

  List<_ConfettiPiece> _buildPieces() {
    final math.Random rng = math.Random(99);
    return List<_ConfettiPiece>.generate(54, (int i) {
      return _ConfettiPiece(
        x: rng.nextDouble(),
        delay: rng.nextDouble() * 0.45,
        speed: 0.65 + rng.nextDouble() * 0.65,
        size: 6 + rng.nextDouble() * 6,
        spinSpeed: 4 + rng.nextDouble() * 8,
        sway: 12 + rng.nextDouble() * 24,
        color: widget.colors[i % widget.colors.length],
      );
    });
  }

  @override
  void didUpdateWidget(covariant ConfettiOverlay oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.active && !_controller.isAnimating) {
      _controller.repeat();
    } else if (!widget.active && _controller.isAnimating) {
      _controller.stop();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.active) {
      return const SizedBox.shrink();
    }
    return IgnorePointer(
      child: RepaintBoundary(
        child: AnimatedBuilder(
          animation: _controller,
          builder: (BuildContext context, Widget? _) {
            return CustomPaint(
              painter: _ConfettiPainter(
                pieces: _pieces,
                progress: _controller.value,
              ),
              size: Size.infinite,
            );
          },
        ),
      ),
    );
  }
}

class _ConfettiPainter extends CustomPainter {
  _ConfettiPainter({required this.pieces, required this.progress});

  final List<_ConfettiPiece> pieces;
  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final Paint paint = Paint()..style = PaintingStyle.fill;
    for (final _ConfettiPiece p in pieces) {
      final double t = (progress * p.speed + p.delay) % 1.0;
      final double y = -20 + t * (size.height + 40);
      final double x =
          p.x * size.width + math.sin(t * math.pi * 4 + p.x * 10) * p.sway;
      final double opacity = t > 0.85 ? (1.0 - t) / 0.15 : 1.0;
      paint.color = p.color.withValues(alpha: opacity.clamp(0.0, 1.0));

      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(t * p.spinSpeed);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: Offset.zero,
            width: p.size,
            height: p.size * 0.55,
          ),
          const Radius.circular(2),
        ),
        paint,
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _ConfettiPainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}
