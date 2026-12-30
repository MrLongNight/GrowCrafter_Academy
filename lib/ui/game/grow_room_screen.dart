import 'dart:async';
import 'dart:convert';

import 'package:collection/collection.dart';
import 'package:flutter/foundation.dart' show defaultTargetPlatform, kIsWeb;
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:growcrafter_academy/app/audio_service.dart';
import 'package:growcrafter_academy/app/game_session.dart';
import 'package:growcrafter_academy/core/automation/smart_monitor_capabilities.dart';
import 'package:growcrafter_academy/core/economy/growshop_equipment_mapping.dart';
import 'package:growcrafter_academy/core/economy/inventory.dart';
import 'package:growcrafter_academy/core/economy/product_catalog.dart';
import 'package:growcrafter_academy/core/economy/seedshop_strain_mapping.dart';
import 'package:growcrafter_academy/core/jobs/job_def.dart';
import 'package:growcrafter_academy/core/journal/grow_journal.dart';
import 'package:growcrafter_academy/core/sim/actions/action_context.dart';
import 'package:growcrafter_academy/core/sim/actions/action_result.dart';
import 'package:growcrafter_academy/core/sim/actions/action_support.dart';
import 'package:growcrafter_academy/core/sim/actions/player_actions.dart';
import 'package:growcrafter_academy/core/sim/climate/tent_climate.dart';
import 'package:growcrafter_academy/core/sim/diagnosis/diagnosis.dart';
import 'package:growcrafter_academy/core/sim/genetics/strain_def.dart';
import 'package:growcrafter_academy/core/sim/plant/plant_visual_params.dart';
import 'package:growcrafter_academy/core/sim/plant_state.dart';
import 'package:growcrafter_academy/core/state/game_state.dart';
import 'package:growcrafter_academy/game/debug/scene_inspector_controller.dart';
import 'package:growcrafter_academy/game/equipment_frames_catalog.dart';
import 'package:growcrafter_academy/game/interaction/interaction_controller.dart';
import 'package:growcrafter_academy/game/tent_interior_stage.dart';
import 'package:growcrafter_academy/l10n/generated/app_localizations.dart';
import 'package:growcrafter_academy/ui/comic/comic_speech_bubble.dart';
import 'package:growcrafter_academy/ui/game/scene_inspector_drawer.dart';
import 'package:growcrafter_academy/ui/phone/growlink_phone_sheet.dart';
import 'package:material_ui/material_ui.dart';

