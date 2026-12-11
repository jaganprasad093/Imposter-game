import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../data/datasources/local_storage_datasource.dart';
import '../../data/datasources/word_pack_datasource.dart';
import '../../data/repositories/game_repository_impl.dart';
import '../../data/repositories/settings_repository_impl.dart';
import '../../data/repositories/statistics_repository_impl.dart';
import '../../data/repositories/word_pack_repository_impl.dart';
import '../../domain/repositories/game_repository.dart';
import '../../domain/repositories/settings_repository.dart';
import '../../domain/repositories/statistics_repository.dart';
import '../../domain/repositories/word_pack_repository.dart';
import '../../domain/usecases/assign_roles_and_word_usecase.dart';
import '../../domain/usecases/calculate_vote_result_usecase.dart';
import '../../domain/usecases/evaluate_elimination_and_winner_usecase.dart';
import '../../domain/usecases/evaluate_imposter_guess_usecase.dart';
import '../../domain/usecases/validate_game_config_usecase.dart';
import 'audio_service.dart';
import 'haptic_service.dart';

final Provider<Future<SharedPreferences>> sharedPreferencesProvider =
    Provider<Future<SharedPreferences>>((Ref ref) {
      return SharedPreferences.getInstance();
    });

final Provider<LocalStorageDataSource> localStorageDataSourceProvider =
    Provider<LocalStorageDataSource>((Ref ref) {
      return LocalStorageDataSource(ref.watch(sharedPreferencesProvider));
    });

final Provider<WordPackDataSource> wordPackDataSourceProvider =
    Provider<WordPackDataSource>((Ref ref) {
      return const WordPackDataSource();
    });

final Provider<GameRepository> gameRepositoryProvider =
    Provider<GameRepository>((Ref ref) {
      return GameRepositoryImpl();
    });

final Provider<SettingsRepository> settingsRepositoryProvider =
    Provider<SettingsRepository>((Ref ref) {
      return SettingsRepositoryImpl(ref.watch(localStorageDataSourceProvider));
    });

final Provider<StatisticsRepository> statisticsRepositoryProvider =
    Provider<StatisticsRepository>((Ref ref) {
      return StatisticsRepositoryImpl(
        ref.watch(localStorageDataSourceProvider),
      );
    });

final Provider<WordPackRepository> wordPackRepositoryProvider =
    Provider<WordPackRepository>((Ref ref) {
      return WordPackRepositoryImpl(
        storage: ref.watch(localStorageDataSourceProvider),
        wordPackDataSource: ref.watch(wordPackDataSourceProvider),
      );
    });

final Provider<AudioService> audioServiceProvider = Provider<AudioService>((
  Ref ref,
) {
  final AudioplayersAudioService service = AudioplayersAudioService();
  ref.onDispose(service.dispose);
  return service;
});

final Provider<HapticService> hapticServiceProvider = Provider<HapticService>((
  Ref ref,
) {
  return FlutterHapticService();
});

final Provider<ValidateGameConfigUseCase> validateGameConfigUseCaseProvider =
    Provider<ValidateGameConfigUseCase>((Ref ref) {
      return const ValidateGameConfigUseCase();
    });

final Provider<AssignRolesAndWordUseCase> assignRolesAndWordUseCaseProvider =
    Provider<AssignRolesAndWordUseCase>((Ref ref) {
      return AssignRolesAndWordUseCase(
        wordPackRepository: ref.watch(wordPackRepositoryProvider),
      );
    });

final Provider<CalculateVoteResultUseCase> calculateVoteResultUseCaseProvider =
    Provider<CalculateVoteResultUseCase>((Ref ref) {
      return const CalculateVoteResultUseCase();
    });

final Provider<EvaluateEliminationAndWinnerUseCase>
evaluateEliminationAndWinnerUseCaseProvider =
    Provider<EvaluateEliminationAndWinnerUseCase>((Ref ref) {
      return const EvaluateEliminationAndWinnerUseCase();
    });

final Provider<EvaluateImposterGuessUseCase>
evaluateImposterGuessUseCaseProvider = Provider<EvaluateImposterGuessUseCase>((
  Ref ref,
) {
  return const EvaluateImposterGuessUseCase();
});
