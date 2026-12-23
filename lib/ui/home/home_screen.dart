import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:growcrafter_academy/app/game_session.dart';
import 'package:growcrafter_academy/core/sim/plant_state.dart';
import 'package:growcrafter_academy/core/state/game_state.dart';
import 'package:growcrafter_academy/l10n/generated/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// First screen of the Academy and live overview of the current game.
class HomeScreen extends ConsumerWidget {
  /// Creates the home screen.
  const HomeScreen({
    required this.onOpenSettings,
    required this.onOpenGame,
    this.showAppBar = true,
    super.key,
  });

  /// Opens the language and application settings.
  final ValueChanged<BuildContext> onOpenSettings;

  /// Opens the interactive grow-room scene.
  final ValueChanged<BuildContext> onOpenGame;

  /// Whether the dashboard renders its own app bar.
  final bool showAppBar;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final localizations = AppLocalizations.of(context)!;
    final game = ref.watch(gameSessionProvider);
    final plants = game?.plants ?? const [];
    final living = plants.where((p) => p.health > 0 && p.rootHealth > 0).length;
    final slots = game?.room.plantSlots ?? 3;
    final occupied = plants.where((p) => p.slotIndex != null).length;
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: colors.surface,
      appBar: showAppBar
          ? AppBar(
              // l10n-ignore: App title is already defined by the application package.
              title: const Text('GrowCrafter Academy'),
              actions: [
                IconButton(
                  key: const Key('home-open-grow-room'),
                  onPressed: () => onOpenGame(context),
                  tooltip: localizations.menu_grow_room,
                  icon: const Icon(Icons.videogame_asset_outlined),
                ),
                IconButton(
                  onPressed: () => onOpenSettings(context),
                  tooltip: localizations.home_screen_settings_action,
                  icon: const Icon(Icons.settings_outlined),
                ),
                const SizedBox(width: 8),
              ],
            )
          : null,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Center(
            child: ConstrainedBox(
              key: const Key('home-content-constraints'),
              constraints: const BoxConstraints(maxWidth: 1200),
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      localizations.home_screen_eyebrow,
                      style: Theme.of(context).textTheme.labelLarge?.copyWith(
                        color: colors.primary,
                        letterSpacing: 1.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      localizations.home_screen_title,
                      style: Theme.of(context).textTheme.headlineMedium
                          ?.copyWith(fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      localizations.home_screen_description,
                      style: Theme.of(context).textTheme.bodyLarge
                          ?.copyWith(color: colors.onSurfaceVariant),
                    ),
                    const SizedBox(height: 24),
                    _WelcomePanel(hasPlants: plants.isNotEmpty),
                    const SizedBox(height: 24),
                    LayoutBuilder(
                      builder: (context, constraints) {
                        final columns = constraints.maxWidth >= 760
                            ? 3
                            : constraints.maxWidth >= 480
                            ? 2
                            : 1;
                        final width =
                            (constraints.maxWidth - 12 * (columns - 1)) /
                            columns;
                        return Wrap(
                          spacing: 12,
                          runSpacing: 12,
                          children: [
                            _StatCard(
                              width: width,
                              icon: Icons.eco_outlined,
                              label: 'Aktive Pflanzen',
                              value: living.toString(),
                              detail: localizations.home_screen_active_plants(
                                living,
                              ),
                              tint: colors.primaryContainer,
                            ),
                            _StatCard(
                              width: width,
                              icon: Icons.grid_view_rounded,
                              label: 'Freie Plätze',
                              value: (slots - occupied).toString(),
                              detail: 'von $slots Pflanzplätzen',
                              tint: colors.secondaryContainer,
                            ),
                            _StatCard(
                              width: width,
                              icon: Icons.stars_outlined,
                              label: 'Deine Coins',
                              value: (game?.wallet.coins ?? 0).toString(),
                              detail: 'Spielwährung',
                              tint: colors.tertiaryContainer,
                            ),
                          ],
                        );
                      },
                    ),
                    const SizedBox(height: 32),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            localizations.home_screen_plants_heading,
                            style: Theme.of(context).textTheme.titleLarge
                                ?.copyWith(fontWeight: FontWeight.w700),
                          ),
                        ),
                        // l10n-ignore: Dynamic counter/XP label pending ARB extraction
                        Text(
                          '$living / $slots',
                          style: Theme.of(context).textTheme.labelLarge
                              ?.copyWith(color: colors.onSurfaceVariant),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    LayoutBuilder(
                      builder: (context, constraints) {
                        final columns = constraints.maxWidth >= 760
                            ? 3
                            : constraints.maxWidth >= 480
                            ? 2
                            : 1;
                        const gap = 12.0;
                        final cardWidth =
                            (constraints.maxWidth - gap * (columns - 1)) /
                            columns;
                        return Wrap(
                          spacing: gap,
                          runSpacing: gap,
                          children: List.generate(slots, (index) {
                            PlantState? plant;
                            for (final candidate in plants) {
                              if (candidate.slotIndex == index) {
                                plant = candidate;
                                break;
                              }
                            }
                            return SizedBox(
                              width: cardWidth,
                              child: _PlantSlotCard(
                                slot: index + 1,
                                plant: plant,
                              ),
                            );
                          }),
                        );
                      },
                    ),
                    const SizedBox(height: 32),
                    _RoomStatusPanel(game: game),
                    const SizedBox(height: 16),
                    _ProgressPanel(xp: (game?.progress['xp'] as int?) ?? 0),
                    const SizedBox(height: 24),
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

class _WelcomePanel extends StatelessWidget {
  const _WelcomePanel({required this.hasPlants});

  final bool hasPlants;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [colors.primaryContainer, colors.secondaryContainer],
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: colors.surface.withValues(alpha: 0.7),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Icon(
              Icons.energy_savings_leaf_rounded,
              size: 34,
              color: colors.primary,
            ),
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  hasPlants
                      ? 'Dein Garten wächst'
                      : 'Willkommen in deinem Grow-Raum',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: colors.onPrimaryContainer,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  hasPlants
                      ? 'Deine Pflanzen und ihr Zustand werden hier live angezeigt.'
                      : 'Hier verwaltest du deine Pflanzen und verfolgst jeden Entwicklungsschritt.',
                  style: Theme.of(context).textTheme.bodyMedium
                      ?.copyWith(color: colors.onPrimaryContainer),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.width,
    required this.icon,
    required this.label,
    required this.value,
    required this.detail,
    required this.tint,
  });

  final double width;
  final IconData icon;
  final String label;
  final String value;
  final String detail;
  final Color tint;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return SizedBox(
      width: width,
      child: Card(
        elevation: 0,
        color: colors.surfaceContainerHigh,
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CircleAvatar(
                backgroundColor: tint,
                foregroundColor: colors.onSurface,
                child: Icon(icon),
              ),
              const SizedBox(height: 16),
              Text(label, style: Theme.of(context).textTheme.labelLarge),
              const SizedBox(height: 4),
              Text(
                value,
                style: Theme.of(context).textTheme.headlineMedium
                    ?.copyWith(fontWeight: FontWeight.w800),
              ),
              Text(
                detail,
                style: Theme.of(context).textTheme.bodySmall
                    ?.copyWith(color: colors.onSurfaceVariant),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PlantSlotCard extends StatelessWidget {
  const _PlantSlotCard({required this.slot, required this.plant});

  final int slot;
  final PlantState? plant;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final localizations = AppLocalizations.of(context)!;
    final occupied = plant != null;
    return Card(
      elevation: 0,
      color: colors.surfaceContainerLow,
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  occupied
                      ? Icons.local_florist_rounded
                      : Icons.add_circle_outline,
                  color: occupied ? colors.primary : colors.onSurfaceVariant,
                ),
                const SizedBox(width: 8),
                // l10n-ignore: Slot number is a temporary dashboard label.
                Text(
                  'Platz $slot',
                  style: Theme.of(context).textTheme.labelLarge,
                ),
                const Spacer(),
                if (occupied)
                  ExcludeSemantics(
                    child: Icon(
                      Icons.check_circle_outline,
                      size: 16,
                      color: colors.primary,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              occupied ? plant!.strainId : 'Freier Pflanzplatz',
              style: Theme.of(context).textTheme.titleMedium
                  ?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 6),
            if (occupied) ...[
              // l10n-ignore: Growth stage labels are localized in the plant detail screen.
              Text('Phase: ${plant!.stage.name}'),
              const SizedBox(height: 12),
              _PlantMetric(
                label: 'Gesundheit',
                value: plant!.health,
                icon: plant!.health < 40 ? Icons.heart_broken : Icons.favorite,
              ),
              _PlantMetric(
                label: 'Feuchtigkeit',
                value: plant!.moisture,
                icon: Icons.water_drop_outlined,
              ),
              _PlantMetric(
                label: 'Nährstoffe',
                value: plant!.nutrients,
                icon: Icons.science_outlined,
              ),
            ] else
              Text(
                localizations.home_screen_empty_slot_message,
                style: Theme.of(context).textTheme.bodyMedium
                    ?.copyWith(color: colors.onSurfaceVariant),
              ),
          ],
        ),
      ),
    );
  }
}

class _PlantMetric extends StatelessWidget {
  const _PlantMetric({
    required this.label,
    required this.value,
    required this.icon,
  });

