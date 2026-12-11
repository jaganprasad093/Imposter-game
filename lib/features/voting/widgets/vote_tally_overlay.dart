import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../domain/entities/player.dart';
import '../../../domain/entities/vote_result.dart';
import '../../../shared/widgets/glass_card.dart';

/// Displays animated vote tally bars after all players have cast their votes.
class VoteTallyOverlay extends StatelessWidget {
  const VoteTallyOverlay({
    super.key,
    required this.palette,
    required this.candidates,
    required this.voteResult,
  });

  final AppPalette palette;
  final List<Player> candidates;
  final VoteResult voteResult;

  @override
  Widget build(BuildContext context) {
    final int maxVotes = voteResult.voteCounts.values.fold<int>(
      1,
      (int prev, int curr) => curr > prev ? curr : prev,
    );

    final List<Player> sorted = List<Player>.from(candidates)
      ..sort((Player a, Player b) {
        final int aVotes = voteResult.voteCounts[a.id] ?? 0;
        final int bVotes = voteResult.voteCounts[b.id] ?? 0;
        return bVotes.compareTo(aVotes);
      });

    return GlassCard(
      palette: palette,
      padding: const EdgeInsets.all(20),
      glowColor: voteResult.isTie ? palette.warningAmber : palette.accentPink,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              Icon(
                voteResult.isTie ? LucideIcons.scale : LucideIcons.barChart3,
                color: voteResult.isTie
                    ? palette.warningAmber
                    : palette.accentPink,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  voteResult.isTie ? 'TIE DETECTED!' : 'BALLOT RESULTS',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            voteResult.isTie
                ? (voteResult.isTieBreakRound
                      ? 'Second consecutive tie! Vote deadlocked.'
                      : 'Multiple players tied for top votes. A tie-breaker revote is required.')
                : 'Majority vote reached. Ready to reveal identity.',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 18),
          ...sorted.map((Player candidate) {
            final int count = voteResult.voteCounts[candidate.id] ?? 0;
            final double fraction = maxVotes == 0 ? 0 : count / maxVotes;
            final bool isTop =
                candidate.id == voteResult.eliminatedPlayerId ||
                voteResult.tiedPlayerIds.contains(candidate.id);
            final Color barColor = isTop
                ? (voteResult.isTie
                      ? palette.warningAmber
                      : palette.imposterRed)
                : palette.secondary;

            return Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: <Widget>[
                      Text(
                        candidate.name,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      Text(
                        '$count vote${count == 1 ? '' : 's'}',
                        style: Theme.of(
                          context,
                        ).textTheme.labelLarge?.copyWith(color: barColor),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(999),
                    child: TweenAnimationBuilder<double>(
                      tween: Tween<double>(begin: 0, end: fraction),
                      duration: const Duration(milliseconds: 520),
                      curve: Curves.easeOutCubic,
                      builder: (BuildContext context, double val, Widget? _) {
                        return LinearProgressIndicator(
                          value: val,
                          minHeight: 10,
                          backgroundColor: palette.surfaceElevated,
                          valueColor: AlwaysStoppedAnimation<Color>(barColor),
                        );
                      },
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }
}
