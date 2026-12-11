import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../domain/entities/player.dart';

/// Horizontal animated turn-order indicator showing active and completed speakers.
class PlayerTurnCarousel extends StatelessWidget {
  const PlayerTurnCarousel({
    super.key,
    required this.palette,
    required this.players,
    required this.activeIndex,
    required this.isDiscussion,
  });

  final AppPalette palette;
  final List<Player> players;
  final int activeIndex;
  final bool isDiscussion;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 54,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: players.length,
        separatorBuilder: (BuildContext context, int _) =>
            const SizedBox(width: 10),
        itemBuilder: (BuildContext context, int index) {
          final Player player = players[index];
          final bool isActive = !isDiscussion && index == activeIndex;
          final bool isDone = isDiscussion || index < activeIndex;

          return AnimatedContainer(
            duration: const Duration(milliseconds: 240),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              gradient: isActive ? palette.buttonGradient : null,
              color: isActive
                  ? null
                  : palette.surfaceElevated.withValues(
                      alpha: isDone ? 0.35 : 0.7,
                    ),
              border: Border.all(
                color: isActive
                    ? Colors.white.withValues(alpha: 0.5)
                    : isDone
                    ? palette.crewGreen.withValues(alpha: 0.35)
                    : palette.glassBorder,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Icon(
                  isDone
                      ? LucideIcons.check
                      : (isActive ? LucideIcons.mic : LucideIcons.clock),
                  size: 15,
                  color: isDone
                      ? palette.crewGreen
                      : (isActive
                            ? palette.textPrimary
                            : palette.textSecondary),
                ),
                const SizedBox(width: 8),
                Text(
                  player.name,
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    fontSize: 13,
                    color: isActive
                        ? palette.textPrimary
                        : (isDone
                              ? palette.textSecondary
                              : palette.textPrimary),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