  final String label;
  final double value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Semantics(
      label: '$label: ${value.round()} %',
      child: ExcludeSemantics(
        child: Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    icon,
                    size: 16,
                    color: value < 40 ? colors.error : colors.primary,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      label,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ),
                  // l10n-ignore: Dynamic counter/XP label pending ARB extraction
                  Text(
                    '${value.round()} %',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
              const SizedBox(height: 4),
              LinearProgressIndicator(value: value / 100, minHeight: 6),
            ],
          ),
        ),
      ),
    );
  }
}

class _ProgressPanel extends StatelessWidget {
  const _ProgressPanel({required this.xp});

  final int xp;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Card(
      elevation: 0,
      color: colors.surfaceContainerLow,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          children: [
            Icon(
              Icons.workspace_premium_outlined,
              size: 32,
              color: colors.primary,
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // l10n-ignore: Dashboard section label; full UI localization follows in M8.
                  Text(
                    'Dein Fortschritt',
                    style: Theme.of(context).textTheme.titleMedium
                        ?.copyWith(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 4),
                  // l10n-ignore: Dynamic counter/XP label pending ARB extraction
                  Text('$xp XP gesammelt'),
                ],
              ),
            ),
            const Icon(Icons.trending_up_rounded),
          ],
        ),
      ),
    );
  }
}

