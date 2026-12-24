import 'dart:async';

import 'package:collection/collection.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:growcrafter_academy/app/audio_service.dart';
import 'package:growcrafter_academy/app/game_session.dart';
import 'package:growcrafter_academy/core/config/harvest_config.dart';
import 'package:growcrafter_academy/core/events/game_event.dart';
import 'package:growcrafter_academy/core/legal/cang_rules.dart';
import 'package:growcrafter_academy/core/legal/possession_policy.dart';
import 'package:growcrafter_academy/core/sim/genetics/phenotype.dart';
import 'package:growcrafter_academy/core/sim/genetics/strain_catalog.dart';
import 'package:growcrafter_academy/core/sim/genetics/strain_def.dart';
import 'package:growcrafter_academy/core/sim/harvest/harvest_calculator.dart';
import 'package:growcrafter_academy/core/sim/harvest/harvest_process.dart';
import 'package:growcrafter_academy/core/sim/harvest/harvest_report.dart';
import 'package:growcrafter_academy/core/sim/plant_state.dart';
import 'package:growcrafter_academy/core/state/game_state.dart';
import 'package:growcrafter_academy/core/time/sim_clock.dart';
import 'package:growcrafter_academy/l10n/generated/app_localizations.dart';
import 'package:growcrafter_academy/ui/comic/comic_panel.dart';
import 'package:material_ui/material_ui.dart';

/// Manages persisted harvest drying and curing workflows.
class HarvestScreen extends ConsumerStatefulWidget {
  /// Creates the harvest and post-harvest screen.
  const HarvestScreen({
    required this.onBack,
    this.onPlayAudio,
    super.key,
  });

  /// Returns to the grow room.
  final VoidCallback onBack;

  /// Plays existing success/error UI feedback for harvest actions.
  final ValueChanged<AudioCue>? onPlayAudio;

  @override
  ConsumerState<HarvestScreen> createState() => _HarvestScreenState();
}

class _HarvestScreenState extends ConsumerState<HarvestScreen> {
  bool _syncing = false;
  bool _syncScheduled = false;
  bool _syncFailed = false;
  int? _lastSyncedSimSeconds;

  @override
  void initState() {
    super.initState();
    _scheduleSync();
  }

