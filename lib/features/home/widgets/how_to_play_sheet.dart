import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../shared/widgets/animated_gradient_button.dart';

/// Modal bottom sheet explaining the Imposter Party rules clearly.
class HowToPlaySheet extends StatelessWidget {
  const HowToPlaySheet({super.key, required this.palette});

  final AppPalette palette;

  static Future<void> show(BuildContext context, AppPalette palette) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: palette.surface,
      builder: (BuildContext ctx) => HowToPlaySheet(palette: palette),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 16, 24, 28),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Center(
                child: Container(
                  width: 44,
                  height: 4,
                  decoration: BoxDecoration(
                    color: palette.glassBorder,
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Row(
                children: <Widget>[
                  // Icon(LucideIcons.sparkles, color: palette.secondary),
                  // const SizedBox(width: 10),
                  Text(
                    'How to Play',
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                ],
              ),
              const SizedBox(height: 18),
              _RuleStep(
                number: '01',
                title: 'Secret Pass & Reveal',
                body:
                    'Pass one device around. Hold the card to peek: Crewmates receive the same secret word, while Imposters only see that they are the Imposter.',
                color: palette.secondary,
              ),
              _RuleStep(
                number: '02',
                title: 'Give Subtle Clues',
                body:
                    'Take turns giving a brief verbal clue about the word without saying it directly. Imposters listen closely and bluff to blend in.',
                color: palette.primary,
              ),
              _RuleStep(
                number: '03',
                title: 'Discuss & Vote',
                body:
                    'Debate who sounds suspicious, then cast private votes on the device. Ties trigger a tense tie-breaker revote.',
                color: palette.accentPink,
              ),
              _RuleStep(
                number: '04',
                title: 'Final Guess Twist',
                body:
                    'If the Imposter is caught, they get ONE desperate shot to guess the secret word. Guess it right and the Imposter steals the win!',
                color: palette.crewGreen,
              ),
              const SizedBox(height: 12),
              AnimatedGradientButton(
                label: 'GOT IT',
                palette: palette,
                onPressed: () => Navigator.of(context).pop(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RuleStep extends StatelessWidget {
  const _RuleStep({
    required this.number,
    required this.title,
    required this.body,
    required this.color,
  });

  final String number;
  final String title;
  final String body;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: color.withValues(alpha: 0.5)),
            ),
            child: Center(
              child: Text(
                number,
                style: Theme.of(
                  context,
                ).textTheme.labelSmall?.copyWith(color: color),
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(title, style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 4),
                Text(body, style: Theme.of(context).textTheme.bodyMedium),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
