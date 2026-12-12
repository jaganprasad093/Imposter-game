import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../features/gameplay/views/gameplay_screen.dart';
import '../../features/home/views/home_screen.dart';
import '../../features/results/views/results_screen.dart';
import '../../features/reveal/views/secret_reveal_screen.dart';
import '../../features/settings/views/settings_screen.dart';
import '../../features/setup/views/setup_screen.dart';
import '../../features/splash/views/splash_screen.dart';
import '../../features/voting/views/voting_screen.dart';
import '../constants/app_routes.dart';

final Provider<GoRouter> routerProvider = Provider<GoRouter>((Ref ref) {
  return GoRouter(
    initialLocation: AppRoutes.splash,
    routes: <RouteBase>[
      GoRoute(
        path: AppRoutes.splash,
        pageBuilder: (BuildContext context, GoRouterState state) =>
            _buildTransitionPage(
              key: state.pageKey,
              child: const SplashScreen(),
            ),
      ),
      GoRoute(
        path: AppRoutes.home,
        pageBuilder: (BuildContext context, GoRouterState state) =>
            _buildTransitionPage(key: state.pageKey, child: const HomeScreen()),
      ),
      GoRoute(
        path: AppRoutes.setup,
        pageBuilder: (BuildContext context, GoRouterState state) =>
            _buildTransitionPage(
              key: state.pageKey,
              child: const SetupScreen(),
            ),
      ),
      GoRoute(
        path: AppRoutes.reveal,
        pageBuilder: (BuildContext context, GoRouterState state) =>
            _buildTransitionPage(
              key: state.pageKey,
              child: const SecretRevealScreen(),
            ),
      ),
      GoRoute(
        path: AppRoutes.gameplay,
        pageBuilder: (BuildContext context, GoRouterState state) =>
            _buildTransitionPage(
              key: state.pageKey,
              child: const GameplayScreen(),
            ),
      ),
      GoRoute(
        path: AppRoutes.voting,
        pageBuilder: (BuildContext context, GoRouterState state) =>
            _buildTransitionPage(
              key: state.pageKey,
              child: const VotingScreen(),
            ),
      ),
      GoRoute(
        path: AppRoutes.results,
        pageBuilder: (BuildContext context, GoRouterState state) =>
            _buildTransitionPage(
              key: state.pageKey,
              child: const ResultsScreen(),
            ),
      ),
      GoRoute(
        path: AppRoutes.settings,
        pageBuilder: (BuildContext context, GoRouterState state) =>
            _buildTransitionPage(
              key: state.pageKey,
              child: const SettingsScreen(),
            ),
      ),
    ],
  );
});

/// Safe back navigation helpers when a route may be at the root of the stack.
extension SafeGoRouterNavigation on BuildContext {
  /// Pops the current route if possible, otherwise navigates to [AppRoutes.home].
  void popOrGoHome() {
    if (canPop()) {
      pop();
    } else {
      go(AppRoutes.home);
    }
  }
}

CustomTransitionPage<void> _buildTransitionPage({
  required LocalKey key,
  required Widget child,
}) {
  return CustomTransitionPage<void>(
    key: key,
    child: child,
    transitionDuration: const Duration(milliseconds: 360),
    reverseTransitionDuration: const Duration(milliseconds: 280),
    transitionsBuilder:
        (
          BuildContext context,
          Animation<double> animation,
          Animation<double> secondaryAnimation,
          Widget child,
        ) {
          final Animation<double> curved = CurvedAnimation(
            parent: animation,
            curve: Curves.easeOutCubic,
          );
          return FadeTransition(
            opacity: curved,
            child: SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(0.0, 0.04),
                end: Offset.zero,
              ).animate(curved),
              child: child,
            ),
          );
        },
  );
}