  void _scheduleSync() {
    if (_syncScheduled) return;
    _syncScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _syncScheduled = false;
      if (mounted) unawaited(_syncWithSimulation());
    });
  }

  Future<void> _syncWithSimulation() async {
    if (_syncing) return;
    final currentState = ref.read(gameSessionProvider);
    if (currentState == null) return;
    final currentSimSeconds = _currentSimSeconds(currentState);
    if (_lastSyncedSimSeconds != null &&
        currentSimSeconds - _lastSyncedSimSeconds! <
            const Duration(hours: 1).inSeconds) {
      return;
    }

    setState(() {
      _syncing = true;
      _syncFailed = false;
    });
    try {
      final source = await rootBundle.loadString(
        'game_assets/runtime/data/strains.json',
      );
      final catalog = StrainCatalog.fromJsonString(source);
      final initialState = ref.read(gameSessionProvider);
      if (initialState == null) return;
      final simNow = SimClock.fromState(initialState.sim).simNow;
      final nowSeconds = simNow.millisecondsSinceEpoch ~/ 1000;
      final temperature = _readNumber(
        _readMap(
          initialState.room.additionalFields['measuredClimate'],
        )?['temperatureCelsius'],
        initialState.room.environment.temperatureCelsius,
      );
      final humidity = _readNumber(
        _readMap(
          initialState.room.additionalFields['measuredClimate'],
        )?['relativeHumidityPercent'],
        initialState.room.environment.relativeHumidityPercent,
      );
      final nextHarvests = <Object?>[];
      var changed = false;

      for (final raw in initialState.harvests) {
        if (raw is! Map) {
          nextHarvests.add(raw);
          continue;
        }
        final entry = Map<String, Object?>.from(raw);
        if (entry['status'] == 'pendingCalculation') {
          final snapshot = _readMap(entry['plantSnapshot']);
          if (snapshot == null) {
            nextHarvests.add(entry);
            continue;
          }
          final plant = PlantState.fromJson(snapshot);
          final strain = catalog.byId(plant.strainId);
          if (strain == null ||
              strain.status != StrainReviewStatus.approved ||
              strain.type == StrainType.regular) {
            nextHarvests.add(entry);
            continue;
          }
          final harvestedAtRaw = entry['harvestedAtUtc'];
          if (harvestedAtRaw is! String) {
            nextHarvests.add(entry);
            continue;
          }
          final harvestedAt = DateTime.tryParse(harvestedAtRaw);
          if (harvestedAt == null) {
            nextHarvests.add(entry);
            continue;
          }
          final equipment = HarvestEquipment(
            lampPowerWatts: _readNumber(entry['lampPowerWatts'], 100),
            lampEfficiency: _readNumber(entry['lampEfficiency'], 0.4),
            dailyLightHours: _readNumber(entry['dailyLightHours'], 18),
            coverageFraction: _readNumber(entry['coverageFraction'], 0.8),
            plantCount: _clampInt(_readInt(entry['plantCount'], 1), 1, 3),
          );
          final result = HarvestCalculator.calculateHarvest(
            plant: plant,
            strain: strain,
            phenotype: Phenotype.fromJson(plant.phenotype),
            equipment: equipment,
            careHistory: HarvestCareHistory.fromPlantState(plant),
            ripeness: harvestOptimalRipeness,
          );
          final process = HarvestProcess.start(
            id: _readString(entry['id'], 'harvest'),
            plantId: plant.id,
            strainId: plant.strainId,
            harvestedAtUtc: harvestedAt,
            harvest: result,
          );
          final harvestedAtSim = _readInt(
            entry['harvestedAtSimSeconds'],
            nowSeconds,
          );
          final elapsedSeconds = nowSeconds - harvestedAtSim;
          final advanced = elapsedSeconds > 0
              ? process.advanceDrying(
                  elapsed: Duration(seconds: elapsedSeconds),
                  temperatureCelsius: temperature,
                  relativeHumidityPercent: humidity,
                )
              : process;
          nextHarvests.add({
            ...advanced.toJson(),
            'plantSnapshot': snapshot,
            'ripeness': harvestOptimalRipeness,
            'lastAdvancedSimSeconds': nowSeconds,
            if (advanced.stage == HarvestProcessStage.stored)
              'storedWeightGrams': advanced.drying.currentWeightGrams,
          });
          changed = true;
          continue;
        }

        if (entry['stage'] is String) {
          final process = HarvestProcess.fromJson(entry);
          final lastAdvanced = _readInt(
            entry['lastAdvancedSimSeconds'],
            nowSeconds,
          );
          final elapsedSeconds = nowSeconds - lastAdvanced;
          var advanced = process;
          if (elapsedSeconds > 0) {
            final elapsed = Duration(seconds: elapsedSeconds);
            if (process.stage == HarvestProcessStage.drying) {
              advanced = process.advanceDrying(
                elapsed: elapsed,
                temperatureCelsius: temperature,
                relativeHumidityPercent: humidity,
              );
            } else if (process.stage == HarvestProcessStage.curing) {
              advanced = process.advanceCuring(
                elapsed: elapsed,
                roomHumidityPercent: humidity,
              );
            }
          }
          final record = <String, Object?>{
            ...advanced.toJson(),
            if (entry['plantSnapshot'] != null)
              'plantSnapshot': entry['plantSnapshot'],
            if (entry['ripeness'] is num) 'ripeness': entry['ripeness'],
            if (entry['report'] != null) 'report': entry['report'],
            'lastAdvancedSimSeconds': nowSeconds,
            if (entry['storedWeightGrams'] is num)
              'storedWeightGrams': entry['storedWeightGrams'],
            if (advanced.stage == HarvestProcessStage.stored)
              'storedWeightGrams':
                  advanced.curing?.dryWeightGrams ??
                  advanced.drying.currentWeightGrams,
          };
          nextHarvests.add(record);
          changed =
              changed ||
              (elapsedSeconds > 0 &&
                  (process.stage == HarvestProcessStage.drying ||
                      process.stage == HarvestProcessStage.curing));
          continue;
        }
        nextHarvests.add(entry);
      }

      if (changed) {
        ref.read(gameSessionProvider.notifier)
          ..currentState = initialState.copyWith(harvests: nextHarvests)
          ..scheduleSave();
      }
      _lastSyncedSimSeconds = nowSeconds;
    } on Object {
      final latest = ref.read(gameSessionProvider);
      if (latest != null) _lastSyncedSimSeconds = _currentSimSeconds(latest);
      if (mounted) setState(() => _syncFailed = true);
    } finally {
      if (mounted) setState(() => _syncing = false);
    }
  }

  void _playAudio(AudioCue cue) => widget.onPlayAudio?.call(cue);

  void _disposeSpoiled(String id) {
    try {
      _updateProcess(id, (value) => value.disposeSpoiled());
      _playAudio(AudioCue.uiConfirm);
    } on Object {
      _playAudio(AudioCue.uiError);
    }
  }

  void _updateProcess(
    String id,
    HarvestProcess Function(HarvestProcess process) update,
  ) {
    final session = ref.read(gameSessionProvider.notifier);
    final state = session.currentState;
    if (state == null) return;
    final harvests = <Object?>[];
    for (final raw in state.harvests) {
      if (raw is! Map) {
        harvests.add(raw);
        continue;
      }
      final entry = Map<String, Object?>.from(raw);
      if (entry['id'] != id || entry['stage'] is! String) {
        harvests.add(entry);
        continue;
      }
      final process = update(HarvestProcess.fromJson(entry));
      harvests.add({
        ...process.toJson(),
        if (entry['plantSnapshot'] != null)
          'plantSnapshot': entry['plantSnapshot'],
        if (entry['ripeness'] is num) 'ripeness': entry['ripeness'],
        if (entry['report'] != null) 'report': entry['report'],
        'lastAdvancedSimSeconds': _currentSimSeconds(state),
        if (entry['storedWeightGrams'] is num)
          'storedWeightGrams': entry['storedWeightGrams'],
        if (process.stage == HarvestProcessStage.stored)
          'storedWeightGrams':
              process.curing?.dryWeightGrams ??
              process.drying.currentWeightGrams,
      });
    }
    session
      ..currentState = state.copyWith(harvests: harvests)
      ..scheduleSave();
    _lastSyncedSimSeconds = _currentSimSeconds(state);
  }

  List<StoredHarvest> _storedHarvests(List<Object?> entries) {
    final stored = <StoredHarvest>[];
    for (final raw in entries) {
      if (raw is! Map ||
          (raw['stage'] != HarvestProcessStage.stored.name &&
              raw['stage'] != HarvestProcessStage.completed.name)) {
        continue;
      }
      final entry = Map<String, Object?>.from(raw);
      final weight = _readNumber(
        entry['storedWeightGrams'],
        _readNumber(entry['dryWeightGrams'], 0),
      );
      if (weight <= 0) continue;
      final id = entry['id'];
      final strainId = entry['strainId'];
      if (id is! String || strainId is! String) continue;
      stored.add(
        StoredHarvest(id: id, strainId: strainId, dryWeightGrams: weight),
      );
    }
    return stored;
  }

  Future<void> _showDisposalDialog(List<StoredHarvest> harvests) async {
    final total = harvests.fold<double>(
      0,
      (sum, harvest) => sum + harvest.dryWeightGrams,
    );
    if (total <= maximumResidencePossessionGrams) return;
    final selections = <String, double>{};
    var remainingCapacity = maximumResidencePossessionGrams;
    for (var index = 0; index < harvests.length; index++) {
      final harvest = harvests[index];
      final selected = index == harvests.length - 1
          ? remainingCapacity.clamp(0, harvest.dryWeightGrams).toDouble()
          : (harvest.dryWeightGrams / total * maximumResidencePossessionGrams)
                .clamp(0, remainingCapacity)
                .toDouble();
      selections[harvest.id] = selected;
      remainingCapacity -= selected;
    }
    final localizations = AppLocalizations.of(context)!;
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text(localizations.harvest_screen_disposal_title),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  localizations.harvest_screen_disposal_body(
                    maximumResidencePossessionGrams.toStringAsFixed(0),
                  ),
                ),
                for (var index = 0; index < harvests.length; index++) ...[
                  const SizedBox(height: 12),
                  Text(
                    localizations.harvest_screen_disposal_harvest_amount(
                      (index + 1).toString(),
                      (selections[harvests[index].id] ?? 0).toStringAsFixed(1),
                    ),
                  ),
                  Slider(
                    value: (selections[harvests[index].id] ?? 0)
                        .clamp(0, harvests[index].dryWeightGrams)
                        .toDouble(),
                    min: 0,
                    max: harvests[index].dryWeightGrams,
                    onChanged: (value) => setDialogState(
                      () => selections[harvests[index].id] = value,
                    ),
                  ),
                ],
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: Text(localizations.menu_cancel),
            ),
            FilledButton(
              onPressed: () {
                Navigator.of(dialogContext).pop();
                _applyDisposal(harvests, selections);
              },
              child: Text(localizations.harvest_screen_disposal_confirm),
            ),
          ],
        ),
      ),
    );
  }

  void _completeHarvest() {
    final session = ref.read(gameSessionProvider.notifier);
    final state = session.currentState;
    if (state == null) return;
    final stored = _storedHarvests(state.harvests);
    final total = stored.fold<double>(
      0,
      (sum, harvest) => sum + harvest.dryWeightGrams,
    );
    if (stored.isEmpty || total > maximumResidencePossessionGrams) return;
    final nextHarvests = <Object?>[];
    for (final raw in state.harvests) {
      if (raw is! Map || raw['stage'] != HarvestProcessStage.stored.name) {
        nextHarvests.add(raw);
        continue;
      }
      final entry = Map<String, Object?>.from(raw);
      final completed = HarvestProcess.fromJson(entry).complete();
      nextHarvests.add({
        ...completed.toJson(),
        if (entry['plantSnapshot'] != null)
          'plantSnapshot': entry['plantSnapshot'],
        if (entry['ripeness'] is num) 'ripeness': entry['ripeness'],
        if (entry['report'] != null) 'report': entry['report'],
        if (entry['storedWeightGrams'] is num)
          'storedWeightGrams': entry['storedWeightGrams'],
        'lastAdvancedSimSeconds': _currentSimSeconds(state),
      });
    }
    session
      ..currentState = state.copyWith(harvests: nextHarvests)
      ..scheduleSave();
    _playAudio(AudioCue.uiConfirm);
  }

  void _applyDisposal(
    List<StoredHarvest> harvests,
    Map<String, double> selections,
  ) {
    final session = ref.read(gameSessionProvider.notifier);
    final state = session.currentState;
    if (state == null) return;
    final localizations = AppLocalizations.of(context)!;
    try {
      final result = disposeSurplus(
        harvests: harvests,
        gramsToKeepByHarvestId: selections,
      );
      final remaining = {
        for (final harvest in result.remainingHarvests) harvest.id: harvest,
      };
      final nextHarvests = <Object?>[];
      for (final raw in state.harvests) {
        if (raw is! Map || raw['stage'] != HarvestProcessStage.stored.name) {
          nextHarvests.add(raw);
          continue;
        }
        final entry = Map<String, Object?>.from(raw);
        final id = entry['id'];
        if (id is! String || !selections.containsKey(id)) {
          nextHarvests.add(entry);
          continue;
        }
        final retained = remaining[id];
        final original = harvests.where((item) => item.id == id).firstOrNull;
        nextHarvests.add({
          ...entry,
          'storedWeightGrams': retained?.dryWeightGrams ?? 0,
          'surplusDisposed':
              original != null &&
              (retained?.dryWeightGrams ?? 0) < original.dryWeightGrams,
        });
      }
      session.currentState = state.copyWith(harvests: nextHarvests);
      if (result.event != null) {
        session.pendingEvents = [...session.pendingEvents, result.event!];
      }
      session.scheduleSave();
      _playAudio(AudioCue.uiConfirm);
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              localizations.harvest_screen_disposal_result(
                result.disposedGrams.toStringAsFixed(1),
                result.remainingGrams.toStringAsFixed(1),
              ),
            ),
          ),
        );
    } on Object {
      _playAudio(AudioCue.uiError);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            AppLocalizations.of(context)!.harvest_screen_disposal_invalid,
          ),
        ),
      );
    }
  }

  Future<void> _finishCuring(String id) async {
    final initialState = ref.read(gameSessionProvider);
    if (initialState == null) return;
    final initialEntry = initialState.harvests
        .whereType<Map<Object?, Object?>>()
        .map(Map<String, Object?>.from)
        .where((entry) => entry['id'] == id)
        .firstOrNull;
    if (initialEntry == null || initialEntry['stage'] != 'curing') return;
    setState(() {
      _syncing = true;
      _syncFailed = false;
    });
    try {
      final source = await rootBundle.loadString(
        'game_assets/runtime/data/strains.json',
      );
      final catalog = StrainCatalog.fromJsonString(source);
      final latestState = ref.read(gameSessionProvider);
      if (latestState == null) return;
      final latestEntry = latestState.harvests
          .whereType<Map<Object?, Object?>>()
          .map(Map<String, Object?>.from)
          .where((entry) => entry['id'] == id)
          .firstOrNull;
      if (latestEntry == null || latestEntry['stage'] != 'curing') return;
      final snapshot = _readMap(latestEntry['plantSnapshot']);
      if (snapshot == null) return;
      final plant = PlantState.fromJson(snapshot);
      final strain = catalog.byId(plant.strainId);
      if (strain == null || strain.status != StrainReviewStatus.approved) {
        return;
      }
      final completed = HarvestProcess.fromJson(latestEntry).finishCuring();
      final report = HarvestReport.fromProcess(
        process: completed,
        plant: plant,
        strain: strain,
        ripeness: _readNumber(latestEntry['ripeness'], harvestOptimalRipeness),
      );
      final nextHarvests = <Object?>[];
      for (final raw in latestState.harvests) {
        if (raw is! Map) {
          nextHarvests.add(raw);
          continue;
        }
        final entry = Map<String, Object?>.from(raw);
        if (entry['id'] != id) {
          nextHarvests.add(entry);
          continue;
        }
        nextHarvests.add({
          ...completed.toJson(),
          'plantSnapshot': snapshot,
          'ripeness': _readNumber(
            latestEntry['ripeness'],
            harvestOptimalRipeness,
          ),
          'lastAdvancedSimSeconds': _currentSimSeconds(latestState),
          'storedWeightGrams': completed.curing!.dryWeightGrams,
          'report': report.toJson(),
        });
      }
      ref.read(gameSessionProvider.notifier)
        ..currentState = latestState.copyWith(harvests: nextHarvests)
        ..pendingEvents = [
          HarvestReady(
            dryWeightGrams: report.dryWeightGrams,
            qualityScore: report.score,
          ),
        ]
        ..scheduleSave();
      _lastSyncedSimSeconds = _currentSimSeconds(latestState);
      _playAudio(AudioCue.uiConfirm);
    } on Object {
      _playAudio(AudioCue.uiError);
      final latest = ref.read(gameSessionProvider);
      if (latest != null) _lastSyncedSimSeconds = _currentSimSeconds(latest);
      if (mounted) setState(() => _syncFailed = true);
    } finally {
      if (mounted) setState(() => _syncing = false);
    }
  }

  int _currentSimSeconds(GameState state) =>
      SimClock.fromState(state.sim).simNow.millisecondsSinceEpoch ~/ 1000;

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;
    final game = ref.watch(gameSessionProvider);
    final harvests = game?.harvests ?? const <Object?>[];
    final stored = _storedHarvests(harvests);
    final processEntries = harvests.whereType<Map<Object?, Object?>>().toList();
    final hasUnfinished = processEntries.any(
      (entry) =>
          entry['status'] == 'pendingCalculation' ||
          (entry['stage'] is String &&
              entry['stage'] != HarvestProcessStage.stored.name &&
              entry['stage'] != HarvestProcessStage.completed.name &&
              entry['stage'] != HarvestProcessStage.disposed.name),
    );
    final allCompleted =
        processEntries.isNotEmpty &&
        processEntries.every(
          (entry) =>
              entry['stage'] == HarvestProcessStage.completed.name ||
              entry['stage'] == HarvestProcessStage.disposed.name,
        );
    final canCompleteHarvest =
        stored.isNotEmpty &&
        !hasUnfinished &&
        !allCompleted &&
        stored.fold<double>(0, (sum, item) => sum + item.dryWeightGrams) <=
            maximumResidencePossessionGrams;
    if (game != null) _scheduleSync();

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          key: const Key('harvest-back'),
          tooltip: MaterialLocalizations.of(context).backButtonTooltip,
          onPressed: widget.onBack,
          icon: const Icon(Icons.arrow_back),
        ),
        title: Text(localizations.harvest_screen_title),
        actions: [
          IconButton(
            key: const Key('harvest-refresh'),
            tooltip: localizations.harvest_screen_refresh,
            onPressed: _syncing
                ? null
                : () {
                    _lastSyncedSimSeconds = null;
                    unawaited(_syncWithSimulation());
                  },
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: ComicPanel(
        child: game == null
            ? const Center(child: CircularProgressIndicator())
            : ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  if (_syncFailed)
                    Card(
                      child: ListTile(
                        leading: const Icon(Icons.warning_amber),
                        title: Text(localizations.harvest_screen_sync_failed),
                      ),
                    ),
                  if (stored.isNotEmpty)
                    _buildStorageCard(
                      stored,
                      localizations,
                      canComplete: canCompleteHarvest,
                      isComplete: allCompleted,
                    ),
                  if (harvests.isEmpty)
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Text(localizations.harvest_screen_empty),
                      ),
                    ),
                  for (final raw in harvests)
                    if (raw is Map<String, Object?>)
                      _buildHarvestCard(raw, localizations),
                ],
              ),
      ),
    );
  }

  Widget _buildHarvestCard(
    Map<String, Object?> entry,
    AppLocalizations localizations,
  ) {
    final id = entry['id'] is String ? entry['id']! as String : '';
    if (entry['status'] == 'pendingCalculation') {
      return Card(
        child: ListTile(
          leading: const Icon(Icons.hourglass_empty),
          title: Text(localizations.harvest_screen_pending),
          subtitle: Text(localizations.harvest_screen_pending_details),
        ),
      );
    }
    if (entry['stage'] is! String) return const SizedBox.shrink();

    final process = HarvestProcess.fromJson(entry);
    final stageLabel = switch (process.stage) {
      HarvestProcessStage.drying => localizations.harvest_screen_stage_drying,
      HarvestProcessStage.readyForCuring =>
        localizations.harvest_screen_stage_ready_for_curing,
      HarvestProcessStage.curing => localizations.harvest_screen_stage_curing,
      HarvestProcessStage.stored => localizations.harvest_screen_stage_stored,
      HarvestProcessStage.completed =>
        localizations.harvest_screen_stage_completed,
      HarvestProcessStage.disposed =>
        localizations.harvest_screen_stage_disposed,
      HarvestProcessStage.spoiled => localizations.harvest_screen_stage_spoiled,
    };
    final progress =
        (process.drying.effectiveSeconds / harvestDryingTargetSeconds)
            .clamp(0, 1)
            .toDouble();
    final currentWeight =
        process.curing?.dryWeightGrams ?? process.drying.currentWeightGrams;
    final storedWeight = _readNumber(entry['storedWeightGrams'], currentWeight);

    return Card(
      key: Key('harvest-card-$id'),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.eco_outlined),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    process.strainId,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                Chip(label: Text(stageLabel)),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              localizations.harvest_screen_wet_weight(
                process.harvest.wetWeightGrams.toStringAsFixed(1),
              ),
            ),
            Text(
              localizations.harvest_screen_dry_weight(
                (process.stage == HarvestProcessStage.stored
                        ? storedWeight
                        : currentWeight)
                    .toStringAsFixed(1),
              ),
            ),
            if (process.stage == HarvestProcessStage.drying) ...[
              const SizedBox(height: 12),
              LinearProgressIndicator(value: progress),
              const SizedBox(height: 4),
              Text(
                localizations.harvest_screen_drying_progress(
                  (progress * 100).round(),
                ),
              ),
            ],
            if (process.drying.moldRisk)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  localizations.harvest_screen_mold_risk,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ),
            if (process.stage == HarvestProcessStage.readyForCuring)
              Align(
                alignment: Alignment.centerRight,
                child: FilledButton(
                  key: Key('harvest-start-curing-$id'),
                  onPressed: () {
                    _updateProcess(id, (value) => value.startCuring());
                    _playAudio(AudioCue.uiConfirm);
                  },
                  child: Text(localizations.harvest_screen_start_curing),
                ),
              ),
            if (process.stage == HarvestProcessStage.curing) ...[
              Text(
                localizations.harvest_screen_curing_days(
                  (process.curing!.elapsedSeconds / harvestSecondsPerDay)
                      .toStringAsFixed(1),
                ),
              ),
              Wrap(
                alignment: WrapAlignment.end,
                spacing: 8,
                children: [
                  OutlinedButton(
                    key: Key('harvest-burp-$id'),
                    onPressed: () =>
                        _updateProcess(id, (value) => value.burpJar()),
                    child: Text(localizations.harvest_screen_burp),
                  ),
                  FilledButton(
                    key: Key('harvest-finish-$id'),
                    onPressed: process.curing!.elapsedSeconds > 0
                        ? () => _finishCuring(id)
                        : null,
                    child: Text(localizations.harvest_screen_finish_curing),
                  ),
                ],
              ),
            ],
            if (process.stage == HarvestProcessStage.stored ||
                process.stage == HarvestProcessStage.completed)
              Text(localizations.harvest_screen_stored_notice),
            if (entry['report'] is Map)
              _buildReport(
                HarvestReport.fromJson(_readMap(entry['report'])!),
                localizations,
              ),
            if (process.stage == HarvestProcessStage.spoiled)
              Align(
                alignment: Alignment.centerRight,
                child: OutlinedButton(
                  key: Key('harvest-dispose-waste-$id'),
                  onPressed: () => _disposeSpoiled(id),
                  child: Text(localizations.harvest_screen_dispose_waste),
                ),
              ),
            if (process.stage == HarvestProcessStage.disposed)
              Text(localizations.harvest_screen_waste_disposed_notice),
            if (process.stage == HarvestProcessStage.spoiled)
              Text(
                localizations.harvest_screen_spoiled_notice,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _showLegalInfo(
    AppLocalizations localizations,
  ) => showDialog<void>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: Text(localizations.harvest_screen_legal_info_title),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              localizations.harvest_screen_legal_public_limit(
                maximumPublicPossessionGrams.toStringAsFixed(0),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              localizations.harvest_screen_legal_residence_limit(
                maximumResidencePossessionGrams.toStringAsFixed(0),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              localizations.harvest_screen_legal_criminal_threshold(
                criminalResidencePossessionThresholdGrams.toStringAsFixed(0),
              ),
            ),
            const SizedBox(height: 8),
            Text(localizations.harvest_screen_legal_disposal),
            const SizedBox(height: 8),
            Text(
              localizations.harvest_screen_legal_disclaimer(legalStatusDate),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(),
          child: Text(localizations.menu_confirm),
        ),
      ],
    ),
  );

  Widget _buildStorageCard(
    List<StoredHarvest> harvests,
    AppLocalizations localizations, {
    required bool canComplete,
    required bool isComplete,
  }) {
    final total = harvests.fold<double>(
      0,
      (sum, harvest) => sum + harvest.dryWeightGrams,
    );
    final assessment = assessPossession(total);
    final statusLabel = switch (assessment.status) {
      PossessionStatus.legal => localizations.harvest_screen_storage_legal,
      PossessionStatus.administrativeOffense =>
        localizations.harvest_screen_storage_admin,
      PossessionStatus.criminal =>
        localizations.harvest_screen_storage_criminal,
    };
    return Card(
      key: const Key('harvest-storage-summary'),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    localizations.harvest_screen_storage_title,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                IconButton(
                  key: const Key('harvest-legal-info'),
                  tooltip: localizations.harvest_screen_legal_info_title,
                  onPressed: () => _showLegalInfo(localizations),
                  icon: const Icon(Icons.info_outline),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              localizations.harvest_screen_storage_total(
                total.toStringAsFixed(1),
              ),
            ),
            Text(statusLabel),
            if (canComplete)
              Align(
                alignment: Alignment.centerRight,
                child: FilledButton(
                  key: const Key('harvest-complete'),
                  onPressed: _completeHarvest,
                  child: Text(localizations.harvest_screen_complete_action),
                ),
              ),
            if (isComplete) Text(localizations.harvest_screen_complete_notice),
            if (total > maximumResidencePossessionGrams)
              Align(
                alignment: Alignment.centerRight,
                child: FilledButton(
                  key: const Key('harvest-dispose-surplus'),
                  onPressed: () => _showDisposalDialog(harvests),
                  child: Text(localizations.harvest_screen_dispose_surplus),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildReport(HarvestReport report, AppLocalizations localizations) =>
      Padding(
        padding: const EdgeInsets.only(top: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              localizations.harvest_screen_report_title,
              style: Theme.of(context).textTheme.titleSmall,
            ),
            Text(
              localizations.harvest_screen_report_score(
                report.score,
                report.stars,
              ),
            ),
            for (final component in report.quality.components.entries)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        _qualityComponentLabel(component.key, localizations),
                      ),
                    ),
                    SizedBox(
                      width: 52,
                      child: Text(
                        localizations.harvest_screen_component_score(
                          (component.value * 100).round().toString(),
                        ),
                        textAlign: TextAlign.end,
                      ),
                    ),
                  ],
                ),
              ),
            if (report.recommendations.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(localizations.harvest_screen_recommendations),
              for (final item in report.recommendations)
                Text(
                  localizations.harvest_screen_recommendation_item(
                    _recommendationLabel(item.contentId, localizations),
                  ),
                ),
            ],
          ],
        ),
      );

  String _qualityComponentLabel(
    HarvestQualityComponent component,
    AppLocalizations localizations,
  ) => switch (component) {
    HarvestQualityComponent.genetics =>
      localizations.harvest_screen_component_genetics,
    HarvestQualityComponent.care => localizations.harvest_screen_component_care,
    HarvestQualityComponent.harvestTiming =>
      localizations.harvest_screen_component_timing,
    HarvestQualityComponent.dryCure =>
      localizations.harvest_screen_component_dry_cure,
    HarvestQualityComponent.cleanliness =>
      localizations.harvest_screen_component_cleanliness,
    HarvestQualityComponent.equipment =>
      localizations.harvest_screen_component_equipment,
  };

  String _recommendationLabel(
    String id,
    AppLocalizations localizations,
  ) => switch (id) {
    HarvestLearningIds.genetics => localizations.harvest_screen_learn_genetics,
    HarvestLearningIds.care => localizations.harvest_screen_learn_care,
    HarvestLearningIds.harvestTiming =>
      localizations.harvest_screen_learn_timing,
    HarvestLearningIds.dryCure => localizations.harvest_screen_learn_dry_cure,
    HarvestLearningIds.cleanliness =>
      localizations.harvest_screen_learn_cleanliness,
    HarvestLearningIds.equipment =>
      localizations.harvest_screen_learn_equipment,
    _ => id,
  };

  Map<String, Object?>? _readMap(Object? value) =>
      value is Map<Object?, Object?> ? Map<String, Object?>.from(value) : null;

  String _readString(Object? value, String fallback) =>
      value is String && value.isNotEmpty ? value : fallback;

  int _readInt(Object? value, int fallback) =>
      value is int && value >= 0 ? value : fallback;

  int _clampInt(int value, int minimum, int maximum) => value < minimum
      ? minimum
      : value > maximum
      ? maximum
      : value;

  double _readNumber(Object? value, double fallback) =>
      value is num && value.toDouble().isFinite ? value.toDouble() : fallback;
}