/// Landscape grow-room scene with live plant status and validated player actions.
class GrowRoomScreen extends ConsumerStatefulWidget {
  /// Creates the grow-room screen.
  const GrowRoomScreen({
    this.currentJob,
    this.utcOffsetFor,
    this.onOpenHarvest,
    this.onHapticFeedback,
    this.onPlayAudio,
    this.onEnableSmartAlerts,
    this.onManualReminderChanged,
    this.openGrowLinkOnEntry = false,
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

  /// Optional audio cue hook triggered on grow-room interactions.
  final ValueChanged<AudioCue>? onPlayAudio;

  /// Explicit notification opt-in supplied by the app-level reminder owner.
  final Future<bool> Function()? onEnableSmartAlerts;

  /// Schedules or cancels the optional manual tent-check reminder.
  final Future<bool> Function(int?)? onManualReminderChanged;

  /// Opens the existing GrowLink sheet once when entered from the world HUD.
  final bool openGrowLinkOnEntry;

  @override
  ConsumerState<GrowRoomScreen> createState() => _GrowRoomScreenState();
}

class _GrowRoomScreenState extends ConsumerState<GrowRoomScreen> {
  int _actionSequence = 0;
  double _wateringAmount = 250;
  int? _lightOnHour;
  int? _lightOffHour;
  final Map<String, double> _lampHeights = {};
  final Map<String, double> _fanSpeeds = {};
  late final Future<GrowshopEquipmentMapping> _equipmentMappingFuture;
  late final Future<EquipmentFramesCatalog> _equipmentFramesFuture;
  SeedshopStrainMapping? _strainMapping;
  late final InteractionController _interactionController;
  final SceneInspectorController _inspectorController =
      SceneInspectorController(sceneId: 'S04_schlafzimmer_growzelt');

  @override
  void initState() {
    super.initState();
    _equipmentMappingFuture = _loadEquipmentMapping();
    _equipmentFramesFuture = EquipmentFramesCatalog.loadFromBundle();
    unawaited(_loadStrainMapping());
    _interactionController = InteractionController(
      // This close-up has no walkable floor; world scenes use WalkerCharacter.
      onWalkToTarget: (_) => Future<void>.value(),
      onPerformAction: _performTentInteraction,
    );
    if (widget.openGrowLinkOnEntry) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        final game = ref.read(gameSessionProvider);
        if (game != null) unawaited(_openGrowLink(game));
      });
    }
  }

  @override
  void dispose() {
    _inspectorController.dispose();
    _interactionController.dispose();
    super.dispose();
  }

  Future<void> _performTentInteraction(InteractionDefinition definition) async {
    if (!mounted) return;
    final zone = TentZone.values.byName(definition.actionId);
    final game = ref.read(gameSessionProvider);
    await _onTentZoneSelected(zone, game, _climateFor(game));
  }

  InteractionDefinition _definitionForZone(TentZone zone) =>
      InteractionDefinition(
        actionId: zone.name,
        sceneId: 'S04_schlafzimmer_growzelt',
        targetId: 'tent-zone-${zone.name}',
      );

  Future<GrowshopEquipmentMapping> _loadEquipmentMapping() async {
    final raw = jsonDecode(
      await rootBundle.loadString(
        'game_assets/runtime/data/growshop_equipment_mapping.json',
      ),
    ) as Map<String, Object?>;
    return GrowshopEquipmentMapping.fromJson(raw);
  }

  Future<void> _loadStrainMapping() async {
    try {
      final raw = jsonDecode(
        await rootBundle.loadString(
          'game_assets/runtime/data/seedshop_strain_mapping.json',
          cache: false,
        ),
      ) as Map<String, Object?>;
      if (!mounted) return;
      setState(() => _strainMapping = SeedshopStrainMapping.fromJson(raw));
    } on Object {
      // Fallback strain defaults keep isolated widget tests working.
    }
  }

  StrainDef _strainDefFor(String strainId) {
    final entry = _strainMapping?.entryForStrain(strainId);
    if (entry != null) return entry.toStrainDef();
    return StrainDef(
      id: strainId,
      nameKey: 'strain.$strainId',
      type: StrainType.feminized,
      floweringDays: 56,
      vegRecommendedDays: 28,
      yieldFactor: 1,
      potencyFactor: 1,
      terpeneProfile: const {},
      heightFactor: 1,
      stressTolerance: 0.6,
      moldSusceptibility: 0.35,
      priceTier: 'starter',
      status: StrainReviewStatus.approved,
      reviewNote: 'runtime fallback',
    );
  }

  List<PlantVisualParams> _plantVisualsFor(
    GameState? game,
    TentClimate climate,
  ) {
    if (game == null || game.plants.isEmpty) return const [];
    final rawNow = game.sim['nowUtc'];
    final parsedNow = rawNow is String ? DateTime.tryParse(rawNow) : null;
    final timeOfDayHours = parsedNow == null
        ? 12.0
        : parsedNow.hour + parsedNow.minute / 60;
    final accel =
        (game.time.activeBoost?.factor.multiplier ??
                game.time.permanentFactor.multiplier)
            .toDouble();
    final visuals = <PlantVisualParams>[];
    for (final plant in game.plants) {
      if (plant.health <= 0 || plant.rootHealth <= 0) continue;
      visuals.add(
        PlantVisualParams.from(
          plant: plant,
          climate: climate,
          strain: _strainDefFor(plant.strainId),
          findings: Diagnosis.forPlant(plant, climate),
          timeOfDayHours: timeOfDayHours,
          timeAccelerationFactor: accel,
        ),
      );
    }
    return visuals;
  }

  Map<String, String> _equipmentProductIds(GameState? game) {
    if (game == null) return const {};
    final result = <String, String>{};
    for (final entry in game.room.equipment.items.entries) {
      final productId = entry.value.attributes['sourceProductId'];
      if (productId is String && productId.isNotEmpty) {
        result[entry.key] = productId;
      }
    }
    final tentProductId = game.room.tent;
    if (tentProductId != null && tentProductId.isNotEmpty) {
      result['tent'] = tentProductId;
    }
    return Map<String, String>.unmodifiable(result);
  }

  Future<void> _openGrowLink(GameState game) async {
    final raw = jsonDecode(
      await rootBundle.loadString(
        'game_assets/runtime/data/smart_monitor_capabilities.json',
      ),
    ) as Map<String, Object?>;
    if (!mounted) return;
    final capabilities = SmartMonitorCapabilities.fromJson(raw);
    final remote = game.room.additionalFields['remoteTelemetry'];
    final readings = <String, double>{};
    if (remote is Map) {
      for (final entry in remote.entries) {
        final value = entry.value;
        if (value is num && value.toDouble().isFinite) {
          readings[entry.key.toString()] = value.toDouble();
        }
      }
    }
    var activeConfig = game.smartMonitor;
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) => StatefulBuilder(
        builder: (sheetContext, setSheetState) => SafeArea(
          child: SingleChildScrollView(
            padding: EdgeInsets.only(
              left: 16,
              right: 16,
              top: 16,
              bottom: MediaQuery.viewInsetsOf(sheetContext).bottom + 16,
            ),
            child: GrowLinkPhoneSheet(
              equipment: game.room.equipment.toJson(),
              capabilities: capabilities,
              config: activeConfig,
              remoteReadings: readings,
              onEnableSmartAlerts:
                  widget.onEnableSmartAlerts ?? () async => false,
              onConfigChanged: (config) {
                setSheetState(() => activeConfig = config);
                final session = ref.read(gameSessionProvider.notifier);
                final current = session.currentState;
                if (current == null) return;
                session
                  ..currentState = current.copyWith(smartMonitor: config)
                  ..scheduleSave();
              },
              onManualReminder: (hours) async {
                final reminderHandler = widget.onManualReminderChanged;
                if (reminderHandler == null) return false;
                if (hours != null && !await reminderHandler(hours)) {
                  return false;
                }
                if (hours == null) await reminderHandler(null);
                final updated = activeConfig.copyWith(
                  manualCheckReminderHours: hours,
                  clearManualCheckReminderHours: hours == null,
                );
                setSheetState(() => activeConfig = updated);
                final session = ref.read(gameSessionProvider.notifier);
                final current = session.currentState;
                if (current == null) return false;
                session
                  ..currentState = current.copyWith(smartMonitor: updated)
                  ..scheduleSave();
                return true;
              },
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _onTentZoneSelected(
    TentZone zone,
    GameState? game,
    TentClimate climate,
  ) async {
    if (game == null) return;
    final l10n = AppLocalizations.of(context)!;
    final title = switch (zone) {
      TentZone.ceiling => l10n.tent_zone_ceiling,
      TentZone.lamp => l10n.tent_zone_lamp,
      TentZone.poleWall => l10n.tent_zone_pole_wall,
      TentZone.floorPots => l10n.tent_zone_plants(game.plants.length),
      TentZone.floorUtility => l10n.tent_zone_utility,
    };
    final content = switch (zone) {
      TentZone.ceiling ||
      TentZone.lamp ||
      TentZone.floorUtility => _buildEquipmentSection(game),
      TentZone.poleWall => _buildClimateCard(game, climate),
      TentZone.floorPots => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ComicSpeechBubble(child: Text(l10n.tent_finger_check)),
          const SizedBox(height: 12),
          _buildPlantsSection(game, climate),
        ],
      ),
    };
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => Dialog(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720, maxHeight: 680),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(18),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  title,
                  style: Theme.of(dialogContext).textTheme.titleLarge,
                ),
                const SizedBox(height: 12),
                content,
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: () => Navigator.of(dialogContext).pop(),
                    child: Text(
                      MaterialLocalizations.of(dialogContext).closeButtonLabel,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final game = ref.watch(gameSessionProvider);
    final plants = game?.plants ?? const <PlantState>[];
    final localizations = AppLocalizations.of(context)!;
    final climate = _climateFor(game);

    return Scaffold(
      backgroundColor: const Color(0xFF101A18),
      body: Stack(
        children: [
          Positioned.fill(
            child: Center(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: FutureBuilder<GrowshopEquipmentMapping>(
                  future: _equipmentMappingFuture,
                  builder: (context, snapshot) {
                    final installed = _equipmentProductIds(game);
                    final mappings =
                        snapshot.data?.resolveInstalledProducts(installed) ??
                        const <String, EquipmentMappingEntry>{};
                    return FutureBuilder<EquipmentFramesCatalog>(
                      future: _equipmentFramesFuture,
                      builder: (context, framesSnapshot) => TentInteriorStage(
                        key: const Key('grow-room-tent-stage'),
                        plantCount: plants.length,
                        plantVisuals: _plantVisualsFor(game, climate),
                        equipmentProductIds: installed,
                        equipmentMappingsBySlot: mappings,
                        slotDependencies:
                            snapshot.data?.slotDependencies ?? const {},
                        equipmentFrames:
                            framesSnapshot.data ?? EquipmentFramesCatalog.empty,
                        onZoneInteraction: (zone) async {
                          await _interactionController.interact(
                            _definitionForZone(zone),
                          );
                        },
                        onOpenTent: () =>
                            widget.onPlayAudio?.call(AudioCue.tentZipOpen),
                        onCloseTent: () =>
                            widget.onPlayAudio?.call(AudioCue.tentZipClose),
                        onZoneSelected: (zone) =>
                            _onTentZoneSelected(zone, game, climate),
                      ),
                    );
                  },
                ),
              ),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      IconButton.filledTonal(
                        tooltip: AppLocalizations.of(context)!.age_gate_back,
                        onPressed: () => Navigator.of(context).pop(),
                        icon: const Icon(Icons.arrow_back),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          localizations.grow_room_screen_title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 1.6,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      IconButton.filledTonal(
                        key: const Key('grow-open-growlink'),
                        tooltip: 'GrowLink',
                        visualDensity: VisualDensity.compact,
                        onPressed: game == null
                            ? null
                            : () => _openGrowLink(game),
                        icon: const Icon(Icons.phone_android),
                      ),
                      if (widget.onOpenHarvest != null)
                        IconButton.filledTonal(
                          key: const Key('grow-open-harvest'),
                          tooltip: localizations.harvest_screen_title,
                          visualDensity: VisualDensity.compact,
                          onPressed: widget.onOpenHarvest,
                          icon: const Icon(Icons.inventory_2_outlined),
                        ),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          localizations.grow_room_screen_plant_count(
                            plants.length,
                          ),
                          maxLines: 1,
                          textAlign: TextAlign.end,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Expanded(
                    child: Align(
                      alignment: Alignment.bottomCenter,
                      child: SizedBox(
                        key: const Key('grow-room-status-panel'),
                        height: (MediaQuery.sizeOf(context).height * 0.22)
                            .clamp(112.0, 200.0),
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
                                    AppLocalizations.of(context)!
                                        .legacy_shop_loading_game_state,
                                    style: const TextStyle(color: Colors.white),
                                  ),
                                )
                              : ListView(
                                  padding: const EdgeInsets.all(16),
                                  children: [
                                    if (game.player.jobId != null &&
                                        !_isAtHome(game))
                                      _workScheduleNotice(game),
                                    _buildJournalSection(game),
                                  ],
                                ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          SceneInspectorDrawer(
            controller: _inspectorController,
            showDoorControl: false,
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
              ? AppLocalizations.of(context)!
                    .grow_room_locked_during_your_work_shift
              : AppLocalizations.of(context)!
                    .grow_room_work_schedule_is_currently_unavailable,
          style: const TextStyle(color: Colors.white),
        ),
        subtitle: Text(
          hasDefinition
              ? AppLocalizations.of(context)!
                    .grow_room_care_actions_become_available_again
              : AppLocalizations.of(context)!
                    .grow_room_your_selected_job_has_no,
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
              AppLocalizations.of(context)!.grow_room_tent_climate,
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
                  AppLocalizations.of(context)!.grow_room_temperature,
                  '${temperature.toStringAsFixed(1)} °C',
                ),
                _climateValue(
                  Icons.water_drop_outlined,
                  AppLocalizations.of(context)!.grow_room_humidity,
                  '${humidity.toStringAsFixed(0)} %',
                ),
                _climateValue(
                  Icons.air,
                  AppLocalizations.of(context)!.grow_room_air_exchange,
                  '${(climate.airExchangeEffectiveness * 100).round()} %',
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
              AppLocalizations.of(context)!.grow_room_plants_grow_slots,
              style: Theme.of(context).textTheme.titleMedium
                  ?.copyWith(color: Colors.white, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 4),
            Text(
              AppLocalizations.of(context)!.grow_room_up_to_three_slots_in,
              style: const TextStyle(color: Colors.white70),
            ),
            const SizedBox(height: 12),
            // l10n-ignore: Dynamic numeric/telemetry formatting string
            Text(
              '${AppLocalizations.of(context)!.grow_room_water_amount}: ${_wateringAmount.round()} ml',
              style: const TextStyle(color: Colors.white),
            ),
            Slider(
              value: _wateringAmount,
              min: 100,
              max: 1000,
              divisions: 18,
              label: '${_wateringAmount.round()} ml',
              semanticFormatterCallback: (value) => '${value.round()} ml',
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
                AppLocalizations.of(context)!
                    .grow_room_install_a_grow_tent_from,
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
              AppLocalizations.of(context)!.grow_room_grow_slot_empty(slot + 1),
              style: const TextStyle(color: Colors.white),
            ),
          ),
          FilledButton.tonalIcon(
            key: Key('grow-room-plant-slot-$slot'),
            onPressed: canPlant ? () => _openPlantSeedDialog(game, slot) : null,
            icon: const Icon(Icons.eco_outlined, size: 18),
            label: Text(AppLocalizations.of(context)!.grow_room_plant),
          ),
        ],
      ),
    );
  }

  Future<void> _openPlantSeedDialog(GameState game, int slot) async {
    final catalogJson = jsonDecode(
      await rootBundle.loadString(
        'game_assets/runtime/data/seedshop_catalog.json',
        cache: false,
      ),
    ) as Map<String, Object?>;
    final mapping =
        _strainMapping ??
        SeedshopStrainMapping.fromJson(
          jsonDecode(
            await rootBundle.loadString(
              'game_assets/runtime/data/seedshop_strain_mapping.json',
              cache: false,
            ),
          ) as Map<String, Object?>,
        );
    if (!mounted) return;
    final catalog = ProductCatalog.fromJson(catalogJson);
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
            AppLocalizations.of(dc)!.grow_room_plant_seed_in_slot(slot + 1),
          ),
          content: candidates.isEmpty
              ? Text(
                  AppLocalizations.of(dc)!
                      .grow_room_no_playable_seeds_in_inventory,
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
                            label: Text(
                              AppLocalizations.of(dc)!.grow_room_light,
                            ),
                          ),
                          ButtonSegment(
                            value: SubstrateType.preFertilized,
                            label: Text(
                              AppLocalizations.of(dc)!.grow_room_pre_fed,
                            ),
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
                            AppLocalizations.of(dc)!
                                .grow_room_seeds_available(item.seedsLeft),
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
                                successCue: AudioCue.plantSeed,
                              );
                            },
                            child: Text(
                              AppLocalizations.of(dc)!.grow_room_plant_2,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dc).pop(),
              child: Text(AppLocalizations.of(dc)!.death_report_close),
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
                  AppLocalizations.of(context)!.grow_room_plant_3(
                    slot == null ? '–' : (slot + 1).toString(),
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
          // l10n-ignore: Dynamic numeric/telemetry formatting string
          Text(
            '${plant.strainId} · ${_plantAge(plant.ageSimSeconds)}',
            style: const TextStyle(color: Colors.white70),
          ),
          const SizedBox(height: 12),
          _plantMetric(
            AppLocalizations.of(context)!.grow_room_health,
            plant.health,
            icon: plant.health < 40 ? Icons.heart_broken : Icons.favorite,
          ),
          _plantMetric(
            AppLocalizations.of(context)!.grow_room_moisture,
            plant.moisture,
            icon: Icons.water_drop_outlined,
          ),
          _plantMetric(
            AppLocalizations.of(context)!.death_report_nutrients,
            plant.nutrients,
            icon: Icons.science_outlined,
          ),
          _plantMetric(
            AppLocalizations.of(context)!.grow_room_stress,
            plant.stress,
            icon: plant.stress >= 60
                ? Icons.warning_amber_rounded
                : Icons.spa_outlined,
          ),
          _plantMetric(
            AppLocalizations.of(context)!.grow_room_root_health,
            plant.rootHealth,
            icon: Icons.spa_outlined,
          ),
          const SizedBox(height: 10),
          Text(
            AppLocalizations.of(context)!.grow_room_diagnosis,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w700,
            ),
          ),
          if (findings.isEmpty)
            Text(
              AppLocalizations.of(context)!
                  .grow_room_no_notable_symptoms_detected,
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
                    // l10n-ignore: Dynamic numeric/telemetry formatting string
                    Text(
                      '${(finding.confidence * 100).round()} %',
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
                key: Key('grow-water-${plant.id}'),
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
                        successCue: AudioCue.waterSplash,
                      )
                    : null,
                icon: const Icon(Icons.water_drop_outlined),
                label: Text(
                  AppLocalizations.of(context)!
                      .grow_room_water_ml(_wateringAmount.round().toString()),
                ),
              ),
              if (plant.stage == PlantStage.ripe &&
                  widget.onOpenHarvest != null)
                FilledButton.tonalIcon(
                  key: Key('grow-harvest-${plant.id}'),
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
                key: Key('grow-feed-${plant.id}'),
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
                label: Text(AppLocalizations.of(context)!.grow_room_feed_10),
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
                    AppLocalizations.of(context)!.grow_room_remove_dead_plant,
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _plantMetric(
    String label,
    double value, {
    required IconData icon,
  }) => Semantics(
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
              child: Text(label, style: const TextStyle(color: Colors.white70)),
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
              child:
                  // l10n-ignore: Dynamic numeric/telemetry formatting string
                  Text(
                    '${value.round()} %',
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
              AppLocalizations.of(context)!.grow_room_equipment_controls,
              style: Theme.of(context).textTheme.titleMedium
                  ?.copyWith(color: Colors.white, fontWeight: FontWeight.w700),
            ),
            if (timer != null) ...[
              const SizedBox(height: 12),
              Text(
                AppLocalizations.of(context)!.grow_room_light_schedule,
                style: const TextStyle(color: Colors.white),
              ),
              Wrap(
                spacing: 16,
                runSpacing: 8,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  _hourSelector(
                    AppLocalizations.of(context)!.grow_room_on,
                    _lightOnHour ?? _readInt(timer.attributes['onHour'], 6),
                    (value) => setState(() => _lightOnHour = value),
                  ),
                  _hourSelector(
                    AppLocalizations.of(context)!.grow_room_off,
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
                      AppLocalizations.of(context)!.grow_room_save_schedule,
                    ),
                  ),
                ],
              ),
            ],
            if (lamp != null) ...[
              const SizedBox(height: 12),
              Text(
                AppLocalizations.of(context)!.grow_room_lamp_distance,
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
                label: '${(_lampHeights[lamp.id] ?? 30).round()} cm',
                semanticFormatterCallback: (value) => '${value.round()} cm',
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
                  AppLocalizations.of(context)!.grow_room_apply_distance,
                ),
              ),
            ],
            for (final fan in fans) ...[
              const SizedBox(height: 12),
              Text(
                fan.id == 'exhaust_fan'
                    ? AppLocalizations.of(context)!.grow_room_exhaust_fan
                    : AppLocalizations.of(context)!.grow_room_circulation_fan,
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
                label: '${((_fanSpeeds[fan.id] ?? 1) * 100).round()} %',
                semanticFormatterCallback: (value) =>
                    '${(value * 100).round()} %',
                onChanged: (value) =>
                    setState(() => _fanSpeeds[fan.id] = value),
              ),
              FilledButton.tonal(
                key: Key('grow-save-fan-${fan.id}'),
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
                        successCue: AudioCue.fanSwitch,
                      )
                    : null,
                child: Text(
                  AppLocalizations.of(context)!.grow_room_apply_speed,
                ),
              ),
            ],
            if (timer == null && lamp == null && fans.isEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 10),
                child: _emptyState(
                  AppLocalizations.of(context)!
                      .grow_room_no_controllable_equipment_installed_plac,
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _hourSelector(
    String label,
    int value,
    ValueChanged<int> onChanged,
  ) => Row(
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
              child:
                  // l10n-ignore: Dynamic numeric/telemetry formatting string
                  Text('${hour.toString().padLeft(2, '0')}:00'),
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
              AppLocalizations.of(context)!.journal_grow_journal,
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
                AppLocalizations.of(context)!
                    .grow_room_history_appears_as_the_simulation,
              ),
            if (samples.length >= 2)
              Wrap(
                spacing: 14,
                runSpacing: 6,
                children: [
                  _legend(
                    const Color(0xFF8DC9A0),
                    AppLocalizations.of(context)!.grow_room_moisture_2,
                  ),
                  _legend(
                    const Color(0xFFFFD98A),
                    AppLocalizations.of(context)!.grow_room_temperature,
                  ),
                  _legend(
                    const Color(0xFF86B7E8),
                    AppLocalizations.of(context)!.grow_room_humidity_2,
                  ),
                  _legend(
                    const Color(0xFFE7A16B),
                    AppLocalizations.of(context)!.grow_room_stress,
                  ),
                ],
              ),
            if (actions.isNotEmpty) ...[
              const SizedBox(height: 12),
              Text(
                AppLocalizations.of(context)!.grow_room_recent_actions,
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
                    _actionTypeLabel(action['actionType']! as String),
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
    ActionResult Function(ActionContext actionContext, String actionId)
    action, {
    AudioCue successCue = AudioCue.uiConfirm,
  }) {
    final now = ref.read(clockProvider).nowUtc();
    final actionContext = _actionContext();
    final actionId = 'grow-room-${now.microsecondsSinceEpoch}-$_actionSequence';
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
      widget.onPlayAudio?.call(successCue);
      final session = ref.read(gameSessionProvider.notifier);
      session.currentState = result.state;
      session.scheduleSave();
    } else {
      widget.onPlayAudio?.call(AudioCue.uiError);
    }

    if (!mounted) return result.succeeded;
    final message = _actionResultMessage(result);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
    return result.succeeded;
  }

  String _actionResultMessage(ActionResult result) {
    if (result.status == ActionStatus.duplicate) {
      return AppLocalizations.of(context)!
          .grow_room_this_action_was_already_applied;
    }
    return switch (result.failure) {
      null => AppLocalizations.of(context)!.grow_room_action_saved,
      ActionFailure.playerAtWork => AppLocalizations.of(
        context,
      )!.grow_room_unavailable_during_your_work_shift,
      ActionFailure.jobScheduleUnavailable => AppLocalizations.of(
        context,
      )!.grow_room_the_shift_schedule_is_unavailable,
      ActionFailure.categoryLocked => AppLocalizations.of(
        context,
      )!.grow_room_complete_the_related_course_part,
      ActionFailure.equipmentMissing => AppLocalizations.of(
        context,
      )!.grow_room_the_required_equipment_is_not,
      ActionFailure.invalidAmount => AppLocalizations.of(
        context,
      )!.grow_room_the_supplied_value_is_invalid,
      ActionFailure.plantNotFound => AppLocalizations.of(
        context,
      )!.grow_room_plant_not_found,
      ActionFailure.plantNotReady => AppLocalizations.of(
        context,
      )!.grow_room_the_plant_is_not_ready,
      ActionFailure.plantNotDead => AppLocalizations.of(
        context,
      )!.grow_room_the_plant_is_not_dead,
      ActionFailure.plantLimitReached => AppLocalizations.of(
        context,
      )!.grow_room_three_living_plants_already_exist,
      ActionFailure.slotUnavailable => AppLocalizations.of(
        context,
      )!.grow_room_this_grow_slot_is_unavailable,
      ActionFailure.strainNotApproved => AppLocalizations.of(
        context,
      )!.grow_room_this_strain_is_not_approved,
      ActionFailure.itemUnavailable => AppLocalizations.of(
        context,
      )!.grow_room_the_required_item_is_not,
      ActionFailure.invalidActionId => AppLocalizations.of(
        context,
      )!.grow_room_the_action_could_not_be,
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
    PlantStage.seed => AppLocalizations.of(context)!.grow_room_seed,
    PlantStage.germination => AppLocalizations.of(
      context,
    )!.grow_room_germination,
    PlantStage.seedling => AppLocalizations.of(context)!.grow_room_seedling,
    PlantStage.vegetative => AppLocalizations.of(context)!.grow_room_vegetative,
    PlantStage.preflower => AppLocalizations.of(
      context,
    )!.grow_room_pre_flowering,
    PlantStage.flowering => AppLocalizations.of(context)!.grow_room_flowering,
    PlantStage.ripe => AppLocalizations.of(context)!.grow_room_ripe,
  };

  String _plantAge(int seconds) {
    final hours = seconds ~/ 3600;
    final days = hours ~/ 24;
    return days > 0
        ? AppLocalizations.of(context)!.grow_room_day(days.toString())
        : AppLocalizations.of(context)!.grow_room_hr(hours.toString());
  }

  String _symptomLabel(PlantSymptom symptom) => switch (symptom) {
    PlantSymptom.droopy => AppLocalizations.of(
      context,
    )!.grow_room_drooping_leaves,
    PlantSymptom.crispyTips => AppLocalizations.of(
      context,
    )!.grow_room_crispy_leaf_tips,
    PlantSymptom.yellowLowerLeaves => AppLocalizations.of(
      context,
    )!.grow_room_yellow_lower_leaves,
    PlantSymptom.curledUp => AppLocalizations.of(
      context,
    )!.grow_room_upward_leaf_curl,
    PlantSymptom.whiteFuzz => AppLocalizations.of(
      context,
    )!.grow_room_white_fuzzy_growth,
  };

  String _actionTypeLabel(String type) => switch (type) {
    'water' => AppLocalizations.of(context)!.grow_room_watering,
    'feed' => AppLocalizations.of(context)!.grow_room_feeding,
    'setLightSchedule' => AppLocalizations.of(
      context,
    )!.grow_room_light_schedule_changed,
    'setLampHeight' => AppLocalizations.of(
      context,
    )!.grow_room_lamp_distance_changed,
    'setFan' => AppLocalizations.of(context)!.grow_room_fan_adjusted,
    _ => type,
  };
}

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
