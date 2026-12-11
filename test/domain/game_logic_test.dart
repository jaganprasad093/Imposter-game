import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:imposter_party/core/utils/game_validators.dart';
import 'package:imposter_party/core/utils/word_matcher.dart';
import 'package:imposter_party/data/datasources/word_pack_datasource.dart';
import 'package:imposter_party/domain/entities/custom_word_pack.dart';
import 'package:imposter_party/domain/entities/game_config.dart';
import 'package:imposter_party/domain/entities/game_session.dart';
import 'package:imposter_party/domain/entities/player.dart';
import 'package:imposter_party/domain/entities/vote_result.dart';
import 'package:imposter_party/domain/entities/word_category.dart';
import 'package:imposter_party/domain/repositories/word_pack_repository.dart';
import 'package:imposter_party/domain/usecases/assign_roles_and_word_usecase.dart';
import 'package:imposter_party/domain/usecases/calculate_vote_result_usecase.dart';
import 'package:imposter_party/domain/usecases/evaluate_elimination_and_winner_usecase.dart';
import 'package:imposter_party/domain/usecases/evaluate_imposter_guess_usecase.dart';
import 'package:imposter_party/domain/usecases/validate_game_config_usecase.dart';

class _FakeWordPackRepository implements WordPackRepository {
  final WordPackDataSource _dataSource = const WordPackDataSource();

  @override
  Future<void> deleteCustomPack(String packId) async {}

  @override
  List<String> getBuiltInWords({
    required WordCategory category,
    required GameDifficulty difficulty,
  }) {
    return _dataSource.getBuiltInWords(
      category: category,
      difficulty: difficulty,
    );
  }

  @override
  Future<List<CustomWordPack>> loadCustomPacks() async =>
      const <CustomWordPack>[];

  @override
  Future<void> saveCustomPack(CustomWordPack pack) async {}
}

