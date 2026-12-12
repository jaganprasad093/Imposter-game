import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/constants/app_routes.dart';
import '../../../core/services/router_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/game_validators.dart';
import '../../../domain/entities/custom_word_pack.dart';
import '../../../domain/entities/word_category.dart';
import '../../../shared/animations/floating_particles_background.dart';
import '../../../shared/widgets/animated_gradient_button.dart';
import '../../../shared/widgets/glass_card.dart';
import '../../../shared/widgets/neon_badge.dart';
import '../../reveal/viewmodels/reveal_viewmodel.dart';
import '../../settings/viewmodels/settings_viewmodel.dart';
import '../models/setup_state.dart';
import '../viewmodels/setup_viewmodel.dart';
import '../widgets/category_selector.dart';
import '../widgets/custom_pack_sheet.dart';
import '../widgets/player_card_tile.dart';

/// Game configuration screen for players, imposters, categories, difficulty, and custom packs.
class SetupScreen extends ConsumerWidget {
  const SetupScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppPalette palette = ref.watch(paletteProvider);
    final SetupState state = ref.watch(setupViewModelProvider);
    final SetupViewModel vm = ref.read(setupViewModelProvider.notifier);
    final double intensity = ref.watch(
      settingsViewModelProvider.select(
        (s) => s.settings.animationIntensity.multiplier,
      ),
    );
    final int maxImposters = GameValidators.maxAllowedImposters(
      state.playerCount,
    );

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text('GAME SETUP'),
        leading: IconButton(
          icon: const Icon(LucideIcons.arrowLeft),
          onPressed: () => context.popOrGoHome(),
        ),
      ),
      body: FloatingParticlesBackground(
        palette: palette,
        intensity: intensity,
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 640),
              child: Column(
                children: <Widget>[
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: <Widget>[
                          _SectionCard(
                            palette: palette,
                            title: 'SQUAD SIZE & IMPOSTERS',
                            icon: LucideIcons.users,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: <Widget>[
                                    Text(
                                      'Players',
                                      style: Theme.of(
                                        context,
                                      ).textTheme.titleMedium,
                                    ),
                                    NeonBadge(
                                      label: '${state.playerCount} PLAYERS',
                                      color: palette.secondary,
                                    ),
                                  ],
                                ),
                                Slider(
                                  value: state.playerCount.toDouble(),
                                  min: AppConstants.minPlayers.toDouble(),
                                  max: AppConstants.maxPlayers.toDouble(),
                                  divisions:
                                      AppConstants.maxPlayers -
                                      AppConstants.minPlayers,
                                  onChanged: (double val) =>
                                      vm.setPlayerCount(val.round()),
                                ),
                                const SizedBox(height: 10),
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: <Widget>[
                                    Text(
                                      'Imposters',
                                      style: Theme.of(
                                        context,
                                      ).textTheme.titleMedium,
                                    ),
                                    const SizedBox(width: 8),
                                    Flexible(
                                      child: Text(
                                        'Max $maxImposters for ${state.playerCount} players',
                                        textAlign: TextAlign.end,
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodyMedium
                                            ?.copyWith(fontSize: 12),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 10),
                                Row(
                                  children: List<Widget>.generate(
                                    AppConstants.maxImposters,
                                    (int i) {
                                      final int count = i + 1;
                                      final bool allowed =
                                          count <= maxImposters;
                                      final bool selected =
                                          state.imposterCount == count;
                                      return Expanded(
                                        child: Padding(
                                          padding: EdgeInsets.only(
                                            right: i < 2 ? 10 : 0,
                                          ),
                                          child: GestureDetector(
                                            onTap: allowed
                                                ? () =>
                                                      vm.setImposterCount(count)
                                                : null,
                                            child: AnimatedContainer(
                                              duration: const Duration(
                                                milliseconds: 180,
                                              ),
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                    vertical: 12,
                                                  ),
                                              decoration: BoxDecoration(
                                                borderRadius:
                                                    BorderRadius.circular(14),
                                                gradient: selected
                                                    ? palette.imposterGradient
                                                    : null,
                                                color: selected
                                                    ? null
                                                    : palette.surfaceElevated
                                                          .withValues(
                                                            alpha: allowed
                                                                ? 0.6
                                                                : 0.25,
                                                          ),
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
                                                  '$count Imposter${count > 1 ? 's' : ''}',
                                                  style: Theme.of(context)
                                                      .textTheme
                                                      .labelLarge
                                                      ?.copyWith(
                                                        fontSize: 13,
                                                        color: allowed
                                                            ? palette
                                                                  .textPrimary
                                                            : palette
                                                                  .textSecondary
                                                                  .withValues(
                                                                    alpha: 0.4,
                                                                  ),
                                                      ),
                                                ),
                                              ),
                                            ),
                                          ),
                                        ),
                                      );
                                    },
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 16),
                          _SectionCard(
                            palette: palette,
                            title: 'PLAYER ROSTER',
                            icon: LucideIcons.userPen,
                            child: Column(
                              children: List<Widget>.generate(
                                state.playerNames.length,
                                (int index) => Padding(
                                  padding: EdgeInsets.only(
                                    bottom: index < state.playerNames.length - 1
                                        ? 10
                                        : 0,
                                  ),
                                  child: PlayerCardTile(
                                    key: ValueKey<String>('player_slot_$index'),
                                    index: index,
                                    name: state.playerNames[index],
                                    palette: palette,
                                    onChanged: (String value) =>
                                        vm.updatePlayerName(index, value),
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),
                          _SectionCard(
                            palette: palette,
                            title: 'WORD CATEGORY',
                            icon: LucideIcons.layers,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                CategorySelector(
                                  selected: state.category,
                                  palette: palette,
                                  onSelected: vm.setCategory,
                                ),
                                if (state.category ==
                                    WordCategory.custom) ...<Widget>[
                                  const SizedBox(height: 16),
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: <Widget>[
                                      Text(
                                        'Custom Packs',
                                        style: Theme.of(
                                          context,
                                        ).textTheme.titleMedium,
                                      ),
                                      TextButton.icon(
                                        onPressed: () async {
                                          final ({
                                            String name,
                                            List<String> words,
                                          })?
                                          created = await CustomPackSheet.show(
                                            context,
                                            palette: palette,
                                          );
                                          if (created != null) {
                                            await vm.saveCustomPack(
                                              name: created.name,
                                              words: created.words,
                                            );
                                          }
                                        },
                                        icon: const Icon(
                                          LucideIcons.plus,
                                          size: 16,
                                        ),
                                        label: const Text('New Pack'),
                                      ),
                                    ],
                                  ),
                                  if (state.customPacks.isEmpty)
                                    Text(
                                      'No custom packs yet. Tap "New Pack" to create your own word deck.',
                                      style: Theme.of(
                                        context,
                                      ).textTheme.bodyMedium,
                                    )
                                  else
                                    ...state.customPacks.map((
                                      CustomWordPack pack,
                                    ) {
                                      final bool isSelected =
                                          pack.id == state.selectedCustomPackId;
                                      return Padding(
                                        padding: const EdgeInsets.only(top: 8),
                                        child: ListTile(
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(
                                              14,
                                            ),
                                            side: BorderSide(
                                              color: isSelected
                                                  ? palette.secondary
                                                  : palette.glassBorder,
                                            ),
                                          ),
                                          tileColor: palette.surfaceElevated
                                              .withValues(alpha: 0.5),
                                          onTap: () =>
                                              vm.selectCustomPack(pack.id),
                                          title: Text(pack.name),
                                          subtitle: Text(
                                            '${pack.words.length} words',
                                          ),
                                          trailing: IconButton(
                                            icon: Icon(
                                              LucideIcons.trash2,
                                              size: 18,
                                              color: palette.imposterRed,
                                            ),
                                            onPressed: () =>
                                                vm.deleteCustomPack(pack.id),
                                          ),
                                        ),
                                      );
                                    }),
                                ],
                              ],
                            ),
                          ),
                          const SizedBox(height: 16),
                          _SectionCard(
                            palette: palette,
                            title: 'DIFFICULTY & ROUNDS',
                            icon: LucideIcons.flame,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Row(
                                  children: GameDifficulty.values.map((
                                    GameDifficulty diff,
                                  ) {
                                    final bool selected =
                                        state.difficulty == diff;
                                    return Expanded(
                                      child: Padding(
                                        padding: EdgeInsets.only(
                                          right: diff != GameDifficulty.hard
                                              ? 8
                                              : 0,
                                        ),
                                        child: GestureDetector(
                                          onTap: () => vm.setDifficulty(diff),
                                          child: AnimatedContainer(
                                            duration: const Duration(
                                              milliseconds: 180,
                                            ),
                                            padding: const EdgeInsets.symmetric(
                                              vertical: 12,
                                              horizontal: 6,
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
                                                        alpha: 0.4,
                                                      )
                                                    : palette.glassBorder,
                                              ),
                                            ),
                                            child: Column(
                                              children: <Widget>[
                                                Text(
                                                  diff.label,
                                                  style: Theme.of(context)
                                                      .textTheme
                                                      .labelLarge
                                                      ?.copyWith(fontSize: 13),
                                                ),
                                                const SizedBox(height: 2),
                                                Text(
                                                  '${diff.defaultTurnSeconds}s turn',
                                                  style: Theme.of(context)
                                                      .textTheme
                                                      .bodyMedium
                                                      ?.copyWith(fontSize: 11),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                      ),
                                    );
                                  }).toList(),
                                ),
                                const SizedBox(height: 14),
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: <Widget>[
                                    Expanded(
                                      child: Text(
                                        'Clue Rounds Before Vote',
                                        style: Theme.of(
                                          context,
                                        ).textTheme.titleMedium,
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Row(
                                      children: List<Widget>.generate(3, (
                                        int i,
                                      ) {
                                        final int rounds = i + 1;
                                        final bool active =
                                            state.clueRounds == rounds;
                                        return Padding(
                                          padding: const EdgeInsets.only(
                                            left: 8,
                                          ),
                                          child: GestureDetector(
                                            onTap: () =>
                                                vm.setClueRounds(rounds),
                                            child: Container(
                                              width: 38,
                                              height: 36,
                                              decoration: BoxDecoration(
                                                borderRadius:
                                                    BorderRadius.circular(10),
                                                color: active
                                                    ? palette.secondary
                                                    : palette.surfaceElevated,
                                              ),
                                              child: Center(
                                                child: Text(
                                                  '$rounds',
                                                  style: Theme.of(context)
                                                      .textTheme
                                                      .labelLarge
                                                      ?.copyWith(
                                                        color: active
                                                            ? palette
                                                                  .backgroundDeep
                                                            : palette
                                                                  .textPrimary,
                                                      ),
                                                ),
                                              ),
                                            ),
                                          ),
                                        );
                                      }),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.fromLTRB(20, 10, 20, 18),
                    decoration: BoxDecoration(
                      color: palette.backgroundDeep.withValues(alpha: 0.85),
                      border: Border(
                        top: BorderSide(color: palette.glassBorder),
                      ),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        if (state.validationError != null) ...<Widget>[
                          Container(
                            margin: const EdgeInsets.only(bottom: 10),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 10,
                            ),
                            decoration: BoxDecoration(
                              color: palette.imposterRed.withValues(
                                alpha: 0.16,
                              ),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: palette.imposterRed.withValues(
                                  alpha: 0.5,
                                ),
                              ),
                            ),
                            child: Row(
                              children: <Widget>[
                                Icon(
                                  LucideIcons.circleAlert,
                                  size: 16,
                                  color: palette.imposterRed,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    state.validationError!,
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodyMedium
                                        ?.copyWith(color: palette.textPrimary),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                        AnimatedGradientButton(
                          label: 'START MISSION',
                          icon: LucideIcons.rocket,
                          palette: palette,
                          onPressed: () {
                            if (vm.startMatch()) {
                              ref
                                  .read(revealViewModelProvider.notifier)
                                  .syncFromRepository();
                              context.go(AppRoutes.reveal);
                            }
                          },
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
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({
    required this.palette,
    required this.title,
    required this.icon,
    required this.child,
  });

  final AppPalette palette;
  final String title;
  final IconData icon;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      palette: palette,
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Icon(icon, size: 16, color: palette.secondary),
              const SizedBox(width: 8),
              Text(
                title,
                style: Theme.of(
                  context,
                ).textTheme.labelSmall?.copyWith(color: palette.secondary),
              ),
            ],
          ),
          const SizedBox(height: 14),
          child,
        ],
      ),
    );
  }
}
