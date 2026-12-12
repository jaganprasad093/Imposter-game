import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/services/router_service.dart';

import '../../../core/theme/app_colors.dart';
import '../../../domain/entities/game_settings.dart';
import '../../../shared/animations/floating_particles_background.dart';
import '../../../shared/widgets/glass_card.dart';
import '../../../shared/widgets/status_view.dart';
import '../models/settings_state.dart';
import '../viewmodels/settings_viewmodel.dart';
import '../widgets/setting_tile.dart';

/// User preferences screen for audio, haptics, animation intensity, theme, and stats reset.
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  Future<void> _confirmReset(
    BuildContext context,
    AppPalette palette,
    SettingsViewModel vm,
  ) async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext ctx) {
        return AlertDialog(
          title: const Text('Reset Statistics?'),
          content: const Text(
            'This will clear total games, win rates, and player win leaderboards on this device.',
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(true),
              child: Text(
                'Reset',
                style: TextStyle(color: palette.imposterRed),
              ),
            ),
          ],
        );
      },
    );
    if (confirmed == true) {
      await vm.resetStatistics();
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppPalette palette = ref.watch(paletteProvider);
    final SettingsState state = ref.watch(settingsViewModelProvider);
    final SettingsViewModel vm = ref.read(settingsViewModelProvider.notifier);
    final GameSettings settings = state.settings;

    ref.listen<bool>(
      settingsViewModelProvider.select(
        (SettingsState s) => s.statsResetSuccess,
      ),
      (bool? prev, bool next) {
        if (next) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Game statistics reset.')),
          );
          vm.clearResetFlag();
        }
      },
    );

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text('SETTINGS'),
        leading: IconButton(
          icon: const Icon(LucideIcons.arrowLeft),
          onPressed: () => context.popOrGoHome(),
        ),
      ),
      body: FloatingParticlesBackground(
        palette: palette,
        intensity: settings.animationIntensity.multiplier,
        child: SafeArea(
          child: state.isLoading
              ? GameLoadingView(palette: palette)
              : Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 560),
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(20, 10, 20, 28),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: <Widget>[
                          GlassCard(
                            palette: palette,
                            padding: const EdgeInsets.all(18),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Text(
                                  'AUDIO & FEEDBACK',
                                  style: Theme.of(context).textTheme.labelSmall
                                      ?.copyWith(color: palette.secondary),
                                ),
                                const SizedBox(height: 14),
                                SettingSwitchTile(
                                  palette: palette,
                                  icon: LucideIcons.volume2,
                                  title: 'Sound Effects',
                                  subtitle: 'Card flips, timers, and votes',
                                  value: settings.soundEnabled,
                                  onChanged: vm.toggleSound,
                                ),
                                const Divider(height: 24),
                                SettingSwitchTile(
                                  palette: palette,
                                  icon: LucideIcons.vibrate,
                                  title: 'Haptic Feedback',
                                  subtitle: 'Tactile pulses on key actions',
                                  value: settings.hapticsEnabled,
                                  onChanged: vm.toggleHaptics,
                                ),
                                const Divider(height: 24),
                                SettingSwitchTile(
                                  palette: palette,
                                  icon: LucideIcons.music,
                                  title: 'Ambient Music',
                                  subtitle: 'Subtle dark synth atmosphere',
                                  value: settings.musicEnabled,
                                  onChanged: vm.toggleMusic,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 16),
                          GlassCard(
                            palette: palette,
                            padding: const EdgeInsets.all(18),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Text(
                                  'ANIMATION INTENSITY',
                                  style: Theme.of(context).textTheme.labelSmall
                                      ?.copyWith(color: palette.secondary),
                                ),
                                const SizedBox(height: 12),
                                Row(
                                  children: AnimationIntensity.values.map((
                                    AnimationIntensity level,
                                  ) {
                                    final bool selected =
                                        settings.animationIntensity == level;
                                    return Expanded(
                                      child: Padding(
                                        padding: EdgeInsets.only(
                                          right:
                                              level != AnimationIntensity.high
                                              ? 8
                                              : 0,
                                        ),
                                        child: GestureDetector(
                                          onTap: () =>
                                              vm.setAnimationIntensity(level),
                                          child: AnimatedContainer(
                                            duration: const Duration(
                                              milliseconds: 180,
                                            ),
                                            padding: const EdgeInsets.symmetric(
                                              vertical: 12,
                                            ),
                                            decoration: BoxDecoration(
                                              borderRadius:
                                                  BorderRadius.circular(14),
                                              gradient: selected
                                                  ? palette.buttonGradient
                                                  : null,
                                              color: selected
                                                  ? null
                                                  : palette.surfaceElevated
                                                        .withValues(alpha: 0.6),
                                              border: Border.all(
                                                color: selected
                                                    ? Colors.white.withValues(
                                                        alpha: 0.45,
                                                      )
                                                    : palette.glassBorder,
                                              ),
                                            ),
                                            child: Center(
                                              child: Text(
                                                level.label,
                                                style: Theme.of(context)
                                                    .textTheme
                                                    .labelLarge
                                                    ?.copyWith(fontSize: 13),
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                    );
                                  }).toList(),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 16),
                          GlassCard(
                            palette: palette,
                            padding: const EdgeInsets.all(18),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Text(
                                  'ACCENT THEME',
                                  style: Theme.of(context).textTheme.labelSmall
                                      ?.copyWith(color: palette.secondary),
                                ),
                                const SizedBox(height: 12),
                                ...AppAccentTheme.values.map((
                                  AppAccentTheme preset,
                                ) {
                                  final AppPalette preview =
                                      AppPalette.fromPreset(preset);
                                  final bool selected =
                                      settings.accentTheme == preset;
                                  return Padding(
                                    padding: const EdgeInsets.only(bottom: 10),
                                    child: GestureDetector(
                                      onTap: () => vm.setAccentTheme(preset),
                                      child: AnimatedContainer(
                                        duration: const Duration(
                                          milliseconds: 180,
                                        ),
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 14,
                                          vertical: 12,
                                        ),
                                        decoration: BoxDecoration(
                                          borderRadius: BorderRadius.circular(
                                            14,
                                          ),
                                          color: palette.surfaceElevated
                                              .withValues(alpha: 0.6),
                                          border: Border.all(
                                            color: selected
                                                ? preview.secondary
                                                : palette.glassBorder,
                                            width: selected ? 1.6 : 1,
                                          ),
                                        ),
                                        child: Row(
                                          children: <Widget>[
                                            Container(
                                              width: 24,
                                              height: 24,
                                              decoration: BoxDecoration(
                                                shape: BoxShape.circle,
                                                gradient:
                                                    preview.primaryGradient,
                                              ),
                                            ),
                                            const SizedBox(width: 12),
                                            Expanded(
                                              child: Text(
                                                preset.label,
                                                style: Theme.of(
                                                  context,
                                                ).textTheme.titleMedium,
                                              ),
                                            ),
                                            if (selected)
                                              Icon(
                                                LucideIcons.check,
                                                size: 18,
                                                color: preview.secondary,
                                              ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  );
                                }),
                              ],
                            ),
                          ),
                          const SizedBox(height: 16),
                          GlassCard(
                            palette: palette,
                            padding: const EdgeInsets.all(18),
                            borderColor: palette.imposterRed.withValues(
                              alpha: 0.4,
                            ),
                            child: Row(
                              children: <Widget>[
                                Icon(
                                  LucideIcons.trash2,
                                  color: palette.imposterRed,
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: <Widget>[
                                      Text(
                                        'Reset Statistics',
                                        style: Theme.of(
                                          context,
                                        ).textTheme.titleMedium,
                                      ),
                                      Text(
                                        'Clear all recorded match history',
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodyMedium
                                            ?.copyWith(fontSize: 12),
                                      ),
                                    ],
                                  ),
                                ),
                                TextButton(
                                  onPressed: () =>
                                      _confirmReset(context, palette, vm),
                                  child: Text(
                                    'RESET',
                                    style: TextStyle(
                                      color: palette.imposterRed,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
        ),
      ),
    );
  }
}