class _RoomStatusPanel extends StatelessWidget {
  const _RoomStatusPanel({required this.game});

  final GameState? game;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = Theme.of(context).colorScheme;
    final state = game;
    final temperature = state?.room.environment.temperatureCelsius;
    final humidity = state?.room.environment.relativeHumidityPercent;
    final simulationTime = state == null
        ? null
        : DateTime.parse(state.sim['nowUtc']! as String).toLocal();

    return Card(
      elevation: 0,
      color: colors.surfaceContainerLow,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.home_screen_room_status,
              style: Theme.of(context).textTheme.titleMedium
                  ?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 24,
              runSpacing: 16,
              children: [
                _RoomStatusValue(
                  icon: Icons.home_work_outlined,
                  label: state?.room.tent == null
                      ? l10n.home_screen_tent_missing
                      : l10n.home_screen_tent_installed,
                  value: state?.room.tent ?? '—',
                ),
                _RoomStatusValue(
                  icon: Icons.devices_other_outlined,
                  label: l10n.home_screen_installed_equipment,
                  value: (state?.room.equipment.items.length ?? 0).toString(),
                ),
                _RoomStatusValue(
                  icon: Icons.thermostat_outlined,
                  label: l10n.home_screen_temperature,
                  value: temperature == null
                      ? '—'
                      : '${temperature.toStringAsFixed(1)} °C',
                ),
                _RoomStatusValue(
                  icon: Icons.water_drop_outlined,
                  label: l10n.home_screen_humidity,
                  value: humidity == null ? '—' : '${humidity.round()} %',
                ),
                _RoomStatusValue(
                  icon: Icons.schedule_outlined,
                  label: l10n.home_screen_simulation_time,
                  value: simulationTime == null
                      ? '—'
                      : MaterialLocalizations.of(context).formatTimeOfDay(
                          TimeOfDay.fromDateTime(simulationTime),
                        ),
                ),
                _RoomStatusValue(
                  icon: Icons.speed_outlined,
                  label: l10n.home_screen_speed_factor,
                  value: state?.time.permanentFactor.name ?? '—',
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _RoomStatusValue extends StatelessWidget {
  const _RoomStatusValue({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 180,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: Theme.of(context).colorScheme.primary),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: Theme.of(context).textTheme.bodySmall),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: Theme.of(context).textTheme.titleMedium
                      ?.copyWith(fontWeight: FontWeight.w700),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
