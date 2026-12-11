import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/services/providers.dart';
import '../../../domain/entities/game_statistics.dart';
import '../models/home_state.dart';

final NotifierProvider<HomeViewModel, HomeState> homeViewModelProvider =
    NotifierProvider<HomeViewModel, HomeState>(HomeViewModel.new);

/// ViewModel supplying local statistics and refresh hooks for the Home screen.
class HomeViewModel extends Notifier<HomeState> {
  @override
  HomeState build() {
    Future<void>.microtask(refresh);
    return const HomeState();
  }

  Future<void> refresh() async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final GameStatistics stats = await ref
          .read(statisticsRepositoryProvider)
          .loadStatistics();
      state = state.copyWith(
        statistics: stats,
        isLoading: false,
        clearError: true,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Failed to load game statistics: $e',
      );
    }
  }
}
