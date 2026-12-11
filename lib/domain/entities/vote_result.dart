/// Outcome of tallying votes in a single voting phase.
enum VoteOutcomeType { eliminated, tie }

/// Aggregated tally and outcome of a voting round.
class VoteResult {
  const VoteResult({
    required this.voteCounts,
    required this.outcomeType,
    required this.tiedPlayerIds,
    this.eliminatedPlayerId,
    this.isTieBreakRound = false,
  });

  final Map<String, int> voteCounts;
  final VoteOutcomeType outcomeType;
  final List<String> tiedPlayerIds;
  final String? eliminatedPlayerId;
  final bool isTieBreakRound;

  bool get isTie => outcomeType == VoteOutcomeType.tie;
}
