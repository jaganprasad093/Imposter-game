import '../../../domain/entities/game_session.dart';
import '../../../domain/entities/player.dart';
import '../../../domain/entities/vote_result.dart';
import '../../../domain/usecases/evaluate_elimination_and_winner_usecase.dart';

/// Sequential steps inside the Voting screen.
enum VotingPhase { passDevice, casting, tally, eliminatedReveal }

/// Immutable UI state for pass-and-play voting and tie handling.
class VotingState {
  const VotingState({
    this.session,
    this.phase = VotingPhase.passDevice,
    this.eligibleVoters = const <Player>[],
    this.eligibleCandidates = const <Player>[],
    this.currentVoterIndex = 0,
    this.selectedTargetId,
    this.votesByVoterId = const <String, String>{},
    this.isTieBreakRound = false,
    this.voteResult,
    this.resolution,
    this.errorMessage,
  });

  final GameSession? session;
  final VotingPhase phase;
  final List<Player> eligibleVoters;
  final List<Player> eligibleCandidates;
  final int currentVoterIndex;
  final String? selectedTargetId;
  final Map<String, String> votesByVoterId;
  final bool isTieBreakRound;
  final VoteResult? voteResult;
  final PostVoteResolution? resolution;
  final String? errorMessage;

  Player? get currentVoter {
    if (eligibleVoters.isEmpty ||
        currentVoterIndex < 0 ||
        currentVoterIndex >= eligibleVoters.length) {
      return null;
    }
    return eligibleVoters[currentVoterIndex];
  }

  VotingState copyWith({
    GameSession? session,
    VotingPhase? phase,
    List<Player>? eligibleVoters,
    List<Player>? eligibleCandidates,
    int? currentVoterIndex,
    String? selectedTargetId,
    bool clearSelectedTarget = false,
    Map<String, String>? votesByVoterId,
    bool? isTieBreakRound,
    VoteResult? voteResult,
    bool clearVoteResult = false,
    PostVoteResolution? resolution,
    bool clearResolution = false,
    String? errorMessage,
    bool clearError = false,
  }) {
    return VotingState(
      session: session ?? this.session,
      phase: phase ?? this.phase,
      eligibleVoters: eligibleVoters ?? this.eligibleVoters,
      eligibleCandidates: eligibleCandidates ?? this.eligibleCandidates,
      currentVoterIndex: currentVoterIndex ?? this.currentVoterIndex,
      selectedTargetId: clearSelectedTarget
          ? null
          : (selectedTargetId ?? this.selectedTargetId),
      votesByVoterId: votesByVoterId ?? this.votesByVoterId,
      isTieBreakRound: isTieBreakRound ?? this.isTieBreakRound,
      voteResult: clearVoteResult ? null : (voteResult ?? this.voteResult),
      resolution: clearResolution ? null : (resolution ?? this.resolution),
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}
