import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../domain/entities/game_statistics.dart';
import '../../../shared/widgets/glass_card.dart';
import '../../../shared/widgets/status_view.dart';

/// Compact statistics card displayed on the Home screen.
class StatsSummaryCard extends StatelessWidget {
  const StatsSummaryCard({
    super.key,
    required this.palette,
    required this.statistics,
    required this.isLoading,
    this.errorMessage,
    this.onRetry,
  });

  final AppPalette palette;
  final GameStatistics statistics;
  final bool isLoading;
  final String? errorMessage;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return GlassCard(
        palette: palette,
        padding: const EdgeInsets.symmetric(vertical: 22, horizontal: 18),
        child: GameLoadingView(palette: palette, message: 'Loading stats...'),
      );
    }

    if (errorMessage != null) {
      return GlassCard(
        palette: palette,
        borderColor: palette.imposterRed.withValues(alpha: 0.45),
        child: Row(
          children: <Widget>[
            Icon(LucideIcons.triangleAlert, color: palette.imposterRed),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                errorMessage!,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ),
            if (onRetry != null)
              TextButton(onPressed: onRetry, child: const Text('Retry')),
          ],
        ),
      );
    }

    final MapEntry<String, int>? mvp = statistics.topPlayers.isNotEmpty
        ? statistics.topPlayers.first
        : null;

    return GlassCard(
      palette: palette,
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Icon(LucideIcons.trophy, size: 16, color: palette.secondary),
              const SizedBox(width: 8),
              Text(
                'ARENA STATS',
                style: Theme.of(
                  context,
                ).textTheme.labelSmall?.copyWith(color: palette.secondary),
              ),
              const Spacer(),
              if (mvp != null)
                Text(
                  'MVP: ${mvp.key} (${mvp.value}W)',
                  style: Theme.of(
                    context,
                  ).textTheme.labelSmall?.copyWith(color: palette.crewGreen),
                ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: <Widget>[
              Expanded(
                child: _StatMetric(
                  label: 'Games',
                  value: '${statistics.totalGames}',
                  color: palette.textPrimary,
                ),
              ),
              Expanded(
                child: _StatMetric(
                  label: 'Imposter Win',
                  value: '${statistics.imposterWinRate.toStringAsFixed(0)}%',
                  color: palette.accentPink,
                ),
              ),
              Expanded(
                child: _StatMetric(
                  label: 'Crew Win',
                  value: '${statistics.crewWinRate.toStringAsFixed(0)}%',
                  color: palette.crewGreen,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StatMetric extends StatelessWidget {
  const _StatMetric({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: <Widget>[
        Text(
          value,
          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
            color: color,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontSize: 12),
        ),
      ],
    );
  }
}
