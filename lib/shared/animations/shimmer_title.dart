import 'package:material_ui/material_ui.dart';

/// Animated gradient text with a sweeping shimmer highlight.
class ShimmerTitle extends StatefulWidget {
  const ShimmerTitle({
    super.key,
    required this.text,
    required this.colors,
    this.style,
    this.textAlign = TextAlign.center,
  });

  final String text;
  final List<Color> colors;
  final TextStyle? style;
  final TextAlign textAlign;

  @override
  State<ShimmerTitle> createState() => _ShimmerTitleState();
}

class _ShimmerTitleState extends State<ShimmerTitle>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3200),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (BuildContext context, Widget? child) {
        final double slide = _controller.value * 2 - 0.5;
        return ShaderMask(
          blendMode: BlendMode.srcIn,
          shaderCallback: (Rect bounds) {
            return LinearGradient(
              colors: widget.colors,
              begin: Alignment(slide - 1, -0.3),
              end: Alignment(slide + 1, 0.3),
            ).createShader(bounds);
          },
          child: child,
        );
      },
      child: Text(
        widget.text,
        textAlign: widget.textAlign,
        style: widget.style,
      ),
    );
  }
}
