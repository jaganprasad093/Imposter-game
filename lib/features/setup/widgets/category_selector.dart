import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../domain/entities/word_category.dart';

/// Interactive category selection grid with neon highlight states.
class CategorySelector extends StatelessWidget {
  const CategorySelector({
    super.key,
    required this.selected,
    required this.palette,
    required this.onSelected,
  });

  final WordCategory selected;
  final AppPalette palette;
  final ValueChanged<WordCategory> onSelected;

  IconData _iconFor(WordCategory category) {
    return switch (category) {
      WordCategory.movies => LucideIcons.clapperboard,
      WordCategory.animals => LucideIcons.pawPrint,
      WordCategory.food => LucideIcons.utensils,
      WordCategory.countries => LucideIcons.globe,
      WordCategory.technology => LucideIcons.cpu,
      WordCategory.sports => LucideIcons.trophy,
      WordCategory.random => LucideIcons.shuffle,
      WordCategory.custom => LucideIcons.folderPlus,
    };
  }

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: WordCategory.values.map((WordCategory category) {
        final bool isSelected = category == selected;
        return GestureDetector(
          onTap: () => onSelected(category),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              gradient: isSelected ? palette.buttonGradient : null,
              color: isSelected
                  ? null
                  : palette.surfaceElevated.withValues(alpha: 0.6),
              border: Border.all(
                color: isSelected
                    ? Colors.white.withValues(alpha: 0.45)
                    : palette.glassBorder,
              ),
              boxShadow: isSelected
                  ? <BoxShadow>[
                      BoxShadow(
                        color: palette.primary.withValues(alpha: 0.35),
                        blurRadius: 14,
                        offset: const Offset(0, 4),
                      ),
                    ]
                  : const <BoxShadow>[],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Icon(
                  _iconFor(category),
                  size: 16,
                  color: isSelected ? palette.textPrimary : palette.secondary,
                ),
                const SizedBox(width: 8),
                Text(
                  category.label,
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    fontSize: 13,
                    color: isSelected
                        ? palette.textPrimary
                        : palette.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }
}
