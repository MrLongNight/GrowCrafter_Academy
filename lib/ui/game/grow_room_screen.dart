import 'dart:async';
import 'dart:convert';

import 'package:collection/collection.dart';
import 'package:flutter/foundation.dart' show defaultTargetPlatform, kIsWeb;
import 'package:flutter/services.dart';
import 'package:flame/game.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:growcrafter_academy/app/game_session.dart';
import 'package:growcrafter_academy/core/economy/inventory.dart';
import 'package:growcrafter_academy/core/economy/product_catalog.dart';
import 'package:growcrafter_academy/core/economy/seedshop_strain_mapping.dart';
import 'package:growcrafter_academy/core/journal/grow_journal.dart';
import 'package:growcrafter_academy/core/jobs/job_def.dart';
import 'package:growcrafter_academy/core/sim/actions/action_context.dart';
import 'package:growcrafter_academy/core/sim/actions/action_result.dart';
import 'package:growcrafter_academy/core/sim/actions/action_support.dart';
import 'package:growcrafter_academy/core/sim/actions/player_actions.dart';
import 'package:growcrafter_academy/core/sim/climate/tent_climate.dart';
import 'package:growcrafter_academy/core/sim/diagnosis/diagnosis.dart';
import 'package:growcrafter_academy/core/sim/genetics/strain_def.dart';
import 'package:growcrafter_academy/core/sim/plant_state.dart';
import 'package:growcrafter_academy/core/state/game_state.dart';
import 'package:growcrafter_academy/game/grow_room_game.dart';
import 'package:growcrafter_academy/l10n/generated/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// Landscape grow-room scene with live plant status and validated player actions.
class GrowRoomScreen extends ConsumerStatefulWidget {
  /// Creates the grow-room screen.
  const GrowRoomScreen({
    this.currentJob,
    this.utcOffsetFor,
    this.onOpenHarvest,
    this.onHapticFeedback,
    super.key,
  });

  /// Current job definition used to validate real-world shift availability.
  final JobDef? currentJob;

  /// Optional local UTC offset resolver for deterministic shift checks.
  final Duration Function(DateTime utcInstant)? utcOffsetFor;

  /// Opens the post-harvest workflow.
  final VoidCallback? onOpenHarvest;

  /// Optional haptic hook for embedding and deterministic widget tests.
  final VoidCallback? onHapticFeedback;

  @override
  ConsumerState<GrowRoomScreen> createState() => _GrowRoomScreenState();
}

class _GrowRoomScreenState extends ConsumerState<GrowRoomScreen> {
  late final GrowRoomGame _game;
  int _actionSequence = 0;
  double _wateringAmount = 250;
  int? _lightOnHour;
  int? _lightOffHour;
  final Map<String, double> _lampHeights = {};
  final Map<String, double> _fanSpeeds = {};

  @override
  void initState() {
    super.initState();
    _game = GrowRoomGame(
      plants: ref.read(gameSessionProvider)?.plants ?? const <PlantState>[],
    );
  }

