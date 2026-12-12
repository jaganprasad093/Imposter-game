import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../shared/widgets/animated_gradient_button.dart';
import '../../../shared/widgets/glass_card.dart';
import '../../../shared/widgets/neon_badge.dart';

/// Special-rule card giving a caught Imposter one shot to guess the secret word.
class ImposterGuessCard extends StatelessWidget {
  const ImposterGuessCard({
    super.key,
    required this.palette,
    required this.imposterName,
    required this.categoryLabel,
    required this.errorMessage,
    required this.onChanged,
    required this.onSubmit,
  });

  final AppPalette palette;
  final String imposterName;
  final String categoryLabel;
  final String? errorMessage;
  final ValueChanged<String> onChanged;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      palette: palette,
      padding: const EdgeInsets.all(24),
      borderColor: palette.accentPink,
      glowColor: palette.accentPink,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Center(
            child: NeonBadge(
              label: 'FINAL CHANCE • ${categoryLabel.toUpperCase()}',
              color: palette.accentPink,
              // icon: LucideIcons.sparkles,
            ),
          ),
          const SizedBox(height: 18),
          Icon(LucideIcons.venetianMask, size: 52, color: palette.imposterRed),
          const SizedBox(height: 14),
          Text(
            '${imposterName.toUpperCase()} WAS CAUGHT!',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          const SizedBox(height: 8),
          Text(
            'One last shot: guess the exact secret word from the clues to steal the win!',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 20),
          TextField(
            onChanged: onChanged,
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => onSubmit(),
            decoration: const InputDecoration(
              labelText: 'Enter Secret Word Guess',
              hintText: 'Type your guess...',
            ),
          ),
          if (errorMessage != null) ...<Widget>[
            const SizedBox(height: 10),
            Text(
              errorMessage!,
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(color: palette.imposterRed),
            ),
          ],
          const SizedBox(height: 18),
          AnimatedGradientButton(
            label: 'SUBMIT FINAL GUESS',
            icon: LucideIcons.send,
            palette: palette,
            gradient: palette.imposterGradient,
            glowColor: palette.accentPink,
            onPressed: onSubmit,
          ),
        ],
      ),
    );
  }
}
