import '../../../domain/entities/game_statistics.dart';

/// Immutable UI state for the Home screen.
class HomeState {
  const HomeState({
    this.statistics = const GameStatistics(),
    this.isLoading = true,
    this.errorMessage,
  });

  final GameStatistics statistics;
  final bool isLoading;
  final String? errorMessage;

  HomeState copyWith({
    GameStatistics? statistics,
    bool? isLoading,
    String? errorMessage,
    bool clearError = false,
  }) {
    return HomeState(
      statistics: statistics ?? this.statistics,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}