  @override
  Widget build(BuildContext context) {
    final game = ref.watch(gameSessionProvider);
    final plants = game?.plants ?? const <PlantState>[];
    _game.updatePlants(plants);
    final localizations = AppLocalizations.of(context)!;
    final climate = _climateFor(game);

    return Scaffold(
      backgroundColor: const Color(0xFF101A18),
      body: Stack(
        children: [
          Positioned.fill(child: GameWidget(game: _game)),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      IconButton.filledTonal(
                        tooltip: _t(context, 'Zurück', 'Back'),
                        onPressed: () => Navigator.of(context).pop(),
                        icon: const Icon(Icons.arrow_back),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        localizations.grow_room_screen_title,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1.6,
                        ),
                      ),
                      const Spacer(),
                      if (widget.onOpenHarvest != null)
                        IconButton.filledTonal(
                          key: const Key('grow-open-harvest'),
                          tooltip: localizations.harvest_screen_title,
                          onPressed: widget.onOpenHarvest,
                          icon: const Icon(Icons.inventory_2_outlined),
                        ),
                      Text(
                        localizations.grow_room_screen_plant_count(
                          plants.length,
                        ),
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Expanded(
                    child: Container(
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: const Color(0xE612211D),
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: const Color(0x557FA58F)),
                      ),
                      child: game == null
                          ? Center(
                              child: Text(
                                _t(
                                  context,
                                  'Spielstand wird geladen.',
                                  'Loading game state.',
                                ),
                                style: const TextStyle(color: Colors.white),
                              ),
                            )
                          : ListView(
                              padding: const EdgeInsets.all(16),
                              children: [
                                if (game.player.jobId != null &&
                                    !_isAtHome(game))
                                  _workScheduleNotice(game),
                                _buildClimateCard(game, climate),
                                const SizedBox(height: 12),
                                _buildPlantsSection(game, climate),
                                const SizedBox(height: 12),
                                _buildEquipmentSection(game),
                                const SizedBox(height: 12),
                                _buildJournalSection(game),
                              ],
                            ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _workScheduleNotice(GameState game) {
    final hasDefinition =
        widget.currentJob != null && widget.currentJob!.id == game.player.jobId;
    return Card(
      color: const Color(0xFF594126),
      child: ListTile(
        leading: const Icon(Icons.schedule, color: Colors.white),
        title: Text(
          hasDefinition
              ? _t(
                  context,
                  'Während deiner Arbeitsschicht gesperrt',
                  'Locked during your work shift',
                )
              : _t(
                  context,
                  'Arbeitszeit-Prüfung derzeit nicht verfügbar',
                  'Work schedule is currently unavailable',
                ),
          style: const TextStyle(color: Colors.white),
        ),
        subtitle: Text(
          hasDefinition
              ? _t(
                  context,
                  'Pflegeaktionen sind nach Ende der Schicht wieder verfügbar.',
                  'Care actions become available again when your shift ends.',
                )
              : _t(
                  context,
                  'Für deinen ausgewählten Job fehlt noch ein hinterlegter Schichtplan. Aktionen bleiben vorsichtshalber gesperrt.',
                  'Your selected job has no configured shift schedule yet. Actions remain locked for safety.',
                ),
          style: const TextStyle(color: Colors.white70),
        ),
      ),
    );
  }

  Widget _buildClimateCard(GameState game, TentClimate climate) {
    final measured = _readMap(game.room.additionalFields['measuredClimate']);
    final temperature = _readNumber(
      measured?['temperatureCelsius'],
      climate.temperatureCelsius,
    );
    final humidity = _readNumber(
      measured?['relativeHumidityPercent'],
      climate.relativeHumidityPercent,
    );

    return Card(
      color: const Color(0xFF1D302A),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              _t(context, 'Klima im Zelt', 'Tent climate'),
              style: Theme.of(context).textTheme.titleMedium
                  ?.copyWith(color: Colors.white, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 28,
              runSpacing: 12,
              children: [
                _climateValue(
                  Icons.thermostat,
                  _t(context, 'Temperatur', 'Temperature'),
                  temperature.toStringAsFixed(1) + ' °C',
                ),
                _climateValue(
                  Icons.water_drop_outlined,
                  _t(context, 'Luftfeuchtigkeit', 'Humidity'),
                  humidity.toStringAsFixed(0) + ' %',
                ),
                _climateValue(
                  Icons.air,
                  _t(context, 'Luftaustausch', 'Air exchange'),
                  (climate.airExchangeEffectiveness * 100).round().toString() +
                      ' %',
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _climateValue(IconData icon, String label, String value) => Semantics(
    container: true,
    label: '$label: $value',
    child: ExcludeSemantics(
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: const Color(0xFFB5D9C2)),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: const TextStyle(color: Colors.white70)),
              Text(
                value,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ],
      ),
    ),
  );

  Widget _buildPlantsSection(GameState game, TentClimate climate) {
    final slots = game.room.plantSlots;
    return Card(
      color: const Color(0xFF1D302A),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              _t(context, 'Pflanzen & Pflanzplätze', 'Plants & grow slots'),
              style: Theme.of(context).textTheme.titleMedium
                  ?.copyWith(color: Colors.white, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 4),
            Text(
              _t(
                context,
                'Bis zu drei Plätze im Zelt',
                'Up to three slots in the tent',
              ),
              style: const TextStyle(color: Colors.white70),
            ),
            const SizedBox(height: 12),
            Text(
              _t(context, 'Gießmenge', 'Water amount') +
                  ': ' +
                  _wateringAmount.round().toString() +
                  ' ml',
              style: const TextStyle(color: Colors.white),
            ),
            Slider(
              value: _wateringAmount,
              min: 100,
              max: 1000,
              divisions: 18,
              label: _wateringAmount.round().toString() + ' ml',
              semanticFormatterCallback: (value) =>
                  value.round().toString() + ' ml',
              onChanged: (value) => setState(() => _wateringAmount = value),
            ),
            for (var slot = 0; slot < slots; slot++)
              _buildPlantSlot(
                game,
                climate,
                slot,
                game.plants
                    .where((plant) => plant.slotIndex == slot)
                    .firstOrNull,
              ),
            for (final plant in game.plants.where(
              (plant) => plant.slotIndex == null,
            ))
              _buildPlantCard(game, climate, plant, null),
            if (slots == 0)
              _emptyState(
                _t(
                  context,
                  'Installiere zuerst ein Grow-Zelt im Shop.',
                  'Install a grow tent from the shop first.',
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildPlantSlot(
    GameState game,
    TentClimate climate,
    int slot,
    PlantState? plant,
  ) {
    if (plant != null) return _buildPlantCard(game, climate, plant, slot);
    final canPlant =
        _canAct(game, 'genetics') &&
        game.room.tent != null &&
        ActionSupport.hasEquipment(game, 'pot');
    return Container(
      margin: const EdgeInsets.only(top: 8),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF263B34),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          const Icon(Icons.local_florist_outlined, color: Colors.white70),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              _t(
                context,
                'Pflanzplatz ${slot + 1} · Frei',
                'Grow slot ${slot + 1} · Empty',
              ),
              style: const TextStyle(color: Colors.white),
            ),
          ),
          FilledButton.tonalIcon(
            key: Key('grow-room-plant-slot-$slot'),
            onPressed: canPlant ? () => _openPlantSeedDialog(game, slot) : null,
            icon: const Icon(Icons.eco_outlined, size: 18),
            label: Text(_t(context, 'Pflanzen', 'Plant')),
          ),
        ],
      ),
    );
  }

  Future<void> _openPlantSeedDialog(GameState game, int slot) async {
    final catalogJson = jsonDecode(
      await rootBundle.loadString('assets/data/seedshop_catalog.json'),
    ) as Map<String, Object?>;
    final mappingJson = jsonDecode(
      await rootBundle.loadString('assets/data/seedshop_strain_mapping.json'),
    ) as Map<String, Object?>;
    if (!mounted) return;
    final catalog = ProductCatalog.fromJson(catalogJson);
    final mapping = SeedshopStrainMapping.fromJson(mappingJson);
    final owned = parseInventory(game.inventory);
    final candidates =
        <({ProductCatalogProduct product, StrainDef strain, int seedsLeft})>[];
    for (final entry in owned) {
      final product = catalog.productById(entry.itemId);
      final strainEntry = mapping.entryForProduct(entry.itemId);
      if (product == null ||
          strainEntry == null ||
          strainEntry.isClone ||
          !strainEntry.mvpPlayable) {
        continue;
      }
      final left = (entry.remainingUnits ?? entry.quantity).floor();
      if (left < 1) continue;
      candidates.add((
        product: product,
        strain: strainEntry.toStrainDef(tier: product.tier),
        seedsLeft: left,
      ));
    }
    var substrate = SubstrateType.preFertilized;
    await showDialog<void>(
      context: context,
      builder: (dc) => StatefulBuilder(
        builder: (dc, setDialogState) => AlertDialog(
          title: Text(
            _t(
              dc,
              'Samen in Platz ${slot + 1} pflanzen',
              'Plant seed in slot ${slot + 1}',
            ),
          ),
          content: candidates.isEmpty
              ? Text(
                  _t(
                    dc,
                    'Keine spielbaren Samen im Inventar. Kaufe zuerst '
                        'Saatgut im Seedshop (S02).',
                    'No playable seeds in inventory. Buy seeds in the '
                        'Seed shop (S02) first.',
                  ),
                  key: const Key('plant-seed-empty-notice'),
                )
              : SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SegmentedButton<SubstrateType>(
                        segments: [
                          ButtonSegment(
                            value: SubstrateType.light,
                            label: Text(_t(dc, 'Leicht', 'Light')),
                          ),
                          ButtonSegment(
                            value: SubstrateType.preFertilized,
                            label: Text(_t(dc, 'Vorgedüngt', 'Pre-fed')),
                          ),
                        ],
                        selected: {substrate},
                        onSelectionChanged: (s) =>
                            setDialogState(() => substrate = s.first),
                      ),
                      const SizedBox(height: 12),
                      for (final item in candidates)
                        ListTile(
                          key: Key('plant-seed-option-${item.product.id}'),
                          title: Text(item.product.name),
                          subtitle: Text(
                            _t(
                              dc,
                              '${item.seedsLeft} Samen verfügbar',
                              '${item.seedsLeft} seeds available',
                            ),
                          ),
                          trailing: FilledButton(
                            onPressed: () {
                              Navigator.of(dc).pop();
                              _runAction(
                                game,
                                (ctx, actionId) => PlayerActions.plantSeed(
                                  state: game,
                                  context: ctx,
                                  actionId: actionId,
                                  slot: slot,
                                  seedId: item.product.id,
                                  strain: item.strain,
                                  potSizeLiters: 11,
                                  substrate: substrate,
                                ),
                              );
                            },
                            child: Text(_t(dc, 'Einpflanzen', 'Plant')),
                          ),
                        ),
                    ],
                  ),
                ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dc).pop(),
              child: Text(_t(dc, 'Schließen', 'Close')),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPlantCard(
    GameState game,
    TentClimate climate,
    PlantState plant,
    int? slot,
  ) {
    final alive = plant.health > 0 && plant.rootHealth > 0;
    final wateringAvailable =
        alive &&
        _canAct(game, 'watering') &&
        ActionSupport.hasEquipment(game, 'wateringCan');
    final fertilizerAvailable =
        alive &&
        _canAct(game, 'nutrients') &&
        ActionSupport.hasInventoryItem(game, 'nutrient_set');
    final harvestAvailable =
        alive &&
        plant.stage == PlantStage.ripe &&
        _canAct(game, 'harvest') &&
        ActionSupport.hasEquipment(game, 'shears') &&
        widget.onOpenHarvest != null;
    final findings = Diagnosis.forPlant(plant, climate);

    return Container(
      margin: const EdgeInsets.only(top: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF263B34),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.eco_outlined, color: Color(0xFFB5D9C2)),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  _t(
                    context,
                    'Pflanze ' + (slot == null ? '–' : (slot + 1).toString()),
                    'Plant ' + (slot == null ? '–' : (slot + 1).toString()),
                  ),
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Text(
                _plantStage(plant.stage),
                style: const TextStyle(color: Colors.white70),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            plant.strainId + ' · ' + _plantAge(plant.ageSimSeconds),
            style: const TextStyle(color: Colors.white70),
          ),
          const SizedBox(height: 12),
          _plantMetric(
            _t(context, 'Gesundheit', 'Health'),
            plant.health,
            icon: plant.health < 40 ? Icons.heart_broken : Icons.favorite,
          ),
          _plantMetric(
            _t(context, 'Feuchtigkeit', 'Moisture'),
            plant.moisture,
            icon: Icons.water_drop_outlined,
          ),
          _plantMetric(
            _t(context, 'Nährstoffe', 'Nutrients'),
            plant.nutrients,
            icon: Icons.science_outlined,
          ),
          _plantMetric(
            _t(context, 'Stress', 'Stress'),
            plant.stress,
            icon: plant.stress >= 60
                ? Icons.warning_amber_rounded
                : Icons.spa_outlined,
          ),
          _plantMetric(
            _t(context, 'Wurzelgesundheit', 'Root health'),
            plant.rootHealth,
            icon: Icons.spa_outlined,
          ),
          const SizedBox(height: 10),
          Text(
            _t(context, 'Diagnose', 'Diagnosis'),
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w700,
            ),
          ),
          if (findings.isEmpty)
            Text(
              _t(
                context,
                'Keine auffälligen Symptome erkannt.',
                'No notable symptoms detected.',
              ),
              style: const TextStyle(color: Colors.white70),
            )
          else
            for (final finding in findings)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Row(
                  children: [
                    const Icon(
                      Icons.info_outline,
                      size: 16,
                      color: Color(0xFFFFD98A),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        _symptomLabel(finding.symptom),
                        style: const TextStyle(color: Colors.white70),
                      ),
                    ),
                    Text(
                      (finding.confidence * 100).round().toString() + ' %',
                      style: const TextStyle(color: Colors.white70),
                    ),
                  ],
                ),
              ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              FilledButton.tonalIcon(
                key: Key('grow-water-' + plant.id),
                onPressed: wateringAvailable
                    ? () => _runAction(
                        game,
                        (actionContext, actionId) => PlayerActions.water(
                          state: game,
                          context: actionContext,
                          actionId: actionId,
                          plantId: plant.id,
                          amountMilliliters: _wateringAmount,
                        ),
                      )
                    : null,
                icon: const Icon(Icons.water_drop_outlined),
                label: Text(
                  _t(
                    context,
                    _wateringAmount.round().toString() + ' ml gießen',
                    'Water ' + _wateringAmount.round().toString() + ' ml',
                  ),
                ),
              ),
              if (plant.stage == PlantStage.ripe &&
                  widget.onOpenHarvest != null)
                FilledButton.tonalIcon(
                  key: Key('grow-harvest-' + plant.id),
                  onPressed: harvestAvailable
                      ? () {
                          final succeeded = _runAction(
                            game,
                            (actionContext, actionId) => PlayerActions.harvest(
                              state: game,
                              context: actionContext,
                              actionId: actionId,
                              plantId: plant.id,
                            ),
                          );
                          if (succeeded) widget.onOpenHarvest?.call();
                        }
                      : null,
                  icon: const Icon(Icons.content_cut),
                  label: Text(
                    AppLocalizations.of(context)!.harvest_screen_harvest_action,
                  ),
                ),
              OutlinedButton.icon(
                key: Key('grow-feed-' + plant.id),
                onPressed: fertilizerAvailable
                    ? () => _runAction(
                        game,
                        (actionContext, actionId) => PlayerActions.feed(
                          state: game,
                          context: actionContext,
                          actionId: actionId,
                          plantId: plant.id,
                          fertilizerId: 'nutrient_set',
                          nutrientPoints: 10,
                        ),
                      )
                    : null,
                icon: const Icon(Icons.science_outlined),
                label: Text(_t(context, 'Düngen (+10)', 'Feed (+10)')),
              ),
              if (!alive)
                FilledButton.tonalIcon(
                  key: Key('grow-room-remove-dead-${plant.id}'),
                  onPressed:
                      _canAct(game, 'genetics') &&
                          ActionSupport.hasEquipment(game, 'shears')
                      ? () => _runAction(
                          game,
                          (ctx, actionId) => PlayerActions.removeDeadPlant(
                            state: game,
                            context: ctx,
                            actionId: actionId,
                            plantId: plant.id,
                          ),
                        )
                      : null,
                  icon: const Icon(Icons.delete_outline),
                  label: Text(
                    _t(context, 'Tote Pflanze entfernen', 'Remove dead plant'),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _plantMetric(String label, double value, {required IconData icon}) =>
      Semantics(
        container: true,
        label: '$label: ${value.round()} %',
        child: ExcludeSemantics(
          child: Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Row(
              children: [
                Icon(
                  icon,
                  size: 16,
                  color: value < 25
                      ? const Color(0xFFFFD98A)
                      : const Color(0xFFB5D9C2),
                ),
                const SizedBox(width: 6),
                SizedBox(
                  width: 132,
                  child: Text(
                    label,
                    style: const TextStyle(color: Colors.white70),
                  ),
                ),
                Expanded(
                  child: LinearProgressIndicator(
                    value: (value / 100).clamp(0, 1).toDouble(),
                    minHeight: 7,
                    backgroundColor: const Color(0xFF42564E),
                    color: value < 25
                        ? const Color(0xFFE7A16B)
                        : const Color(0xFF8DC9A0),
                  ),
                ),
                const SizedBox(width: 10),
                SizedBox(
                  width: 42,
                  child: Text(
                    value.round().toString() + ' %',
                    textAlign: TextAlign.end,
                    style: const TextStyle(color: Colors.white),
                  ),
                ),
              ],
            ),
          ),
        ),
      );

  Widget _buildEquipmentSection(GameState game) {
    final equipment = game.room.equipment.items;
    final timer =
        equipment['timer'] ??
        equipment.values.firstWhereOrNull(
          (item) => item.type == 'timer' || item.type == 'timer_switch',
        );
    final lamp =
        equipment['led_lamp'] ??
        equipment['lamp'] ??
        equipment.values.firstWhereOrNull(
          (item) => item.type == 'led_lamp' || item.type == 'ledLamp',
        );
    final fans = equipment.values
        .where(
          (item) =>
              item.id == 'exhaust_fan' ||
              item.id == 'circulation_fan' ||
              item.type == 'exhaust_fan' ||
              item.type == 'exhaustFan' ||
              item.type == 'circulation_fan' ||
              item.type == 'circulationFan',
        )
        .toList();

    return Card(
      color: const Color(0xFF1D302A),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              _t(context, 'Geräte & Steuerung', 'Equipment & controls'),
              style: Theme.of(context).textTheme.titleMedium
                  ?.copyWith(color: Colors.white, fontWeight: FontWeight.w700),
            ),
            if (timer != null) ...[
              const SizedBox(height: 12),
              Text(
                _t(context, 'Licht-Zeitplan', 'Light schedule'),
                style: const TextStyle(color: Colors.white),
              ),
              Wrap(
                spacing: 16,
                runSpacing: 8,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  _hourSelector(
                    _t(context, 'Ein', 'On'),
                    _lightOnHour ?? _readInt(timer.attributes['onHour'], 6),
                    (value) => setState(() => _lightOnHour = value),
                  ),
                  _hourSelector(
                    _t(context, 'Aus', 'Off'),
                    _lightOffHour ?? _readInt(timer.attributes['offHour'], 0),
                    (value) => setState(() => _lightOffHour = value),
                  ),
                  FilledButton.tonal(
                    key: const Key('grow-save-light-schedule'),
                    onPressed: _canAct(game, 'lighting')
                        ? () => _runAction(
                            game,
                            (actionContext, actionId) =>
                                PlayerActions.setLightSchedule(
                                  state: game,
                                  context: actionContext,
                                  actionId: actionId,
                                  onHour:
                                      _lightOnHour ??
                                      _readInt(timer.attributes['onHour'], 6),
                                  offHour:
                                      _lightOffHour ??
                                      _readInt(timer.attributes['offHour'], 0),
                                ),
                          )
                        : null,
                    child: Text(
                      _t(context, 'Zeitplan speichern', 'Save schedule'),
                    ),
                  ),
                ],
              ),
            ],
            if (lamp != null) ...[
              const SizedBox(height: 12),
              Text(
                _t(context, 'Lampenabstand', 'Lamp distance'),
                style: const TextStyle(color: Colors.white),
              ),
              Slider(
                value: _lampHeights.putIfAbsent(
                  lamp.id,
                  () => _readNumber(
                    lamp.attributes['distanceCentimeters'],
                    30,
                  ).clamp(10, 150).toDouble(),
                ),
                min: 10,
                max: 150,
                divisions: 28,
                label: (_lampHeights[lamp.id] ?? 30).round().toString() + ' cm',
                semanticFormatterCallback: (value) =>
                    value.round().toString() + ' cm',
                onChanged: (value) =>
                    setState(() => _lampHeights[lamp.id] = value),
              ),
              FilledButton.tonal(
                key: const Key('grow-save-lamp-height'),
                onPressed: _canAct(game, 'lighting')
                    ? () => _runAction(
                        game,
                        (actionContext, actionId) =>
                            PlayerActions.setLampHeight(
                              state: game,
                              context: actionContext,
                              actionId: actionId,
                              distanceCentimeters:
                                  _lampHeights[lamp.id] ??
                                  _readNumber(
                                    lamp.attributes['distanceCentimeters'],
                                    30,
                                  ),
                            ),
                      )
                    : null,
                child: Text(
                  _t(context, 'Abstand übernehmen', 'Apply distance'),
                ),
              ),
            ],
            for (final fan in fans) ...[
              const SizedBox(height: 12),
              Text(
                fan.id == 'exhaust_fan'
                    ? _t(context, 'Abluft', 'Exhaust fan')
                    : _t(context, 'Umluft', 'Circulation fan'),
                style: const TextStyle(color: Colors.white),
              ),
              Slider(
                value: _fanSpeeds.putIfAbsent(
                  fan.id,
                  () => _readNumber(
                    fan.attributes['speed'],
                    1,
                  ).clamp(0, 1).toDouble(),
                ),
                min: 0,
                max: 1,
                divisions: 10,
                label:
                    ((_fanSpeeds[fan.id] ?? 1) * 100).round().toString() + ' %',
                semanticFormatterCallback: (value) =>
                    (value * 100).round().toString() + ' %',
                onChanged: (value) =>
                    setState(() => _fanSpeeds[fan.id] = value),
              ),
              FilledButton.tonal(
                key: Key('grow-save-fan-' + fan.id),
                onPressed: _canAct(game, 'climate')
                    ? () => _runAction(
                        game,
                        (actionContext, actionId) => PlayerActions.setFan(
                          state: game,
                          context: actionContext,
                          actionId: actionId,
                          equipmentId: fan.id,
                          speed:
                              _fanSpeeds[fan.id] ??
                              _readNumber(fan.attributes['speed'], 1),
                        ),
                      )
                    : null,
                child: Text(_t(context, 'Drehzahl übernehmen', 'Apply speed')),
              ),
            ],
            if (timer == null && lamp == null && fans.isEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 10),
                child: _emptyState(
                  _t(
                    context,
                    'Noch keine steuerbaren Geräte platziert. Installiere Timer, LED-Lampe und Lüfter im Inventar.',
                    'No controllable equipment installed. Place a timer, LED lamp and fans from inventory.',
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _hourSelector(String label, int value, ValueChanged<int> onChanged) =>
      Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(label, style: const TextStyle(color: Colors.white70)),
          const SizedBox(width: 8),
          DropdownButton<int>(
            value: value,
            dropdownColor: const Color(0xFF263B34),
            style: const TextStyle(color: Colors.white),
            items: [
              for (var hour = 0; hour < 24; hour++)
                DropdownMenuItem(
                  value: hour,
                  child: Text(hour.toString().padLeft(2, '0') + ':00'),
                ),
            ],
            onChanged: (next) {
              if (next != null) onChanged(next);
            },
          ),
        ],
      );

  Widget _buildJournalSection(GameState game) {
    final growJournal = _readGrowJournal(game);
    final samples = growJournal?.samples ?? const <JournalSample>[];
    final actions =
        game.journal
            .where(
              (entry) =>
                  entry is Map<String, Object?> &&
                  entry['actionType'] is String,
            )
            .cast<Map<String, Object?>>()
            .toList()
          ..sort((left, right) {
            final leftTime = DateTime.tryParse(left['atUtc'] as String? ?? '');
            final rightTime = DateTime.tryParse(
              right['atUtc'] as String? ?? '',
            );
            return (rightTime ?? DateTime.fromMillisecondsSinceEpoch(0))
                .compareTo(leftTime ?? DateTime.fromMillisecondsSinceEpoch(0));
          });

    return Card(
      color: const Color(0xFF1D302A),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              _t(context, 'Grow-Tagebuch', 'Grow journal'),
              style: Theme.of(context).textTheme.titleMedium
                  ?.copyWith(color: Colors.white, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            if (samples.length >= 2)
              SizedBox(
                height: 150,
                width: double.infinity,
                child: CustomPaint(painter: _JournalChartPainter(samples)),
              )
            else
              _emptyState(
                _t(
                  context,
                  'Verlaufsdaten erscheinen mit dem Simulationsfortschritt.',
                  'History appears as the simulation advances.',
                ),
              ),
            if (samples.length >= 2)
              Wrap(
                spacing: 14,
                runSpacing: 6,
                children: [
                  _legend(
                    const Color(0xFF8DC9A0),
                    _t(context, 'Feuchte', 'Moisture'),
                  ),
                  _legend(
                    const Color(0xFFFFD98A),
                    _t(context, 'Temperatur', 'Temperature'),
                  ),
                  _legend(
                    const Color(0xFF86B7E8),
                    _t(context, 'Luftfeuchte', 'Humidity'),
                  ),
                  _legend(
                    const Color(0xFFE7A16B),
                    _t(context, 'Stress', 'Stress'),
                  ),
                ],
              ),
            if (actions.isNotEmpty) ...[
              const SizedBox(height: 12),
              Text(
                _t(context, 'Letzte Aktionen', 'Recent actions'),
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                ),
              ),
              for (final action in actions.take(5))
                ListTile(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.history, color: Color(0xFFB5D9C2)),
                  title: Text(
                    _actionTypeLabel(action['actionType'] as String),
                    style: const TextStyle(color: Colors.white),
                  ),
                  subtitle: Text(
                    action['atUtc'] as String? ?? '',
                    style: const TextStyle(color: Colors.white60),
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _legend(Color color, String label) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Container(
        width: 10,
        height: 10,
        decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      ),
      const SizedBox(width: 6),
      Text(label, style: const TextStyle(color: Colors.white70)),
    ],
  );

  GrowJournal? _readGrowJournal(GameState game) {
    for (final entry in game.journal) {
      if (entry is Map<String, Object?> &&
          entry['recordType'] == 'growJournal') {
        try {
          return GrowJournal.fromJson(entry);
        } on Object {
          return null;
        }
      }
    }
    return null;
  }

  Widget _emptyState(String message) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 12),
    child: Text(message, style: const TextStyle(color: Colors.white70)),
  );

  // Keep UI availability checks aligned with the core action validator.
  ActionContext _actionContext() {
    final nowUtc = ref.read(clockProvider).nowUtc();
    return ActionContext(
      realNowUtc: nowUtc,
      utcOffset:
          widget.utcOffsetFor?.call(nowUtc) ??
          nowUtc.toUtc().toLocal().timeZoneOffset,
      currentJob: widget.currentJob,
    );
  }

  bool _isAtHome(GameState game) => _actionContext().isAtHome(game);

  bool _canAct(GameState game, String category) =>
      ActionSupport.isCategoryUnlocked(game, category) && _isAtHome(game);

  bool _runAction(
    GameState game,
    ActionResult Function(ActionContext actionContext, String actionId) action,
  ) {
    final now = ref.read(clockProvider).nowUtc();
    final actionContext = _actionContext();
    final actionId =
        'grow-room-' +
        now.microsecondsSinceEpoch.toString() +
        '-' +
        _actionSequence.toString();
    _actionSequence++;
    final result = action(actionContext, actionId);

    if (result.succeeded) {
      final hapticCallback = widget.onHapticFeedback;
      if (hapticCallback != null) {
        hapticCallback();
      } else if (!kIsWeb &&
          (defaultTargetPlatform == TargetPlatform.android ||
              defaultTargetPlatform == TargetPlatform.iOS)) {
        unawaited(HapticFeedback.lightImpact());
      }
      final session = ref.read(gameSessionProvider.notifier);
      session.currentState = result.state;
      session.scheduleSave();
    }

    if (!mounted) return result.succeeded;
    final message = _actionResultMessage(result);
    ScaffoldMessenger.of(this.context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
    return result.succeeded;
  }

  String _actionResultMessage(ActionResult result) {
    if (result.status == ActionStatus.duplicate) {
      return _t(
        context,
        'Diese Aktion wurde bereits ausgeführt.',
        'This action was already applied.',
      );
    }
    return switch (result.failure) {
      null => _t(context, 'Aktion gespeichert.', 'Action saved.'),
      ActionFailure.playerAtWork => _t(
        context,
        'Während der Arbeitsschicht nicht möglich.',
        'Unavailable during your work shift.',
      ),
      ActionFailure.jobScheduleUnavailable => _t(
        context,
        'Der Schichtplan ist nicht verfügbar; die Aktion wurde gesperrt.',
        'The shift schedule is unavailable; the action was blocked.',
      ),
      ActionFailure.categoryLocked => _t(
        context,
        'Schließe zuerst den zugehörigen Kursteil ab.',
        'Complete the related course part first.',
      ),
      ActionFailure.equipmentMissing => _t(
        context,
        'Das benötigte Gerät ist nicht installiert.',
        'The required equipment is not installed.',
      ),
      ActionFailure.invalidAmount => _t(
        context,
        'Der eingegebene Wert ist ungültig.',
        'The supplied value is invalid.',
      ),
      ActionFailure.plantNotFound => _t(
        context,
        'Pflanze nicht gefunden.',
        'Plant not found.',
      ),
      ActionFailure.plantNotReady => _t(
        context,
        'Die Pflanze ist noch nicht erntereif.',
        'The plant is not ready to harvest.',
      ),
      ActionFailure.plantNotDead => _t(
        context,
        'Die Pflanze ist nicht abgestorben.',
        'The plant is not dead.',
      ),
      ActionFailure.plantLimitReached => _t(
        context,
        'Es sind bereits drei lebende Pflanzen vorhanden.',
        'Three living plants already exist.',
      ),
      ActionFailure.slotUnavailable => _t(
        context,
        'Dieser Pflanzplatz ist nicht verfügbar.',
        'This grow slot is unavailable.',
      ),
      ActionFailure.strainNotApproved => _t(
        context,
        'Diese Sorte ist nicht freigegeben.',
        'This strain is not approved.',
      ),
      ActionFailure.itemUnavailable => _t(
        context,
        'Der benötigte Artikel ist nicht im Inventar.',
        'The required item is not in inventory.',
      ),
      ActionFailure.invalidActionId => _t(
        context,
        'Die Aktion konnte nicht zugeordnet werden.',
        'The action could not be identified.',
      ),
    };
  }

  TentClimate _climateFor(GameState? game) {
    final tent = _readMap(game?.room.additionalFields['tentClimate']);
    final environment = game?.room.environment;
    return TentClimate(
      temperatureCelsius: _readNumber(
        tent?['temperatureCelsius'],
        environment?.temperatureCelsius ?? 20,
      ),
      relativeHumidityPercent: _readNumber(
        tent?['relativeHumidityPercent'],
        environment?.relativeHumidityPercent ?? 50,
      ),
      airExchangeEffectiveness: _readNumber(
        tent?['airExchangeEffectiveness'],
        0,
      ).clamp(0, 1),
    );
  }

  Map<String, Object?>? _readMap(Object? value) =>
      value is Map<String, Object?> ? value : null;

  double _readNumber(Object? value, double fallback) =>
      value is num && value.toDouble().isFinite ? value.toDouble() : fallback;

  int _readInt(Object? value, int fallback) => value is int ? value : fallback;

  String _plantStage(PlantStage stage) => switch (stage) {
    PlantStage.seed => _t(context, 'Samen', 'Seed'),
    PlantStage.germination => _t(context, 'Keimung', 'Germination'),
    PlantStage.seedling => _t(context, 'Sämling', 'Seedling'),
    PlantStage.vegetative => _t(context, 'Wachstum', 'Vegetative'),
    PlantStage.preflower => _t(context, 'Vorblüte', 'Pre-flowering'),
    PlantStage.flowering => _t(context, 'Blüte', 'Flowering'),
    PlantStage.ripe => _t(context, 'Reif', 'Ripe'),
  };

  String _plantAge(int seconds) {
    final hours = seconds ~/ 3600;
    final days = hours ~/ 24;
    return days > 0
        ? _t(context, 'Tag ' + days.toString(), 'Day ' + days.toString())
        : _t(context, hours.toString() + ' Std.', hours.toString() + ' hr');
  }

  String _symptomLabel(PlantSymptom symptom) => switch (symptom) {
    PlantSymptom.droopy => _t(context, 'Hängende Blätter', 'Drooping leaves'),
    PlantSymptom.crispyTips => _t(
      context,
      'Trockene Blattspitzen',
      'Crispy leaf tips',
    ),
    PlantSymptom.yellowLowerLeaves => _t(
      context,
      'Gelbe untere Blätter',
      'Yellow lower leaves',
    ),
    PlantSymptom.curledUp => _t(
      context,
      'Nach oben eingerollte Blätter',
      'Upward leaf curl',
    ),
    PlantSymptom.whiteFuzz => _t(context, 'Weißer Flaum', 'White fuzzy growth'),
  };

  String _actionTypeLabel(String type) => switch (type) {
    'water' => _t(context, 'Gießen', 'Watering'),
    'feed' => _t(context, 'Düngen', 'Feeding'),
    'setLightSchedule' => _t(
      context,
      'Licht-Zeitplan geändert',
      'Light schedule changed',
    ),
    'setLampHeight' => _t(
      context,
      'Lampenabstand geändert',
      'Lamp distance changed',
    ),
    'setFan' => _t(context, 'Lüfter eingestellt', 'Fan adjusted'),
    _ => type,
  };
}

String _t(BuildContext context, String de, String en) =>
    Localizations.localeOf(context).languageCode == 'de' ? de : en;

class _JournalChartPainter extends CustomPainter {
  _JournalChartPainter(this.samples);

  final List<JournalSample> samples;

  @override
  void paint(Canvas canvas, Size size) {
    const inset = 8.0;
    final chart = Rect.fromLTWH(
      inset,
      inset,
      size.width - inset * 2,
      size.height - inset * 2,
    );
    final gridPaint = Paint()
      ..color = const Color(0x334F6B60)
      ..strokeWidth = 1;
    for (var line = 0; line <= 4; line++) {
      final y = chart.top + chart.height * line / 4;
      canvas.drawLine(Offset(chart.left, y), Offset(chart.right, y), gridPaint);
    }
    _drawSeries(
      canvas,
      chart,
      samples.map((sample) => sample.moisturePercent).toList(),
      const Color(0xFF8DC9A0),
    );
    _drawSeries(
      canvas,
      chart,
      samples
          .map(
            (sample) => ((sample.temperatureCelsius + 10) / 70 * 100)
                .clamp(0, 100)
                .toDouble(),
          )
          .toList(),
      const Color(0xFFFFD98A),
    );
    _drawSeries(
      canvas,
      chart,
      samples.map((sample) => sample.humidityPercent).toList(),
      const Color(0xFF86B7E8),
    );
    _drawSeries(
      canvas,
      chart,
      samples.map((sample) => sample.stressPercent).toList(),
      const Color(0xFFE7A16B),
    );
  }

  void _drawSeries(
    Canvas canvas,
    Rect chart,
    List<double> values,
    Color color,
  ) {
    if (values.length < 2) return;
    final path = Path();
    for (var index = 0; index < values.length; index++) {
      final x = chart.left + chart.width * index / (values.length - 1);
      final y = chart.bottom - chart.height * values[index].clamp(0, 100) / 100;
      if (index == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    canvas.drawPath(
      path,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(covariant _JournalChartPainter oldDelegate) =>
      oldDelegate.samples != samples;
}
