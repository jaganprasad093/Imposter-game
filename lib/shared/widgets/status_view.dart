import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import 'animated_gradient_button.dart';
import 'glass_card.dart';

/// Reusable loading indicator matching the dark gaming aesthetic.
class GameLoadingView extends StatelessWidget {
  const GameLoadingView({
    super.key,
    required this.palette,
    this.message = 'Loading arena...',
  });

  final AppPalette palette;
  final String message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          SizedBox(
            width: 44,
            height: 44,
            child: CircularProgressIndicator(
              strokeWidth: 3,
              valueColor: AlwaysStoppedAnimation<Color>(palette.secondary),
            ),
          ),
          const SizedBox(height: 16),
          Text(message, style: Theme.of(context).textTheme.bodyMedium),
        ],
      ),
    );
  }
}

/// Reusable error panel with optional retry action.
class GameErrorView extends StatelessWidget {
  const GameErrorView({
    super.key,
    required this.palette,
    required this.message,
    this.onRetry,
  });

  final AppPalette palette;
  final String message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: GlassCard(
          palette: palette,
          borderColor: palette.imposterRed.withValues(alpha: 0.5),
          glowColor: palette.imposterRed,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Icon(
                LucideIcons.triangleAlert,
                size: 40,
                color: palette.imposterRed,
              ),
              const SizedBox(height: 12),
              Text(
                'Something went wrong',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 8),
              Text(
                message,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              if (onRetry != null) ...<Widget>[
                const SizedBox(height: 20),
                AnimatedGradientButton(
                  label: 'TRY AGAIN',
                  palette: palette,
                  onPressed: onRetry,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
