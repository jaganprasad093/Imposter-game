import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_routes.dart';
import '../../../core/services/audio_service.dart';
import '../../../core/services/haptic_service.dart';
import '../../../core/services/providers.dart';
import '../../../domain/entities/game_session.dart';
import '../../../domain/entities/player.dart';
import '../../../domain/entities/vote_result.dart';
import '../../../domain/usecases/evaluate_elimination_and_winner_usecase.dart';
import '../models/voting_state.dart';

final NotifierProvider<VotingViewModel, VotingState> votingViewModelProvider =
    NotifierProvider<VotingViewModel, VotingState>(VotingViewModel.new);

/// ViewModel managing secret pass-and-play ballots, tallying, ties, and elimination reveal.
class VotingViewModel extends Notifier<VotingState> {
  AudioService get _audio => ref.read(audioServiceProvider);
  HapticService get _haptics => ref.read(hapticServiceProvider);

  @override
  VotingState build() {
    final GameSession? session = ref
        .read(gameRepositoryProvider)
        .currentSession;
    return _initialFor(session);
  }

  VotingState _initialFor(GameSession? session) {
    if (session == null) {
      return const VotingState();
    }
    final List<Player> active = session.activePlayers;
    return VotingState(
      session: session,
      phase: VotingPhase.passDevice,
      eligibleVoters: active,
      eligibleCandidates: active,
    );
  }

  void syncFromRepository() {
    final GameSession? session = ref
        .read(gameRepositoryProvider)
        .currentSession;
    state = _initialFor(session);
  }

  void beginVoterTurn() {
    _haptics.trigger(HapticType.light);
    _audio.playEffect(GameSound.tap);
    state = state.copyWith(
      phase: VotingPhase.casting,
      clearSelectedTarget: true,
      clearError: true,
    );
  }

  void selectCandidate(String candidateId) {
    final Player? voter = state.currentVoter;
    if (voter == null || state.phase != VotingPhase.casting) {
      return;
    }
    if (voter.id == candidateId) {
      _haptics.trigger(HapticType.heavy);
      state = state.copyWith(errorMessage: 'You cannot vote for yourself.');
      return;
    }
    _haptics.trigger(HapticType.selection);
    _audio.playEffect(GameSound.tap);
    state = state.copyWith(selectedTargetId: candidateId, clearError: true);
  }

  void confirmVote() {
    final Player? voter = state.currentVoter;
    final String? targetId = state.selectedTargetId;
    final GameSession? session = state.session;
    if (voter == null || targetId == null || session == null) {
      return;
    }
    if (state.votesByVoterId.containsKey(voter.id)) {
      state = state.copyWith(errorMessage: 'Duplicate vote prevented.');
      return;
    }

    _haptics.trigger(HapticType.medium);
    _audio.playEffect(GameSound.vote);

    final Map<String, String> updatedVotes = Map<String, String>.from(
      state.votesByVoterId,
    )..[voter.id] = targetId;

    final int nextVoterIdx = state.currentVoterIndex + 1;
    if (nextVoterIdx < state.eligibleVoters.length) {
      state = state.copyWith(
        votesByVoterId: updatedVotes,
        currentVoterIndex: nextVoterIdx,
        phase: VotingPhase.passDevice,
        clearSelectedTarget: true,
        clearError: true,
      );
      return;
    }

    _finalizeBallot(session: session, votes: updatedVotes);
  }

  void _finalizeBallot({
    required GameSession session,
    required Map<String, String> votes,
  }) {
    try {
      final VoteResult result = ref.read(calculateVoteResultUseCaseProvider)(
        eligibleVoters: state.eligibleVoters,
        eligibleCandidates: state.eligibleCandidates,
        votesByVoterId: votes,
        isTieBreakRound: state.isTieBreakRound,
      );

      final ({GameSession session, PostVoteResolution resolution}) outcome = ref
          .read(
            evaluateEliminationAndWinnerUseCaseProvider,
          )(session: session, voteResult: result);

      ref.read(gameRepositoryProvider).saveSession(outcome.session);
      _haptics.trigger(HapticType.heavy);

      state = state.copyWith(
        session: outcome.session,
        votesByVoterId: votes,
        voteResult: result,
        resolution: outcome.resolution,
        phase: VotingPhase.tally,
        clearSelectedTarget: true,
        clearError: true,
      );
    } catch (e) {
      state = state.copyWith(errorMessage: 'Voting error: $e');
    }
  }

  /// Advances from vote count tally to either a tie-breaker revote or elimination reveal.
  void proceedFromTally() {
    final VoteResult? result = state.voteResult;
    final GameSession? session = state.session;
    if (result == null || session == null) {
      return;
    }

    if (state.resolution == PostVoteResolution.needsTieBreaker) {
      final Set<String> tiedIds = result.tiedPlayerIds.toSet();
      final List<Player> tiedCandidates = session.activePlayers
          .where((Player p) => tiedIds.contains(p.id))
          .toList();

      // If all active players are tied (e.g., 2-way tie with 2 active shouldn't happen,
      // but if 3-way tie), all active players can still vote for someone other than themselves.
      _haptics.trigger(HapticType.medium);
      _audio.playEffect(GameSound.tap);

      state = state.copyWith(
        phase: VotingPhase.passDevice,
        eligibleVoters: session.activePlayers,
        eligibleCandidates: tiedCandidates,
        currentVoterIndex: 0,
        votesByVoterId: const <String, String>{},
        isTieBreakRound: true,
        clearSelectedTarget: true,
        clearVoteResult: true,
        clearResolution: true,
        clearError: true,
      );
      return;
    }

    if (result.outcomeType == VoteOutcomeType.tie) {
      // Second tie -> deadlock end of match, no single player eliminated.
      state = state.copyWith(phase: VotingPhase.eliminatedReveal);
      return;
    }

    final Player? eliminated = session.lastEliminatedPlayer;
    if (eliminated != null) {
      _audio.playEffect(
        eliminated.isImposter ? GameSound.victory : GameSound.imposterReveal,
      );
      _haptics.trigger(HapticType.heavy);
    }
    state = state.copyWith(phase: VotingPhase.eliminatedReveal);
  }

  /// Returns the destination route after viewing the elimination reveal.
  String nextRouteAfterReveal() {
    switch (state.resolution) {
      case PostVoteResolution.continueNextRound:
        return AppRoutes.gameplay;
      case PostVoteResolution.needsImposterWordGuess:
      case PostVoteResolution.matchFinished:
      case PostVoteResolution.needsTieBreaker:
      case null:
        return AppRoutes.results;
    }
  }
}
