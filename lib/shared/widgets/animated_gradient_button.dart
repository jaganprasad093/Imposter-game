import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';

/// Tactile gradient button with press scale animation and ambient neon glow.
class AnimatedGradientButton extends StatefulWidget {
  const AnimatedGradientButton({
    super.key,
    required this.label,
    required this.palette,
    required this.onPressed,
    this.icon,
    this.gradient,
    this.glowColor,
    this.height = 58,
    this.borderRadius = 20,
    this.enabled = true,
  });

  final String label;
  final AppPalette palette;
  final VoidCallback? onPressed;
  final IconData? icon;
  final Gradient? gradient;
  final Color? glowColor;
  final double height;
  final double borderRadius;
  final bool enabled;

  @override
  State<AnimatedGradientButton> createState() => _AnimatedGradientButtonState();
}

class _AnimatedGradientButtonState extends State<AnimatedGradientButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final bool isInteractive = widget.enabled && widget.onPressed != null;
    final Gradient activeGradient =
        widget.gradient ?? widget.palette.buttonGradient;
    final Color effectiveGlow = widget.glowColor ?? widget.palette.primary;

    return GestureDetector(
      onTapDown: isInteractive ? (_) => setState(() => _pressed = true) : null,
      onTapUp: isInteractive ? (_) => setState(() => _pressed = false) : null,
      onTapCancel: isInteractive
          ? () => setState(() => _pressed = false)
          : null,
      onTap: isInteractive ? widget.onPressed : null,
      child: AnimatedScale(
        scale: _pressed ? 0.96 : 1.0,
        duration: const Duration(milliseconds: 110),
        curve: Curves.easeOut,
        child: AnimatedOpacity(
          opacity: isInteractive ? 1.0 : 0.42,
          duration: const Duration(milliseconds: 180),
          child: Container(
            height: widget.height,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              gradient: activeGradient,
              borderRadius: BorderRadius.circular(widget.borderRadius),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.24),
                width: 1,
              ),
              boxShadow: isInteractive
                  ? <BoxShadow>[
                      BoxShadow(
                        color: effectiveGlow.withValues(
                          alpha: _pressed ? 0.55 : 0.36,
                        ),
                        blurRadius: _pressed ? 24 : 18,
                        offset: const Offset(0, 6),
                      ),
                    ]
                  : const <BoxShadow>[],
            ),
            child: Center(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  if (widget.icon != null) ...<Widget>[
                    Icon(
                      widget.icon,
                      size: 20,
                      color: widget.palette.textPrimary,
                    ),
                    const SizedBox(width: 10),
                  ],
                  Flexible(
                    child: Text(
                      widget.label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.labelLarge?.copyWith(
                        color: widget.palette.textPrimary,
                        fontSize: 15,
                        letterSpacing: 1.1,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
