import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../domain/entities/player.dart';

/// Animated reveal list showing every player's true role after match completion.
class RoleRevealGrid extends StatelessWidget {
  const RoleRevealGrid({
    super.key,
    required this.palette,
    required this.players,
  });

  final AppPalette palette;
  final List<Player> players;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: List<Widget>.generate(players.length, (int index) {
        final Player player = players[index];
        final Color roleColor = player.isImposter
            ? palette.imposterRed
            : palette.crewGreen;

        return TweenAnimationBuilder<double>(
          tween: Tween<double>(begin: 0, end: 1),
          duration: Duration(milliseconds: 280 + (index * 70).clamp(0, 500)),
          curve: Curves.easeOutCubic,
          builder: (BuildContext context, double t, Widget? child) {
            return Opacity(
              opacity: t,
              child: Transform.translate(
                offset: Offset(0, 14 * (1 - t)),
                child: child,
              ),
            );
          },
          child: Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              color: palette.surfaceElevated.withValues(alpha: 0.65),
              border: Border.all(
                color: roleColor.withValues(
                  alpha: player.isImposter ? 0.65 : 0.3,
                ),
                width: player.isImposter ? 1.4 : 1,
              ),
            ),
            child: Row(
              children: <Widget>[
                Icon(
                  player.isImposter
                      ? LucideIcons.venetianMask
                      : LucideIcons.shieldCheck,
                  size: 20,
                  color: roleColor,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        player.name,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      if (player.isEliminated)
                        Text(
                          'Voted out',
                          style: Theme.of(
                            context,
                          ).textTheme.bodyMedium?.copyWith(fontSize: 11),
                        ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: roleColor.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    player.isImposter ? 'IMPOSTER' : 'CREWMATE',
                    style: Theme.of(
                      context,
                    ).textTheme.labelSmall?.copyWith(color: roleColor),
                  ),
                ),
              ],
            ),
          ),
        );
      }),
    );
  }
}
