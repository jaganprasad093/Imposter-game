import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../domain/entities/player.dart';

/// Interactive player card for selecting a suspected Imposter during voting.
class VotePlayerCard extends StatelessWidget {
  const VotePlayerCard({
    super.key,
    required this.player,
    required this.palette,
    required this.isSelected,
    required this.isSelf,
    required this.onTap,
  });

  final Player player;
  final AppPalette palette;
  final bool isSelected;
  final bool isSelf;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: isSelf ? null : onTap,
      child: AnimatedScale(
        scale: isSelected ? 1.03 : 1.0,
        duration: const Duration(milliseconds: 160),
        curve: Curves.easeOutBack,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            gradient: isSelected ? palette.imposterGradient : null,
            color: isSelected
                ? null
                : palette.surfaceElevated.withValues(alpha: isSelf ? 0.3 : 0.7),
            border: Border.all(
              color: isSelected
                  ? Colors.white.withValues(alpha: 0.7)
                  : (isSelf
                        ? palette.glassBorder.withValues(alpha: 0.35)
                        : palette.glassBorder),
              width: isSelected ? 1.8 : 1.1,
            ),
            boxShadow: isSelected
                ? <BoxShadow>[
                    BoxShadow(
                      color: palette.imposterRed.withValues(alpha: 0.42),
                      blurRadius: 20,
                      offset: const Offset(0, 6),
                    ),
                  ]
                : const <BoxShadow>[],
          ),
          child: Row(
            children: <Widget>[
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: (isSelected ? Colors.white : palette.secondary)
                      .withValues(alpha: 0.16),
                  border: Border.all(
                    color: isSelected ? Colors.white : palette.secondary,
                  ),
                ),
                child: Center(
                  child: Icon(
                    isSelected
                        ? LucideIcons.crosshair
                        : (isSelf ? LucideIcons.lock : LucideIcons.user),
                    size: 18,
                    color: isSelected ? Colors.white : palette.secondary,
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: <Widget>[
                    Text(
                      player.name,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: isSelf
                            ? palette.textSecondary
                            : palette.textPrimary,
                      ),
                    ),
                    if (isSelf)
                      Text(
                        'Cannot vote for yourself',
                        style: Theme.of(
                          context,
                        ).textTheme.bodyMedium?.copyWith(fontSize: 11),
                      ),
                  ],
                ),
              ),
              if (isSelected)
                Icon(LucideIcons.circleCheck, color: palette.textPrimary),
            ],
          ),
        ),
      ),
    );
  }
}