void main() {
  group('GameValidators & ValidateGameConfigUseCase', () {
    const ValidateGameConfigUseCase validate = ValidateGameConfigUseCase();

    test('caps max imposters based on player count', () {
      expect(GameValidators.maxAllowedImposters(3), 1);
      expect(GameValidators.maxAllowedImposters(5), 1);
      expect(GameValidators.maxAllowedImposters(6), 2);
      expect(GameValidators.maxAllowedImposters(8), 2);
      expect(GameValidators.maxAllowedImposters(9), 3);
      expect(GameValidators.maxAllowedImposters(12), 3);
    });

    test('rejects duplicate or empty player names', () {
      const GameConfig duplicate = GameConfig(
        playerNames: <String>['Alice', 'alice', 'Bob'],
        imposterCount: 1,
        category: WordCategory.movies,
        difficulty: GameDifficulty.easy,
      );
      expect(validate(config: duplicate), isNotNull);

      const GameConfig empty = GameConfig(
        playerNames: <String>['Alice', '  ', 'Bob'],
        imposterCount: 1,
        category: WordCategory.movies,
        difficulty: GameDifficulty.easy,
      );
      expect(validate(config: empty), isNotNull);
    });

    test('validates custom category requires non-empty pack', () {
      const GameConfig config = GameConfig(
        playerNames: <String>['A', 'B', 'C', 'D'],
        imposterCount: 1,
        category: WordCategory.custom,
        difficulty: GameDifficulty.medium,
      );
      expect(validate(config: config), isNotNull);
      expect(
        validate(
          config: config,
          selectedCustomPack: const CustomWordPack(
            id: '1',
            name: 'Party',
            words: <String>['Laser'],
          ),
        ),
        isNull,
      );
    });
  });

  group('AssignRolesAndWordUseCase', () {
    test(
      'assigns exact unique imposters and hides secret word from imposters',
      () {
        final AssignRolesAndWordUseCase assign = AssignRolesAndWordUseCase(
          wordPackRepository: _FakeWordPackRepository(),
          random: Random(7),
        );
        const GameConfig config = GameConfig(
          playerNames: <String>['P1', 'P2', 'P3', 'P4', 'P5', 'P6'],
          imposterCount: 2,
          category: WordCategory.animals,
          difficulty: GameDifficulty.medium,
        );

        final GameSession session = assign(config: config);
        final List<Player> imposters = session.players
            .where((Player p) => p.isImposter)
            .toList();
        final List<Player> crew = session.players
            .where((Player p) => !p.isImposter)
            .toList();

        expect(imposters.length, 2);
        expect(crew.length, 4);
        expect(imposters.map((Player p) => p.id).toSet().length, 2);
        expect(session.secretWord, isNotEmpty);

        for (final Player imp in imposters) {
          expect(session.secretWordForPlayer(imp.id), isNull);
        }
        final Set<String?> crewWords = crew
            .map((Player c) => session.secretWordForPlayer(c.id))
            .toSet();
        expect(crewWords, <String?>{session.secretWord});
      },
    );

    test('uses custom word pack when custom category is selected', () {
      final AssignRolesAndWordUseCase assign = AssignRolesAndWordUseCase(
        wordPackRepository: _FakeWordPackRepository(),
        random: Random(1),
      );
      const CustomWordPack pack = CustomWordPack(
        id: 'pack_1',
        name: 'Sci-Fi',
        words: <String>['Warp Drive', 'Nebula', 'Cybernetics'],
      );
      const GameConfig config = GameConfig(
        playerNames: <String>['A', 'B', 'C', 'D'],
        imposterCount: 1,
        category: WordCategory.custom,
        difficulty: GameDifficulty.hard,
        selectedCustomPackId: 'pack_1',
      );

      final GameSession session = assign(config: config, customPack: pack);
      expect(pack.words.contains(session.secretWord), isTrue);
      expect(session.resolvedCategoryLabel, 'Custom: Sci-Fi');
    });
  });

  group('Voting & Elimination & Winner Determination', () {
    const CalculateVoteResultUseCase calculateVotes =
        CalculateVoteResultUseCase();
    const EvaluateEliminationAndWinnerUseCase evaluateElimination =
        EvaluateEliminationAndWinnerUseCase();
    const EvaluateImposterGuessUseCase evaluateGuess =
        EvaluateImposterGuessUseCase();

    GameSession buildSession({
      int count = 4,
      List<int> imposterIndices = const <int>[0],
    }) {
      final List<Player> players = List<Player>.generate(count, (int i) {
        return Player(
          id: 'p$i',
          name: 'Player $i',
          isImposter: imposterIndices.contains(i),
        );
      });
      return GameSession(
        sessionId: 's1',
        config: GameConfig(
          playerNames: players.map((Player p) => p.name).toList(),
          imposterCount: imposterIndices.length,
          category: WordCategory.food,
          difficulty: GameDifficulty.easy,
        ),
        players: players,
        turnOrderIds: players.map((Player p) => p.id).toList(),
        secretWord: 'Pizza',
        resolvedCategoryLabel: 'Food',
      );
    }

    test('eliminates majority target and triggers imposter word guess', () {
      final GameSession session = buildSession();
      final VoteResult voteResult = calculateVotes(
        eligibleVoters: session.activePlayers,
        eligibleCandidates: session.activePlayers,
        votesByVoterId: const <String, String>{
          'p0': 'p1',
          'p1': 'p0',
          'p2': 'p0',
          'p3': 'p0',
        },
      );

      expect(voteResult.isTie, isFalse);
      expect(voteResult.eliminatedPlayerId, 'p0');

      final ({GameSession session, PostVoteResolution resolution}) outcome =
          evaluateElimination(session: session, voteResult: voteResult);
      expect(outcome.resolution, PostVoteResolution.needsImposterWordGuess);
      expect(outcome.session.winner, isNull);

      final GameSession imposterSteal = evaluateGuess(
        session: outcome.session,
        guess: '  pizza! ',
      );
      expect(imposterSteal.winner, GameWinner.imposters);
      expect(imposterSteal.imposterGuessedCorrectly, isTrue);

      final GameSession crewWin = evaluateGuess(
        session: outcome.session,
        guess: 'Tacos',
      );
      expect(crewWin.winner, GameWinner.crew);
      expect(crewWin.imposterGuessedCorrectly, isFalse);
    });

    test('detects ties and handles second tie deadlock', () {
      final GameSession session = buildSession();
      final VoteResult firstTie = calculateVotes(
        eligibleVoters: session.activePlayers,
        eligibleCandidates: session.activePlayers,
        votesByVoterId: const <String, String>{
          'p0': 'p1',
          'p1': 'p0',
          'p2': 'p1',
          'p3': 'p0',
        },
      );

      expect(firstTie.isTie, isTrue);
      expect(firstTie.tiedPlayerIds, containsAll(<String>['p0', 'p1']));

      final ({GameSession session, PostVoteResolution resolution})
      firstOutcome = evaluateElimination(
        session: session,
        voteResult: firstTie,
      );
      expect(firstOutcome.resolution, PostVoteResolution.needsTieBreaker);

      final VoteResult secondTie = calculateVotes(
        eligibleVoters: session.activePlayers,
        eligibleCandidates: session.activePlayers
            .where((Player p) => firstTie.tiedPlayerIds.contains(p.id))
            .toList(),
        votesByVoterId: const <String, String>{
          'p0': 'p1',
          'p1': 'p0',
          'p2': 'p1',
          'p3': 'p0',
        },
        isTieBreakRound: true,
      );

      final ({GameSession session, PostVoteResolution resolution})
      secondOutcome = evaluateElimination(
        session: session,
        voteResult: secondTie,
      );
      expect(secondOutcome.resolution, PostVoteResolution.matchFinished);
      expect(secondOutcome.session.winner, GameWinner.imposters);
    });

    test('rejects self-votes and duplicate/missing ballots', () {
      final GameSession session = buildSession();
      expect(
        () => calculateVotes(
          eligibleVoters: session.activePlayers,
          eligibleCandidates: session.activePlayers,
          votesByVoterId: const <String, String>{
            'p0': 'p0',
            'p1': 'p0',
            'p2': 'p0',
            'p3': 'p0',
          },
        ),
        throwsArgumentError,
      );

      expect(
        () => calculateVotes(
          eligibleVoters: session.activePlayers,
          eligibleCandidates: session.activePlayers,
          votesByVoterId: const <String, String>{'p0': 'p1', 'p1': 'p0'},
        ),
        throwsArgumentError,
      );
    });

    test('grants imposter win when crewmate elimination creates parity', () {
      final GameSession session = buildSession(count: 3);
      final VoteResult voteResult = calculateVotes(
        eligibleVoters: session.activePlayers,
        eligibleCandidates: session.activePlayers,
        votesByVoterId: const <String, String>{
          'p0': 'p1',
          'p1': 'p2',
          'p2': 'p1',
        },
      );
      final ({GameSession session, PostVoteResolution resolution}) outcome =
          evaluateElimination(session: session, voteResult: voteResult);
      expect(outcome.resolution, PostVoteResolution.matchFinished);
      expect(outcome.session.winner, GameWinner.imposters);
    });

    test('WordMatcher normalizes punctuation and casing', () {
      expect(
        WordMatcher.isMatch(guess: '  spider-man ', secretWord: 'Spider-Man'),
        isTrue,
      );
      expect(
        WordMatcher.isMatch(guess: 'batman', secretWord: 'Spider-Man'),
        isFalse,
      );
    });
  });
}
