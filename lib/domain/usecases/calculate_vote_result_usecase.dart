import '../entities/player.dart';
import '../entities/vote_result.dart';

/// Tallies votes from eligible active players and detects eliminations or ties.
class CalculateVoteResultUseCase {
  const CalculateVoteResultUseCase();

  VoteResult call({
    required List<Player> eligibleVoters,
    required List<Player> eligibleCandidates,
    required Map<String, String> votesByVoterId,
    bool isTieBreakRound = false,
  }) {
    final Set<String> voterIds = eligibleVoters
        .where((Player p) => !p.isEliminated)
        .map((Player p) => p.id)
        .toSet();
    final Set<String> candidateIds = eligibleCandidates
        .where((Player p) => !p.isEliminated)
        .map((Player p) => p.id)
        .toSet();

    if (voterIds.isEmpty || candidateIds.isEmpty) {
      throw ArgumentError('Eligible voters and candidates must not be empty.');
    }

    if (votesByVoterId.length != voterIds.length) {
      throw ArgumentError('Every eligible voter must cast exactly one vote.');
    }

    final Map<String, int> counts = <String, int>{
      for (final String id in candidateIds) id: 0,
    };

    for (final MapEntry<String, String> entry in votesByVoterId.entries) {
      final String voterId = entry.key;
      final String targetId = entry.value;

      if (!voterIds.contains(voterId)) {
        throw ArgumentError('Ineligible voter: $voterId');
      }
      if (!candidateIds.contains(targetId)) {
        throw ArgumentError('Invalid vote target: $targetId');
      }
      if (voterId == targetId) {
        throw ArgumentError('Players cannot vote for themselves.');
      }

      counts[targetId] = (counts[targetId] ?? 0) + 1;
    }

    int maxVotes = -1;
    final List<String> topCandidates = <String>[];
    for (final MapEntry<String, int> entry in counts.entries) {
      if (entry.value > maxVotes) {
        maxVotes = entry.value;
        topCandidates
          ..clear()
          ..add(entry.key);
      } else if (entry.value == maxVotes) {
        topCandidates.add(entry.key);
      }
    }

    if (topCandidates.length == 1) {
      return VoteResult(
        voteCounts: counts,
        outcomeType: VoteOutcomeType.eliminated,
        tiedPlayerIds: const <String>[],
        eliminatedPlayerId: topCandidates.first,
        isTieBreakRound: isTieBreakRound,
      );
    }

    return VoteResult(
      voteCounts: counts,
      outcomeType: VoteOutcomeType.tie,
      tiedPlayerIds: List<String>.unmodifiable(topCandidates),
      isTieBreakRound: isTieBreakRound,
    );
  }
}
