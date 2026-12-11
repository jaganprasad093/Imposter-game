
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'core/constants/app_constants.dart';
import 'core/services/router_service.dart';
import 'core/theme/app_colors.dart';
import 'core/theme/app_theme.dart';
import 'features/settings/models/settings_state.dart';
import 'features/settings/viewmodels/settings_viewmodel.dart';

/// Root widget configuring [MaterialApp.router] with reactive dark theme and GoRouter.
class ImposterPartyApp extends ConsumerWidget {
  const ImposterPartyApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final GoRouter router = ref.watch(routerProvider);
    final AppAccentTheme accentTheme = ref.watch(
      settingsViewModelProvider.select(
        (SettingsState s) => s.settings.accentTheme,
      ),
    );

    return MaterialApp.router(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.build(accentTheme),
      routerConfig: router,
    );
  }
}
