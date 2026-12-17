import 'package:growcrafter_academy/core/sim/harvest/drying_cure.dart';
import 'package:growcrafter_academy/core/sim/harvest/harvest_calculator.dart';

/// Persisted post-harvest lifecycle for one completed plant.
enum HarvestProcessStage {
  /// The wet harvest is being dried.
  drying,

  /// Drying is complete and the batch can enter curing.
  readyForCuring,

  /// The dried batch is in a curing jar.
  curing,

  /// Curing is complete and the harvest is in storage.
  stored,

  /// Mold exposure made the drying batch unsafe to continue.
  spoiled,

  /// Spoiled material was explicitly disposed of as waste.
  disposed,

  /// Stored harvest was finalized after the possession check.
  completed,
}

/// Immutable, serializable drying-to-storage workflow for one harvest.
final class HarvestProcess {
  /// Starts a post-harvest workflow from a calculated harvest.
  factory HarvestProcess.start({
    required String id,
    required String plantId,
    required String strainId,
    required DateTime harvestedAtUtc,
    required HarvestResult harvest,
  }) {
    if (id.trim().isEmpty ||
        plantId.trim().isEmpty ||
        strainId.trim().isEmpty) {
      throw ArgumentError('Harvest identifiers must not be empty.');
    }
    return HarvestProcess._(
      id: id,
      plantId: plantId,
      strainId: strainId,
      harvestedAtUtc: harvestedAtUtc.toUtc(),
      harvest: harvest,
      drying: DryingBatch.start(
        wetWeightGrams: harvest.wetWeightGrams,
        initialQuality: harvest.qualityFactor,
      ),
      curing: null,
      stage: HarvestProcessStage.drying,
    );
  }

  const HarvestProcess._({
    required this.id,
    required this.plantId,
    required this.strainId,
    required this.harvestedAtUtc,
    required this.harvest,
    required this.drying,
    required this.curing,
    required this.stage,
  });

  /// Restores a complete lifecycle record from a save snapshot.
  factory HarvestProcess.fromJson(Map<String, Object?> json) {
    final id = _readString(json['id'], 'id');
    final plantId = _readString(json['plantId'], 'plantId');
    final strainId = _readString(json['strainId'], 'strainId');
    final rawDate = json['harvestedAtUtc'];
    if (rawDate is! String) {
      throw const FormatException('Invalid harvest.harvestedAtUtc.');
    }
    final harvestedAtUtc = DateTime.tryParse(rawDate);
    if (harvestedAtUtc == null) {
      throw const FormatException('Invalid harvest.harvestedAtUtc.');
    }
    final rawHarvest = _readObject(json['harvest'], 'harvest');
    final rawDrying = _readObject(json['drying'], 'drying');
    final rawCuring = json['curing'] == null
        ? null
        : CuringJar.fromJson(_readObject(json['curing'], 'curing'));
    final rawStage = json['stage'];
    if (rawStage is! String) {
      throw const FormatException('Invalid harvest.stage.');
    }
    final stage = HarvestProcessStage.values.firstWhere(
      (value) => value.name == rawStage,
      orElse: () => throw const FormatException('Unknown harvest.stage.'),
    );
    final drying = DryingBatch.fromJson(rawDrying);
    if ((stage == HarvestProcessStage.curing ||
            stage == HarvestProcessStage.stored ||
            stage == HarvestProcessStage.completed) &&
        rawCuring == null) {
      throw const FormatException('Curing state is required for this stage.');
    }
    if (stage == HarvestProcessStage.readyForCuring &&
        (!drying.isComplete || drying.moldRisk)) {
      throw const FormatException('Drying state does not allow curing.');
    }
    if (stage == HarvestProcessStage.spoiled && !drying.moldRisk) {
      throw const FormatException(
        'Spoiled harvest must retain mold-risk data.',
      );
    }
    if (stage == HarvestProcessStage.disposed && !drying.moldRisk) {
      throw const FormatException('Disposed waste must retain mold-risk data.');
    }
    return HarvestProcess._(
      id: id,
      plantId: plantId,
      strainId: strainId,
      harvestedAtUtc: harvestedAtUtc.toUtc(),
      harvest: HarvestResult.fromJson(rawHarvest),
      drying: drying,
      curing: rawCuring,
      stage: stage,
    );
  }

  /// Stable harvest identifier.
  final String id;

  /// Source plant identifier.
  final String plantId;

  /// Fictional strain identifier.
  final String strainId;

  /// Real UTC time when the harvest started.
  final DateTime harvestedAtUtc;

  /// Deterministic wet/dry yield estimate and factor breakdown.
  final HarvestResult harvest;

  /// Drying progress and environment history.
  final DryingBatch drying;

  /// Curing state, once the drying stage is complete.
  final CuringJar? curing;

  /// Current lifecycle stage.
  final HarvestProcessStage stage;

  /// Whether this batch can safely enter curing.
  bool get canStartCuring => stage == HarvestProcessStage.readyForCuring;

  /// Whether this harvest is ready for final storage.
  bool get canStore => stage == HarvestProcessStage.curing;

  /// Advances drying with the recorded environment.
  HarvestProcess advanceDrying({
    required Duration elapsed,
    required double temperatureCelsius,
    required double relativeHumidityPercent,
  }) {
    if (stage != HarvestProcessStage.drying) {
      throw StateError('Only a drying harvest can be advanced.');
    }
    final nextDrying = drying.advance(
      elapsed: elapsed,
      temperatureCelsius: temperatureCelsius,
      relativeHumidityPercent: relativeHumidityPercent,
    );
    final nextStage = nextDrying.moldRisk
        ? HarvestProcessStage.spoiled
        : nextDrying.isComplete
        ? HarvestProcessStage.readyForCuring
        : HarvestProcessStage.drying;
    return _copyWith(drying: nextDrying, stage: nextStage);
  }

  /// Moves a safely dried batch into its curing jar.
  HarvestProcess startCuring() {
    if (!canStartCuring) {
      throw StateError('Only a safely dried harvest can enter curing.');
    }
    return _copyWith(
      curing: CuringJar.fromDryingBatch(drying),
      stage: HarvestProcessStage.curing,
    );
  }

  /// Advances curing using the current room humidity.
  HarvestProcess advanceCuring({
    required Duration elapsed,
    required double roomHumidityPercent,
  }) {
    if (stage != HarvestProcessStage.curing || curing == null) {
      throw StateError('Only a harvest in curing can be advanced.');
    }
    return _copyWith(
      curing: curing!.advance(
        elapsed: elapsed,
        roomHumidityPercent: roomHumidityPercent,
      ),
    );
  }

  /// Player action: ventilates the active curing jar.
  HarvestProcess burpJar() {
    if (stage != HarvestProcessStage.curing || curing == null) {
      throw StateError('Only a harvest in curing can be ventilated.');
    }
    return _copyWith(curing: curing!.burpJar());
  }

  /// Disposes of a spoiled batch so it cannot enter storage.
  HarvestProcess disposeSpoiled() {
    if (stage != HarvestProcessStage.spoiled || !drying.moldRisk) {
      throw StateError('Only a spoiled harvest can be disposed of as waste.');
    }
    return _copyWith(stage: HarvestProcessStage.disposed);
  }

  /// Finalizes a stored harvest after the full grow's storage check passes.
  HarvestProcess complete() {
    if (stage != HarvestProcessStage.stored) {
      throw StateError('Only a stored harvest can be finalized.');
    }
    return _copyWith(stage: HarvestProcessStage.completed);
  }

  /// Completes curing and makes this harvest available in storage.
  HarvestProcess finishCuring() {
    if (stage != HarvestProcessStage.curing ||
        curing == null ||
        curing!.elapsedSeconds == 0) {
      throw StateError('Curing must have started before storage.');
    }
    return _copyWith(stage: HarvestProcessStage.stored);
  }

  /// Serializes the full lifecycle, preserving the original harvest estimate.
  Map<String, Object?> toJson() => <String, Object?>{
    'id': id,
    'plantId': plantId,
    'strainId': strainId,
    'harvestedAtUtc': harvestedAtUtc.toIso8601String(),
    'harvest': harvest.toJson(),
    'drying': drying.toJson(),
    'curing': curing?.toJson(),
    'stage': stage.name,
  };

  HarvestProcess _copyWith({
    DryingBatch? drying,
    CuringJar? curing,
    HarvestProcessStage? stage,
  }) => HarvestProcess._(
    id: id,
    plantId: plantId,
    strainId: strainId,
    harvestedAtUtc: harvestedAtUtc,
    harvest: harvest,
    drying: drying ?? this.drying,
    curing: curing ?? this.curing,
    stage: stage ?? this.stage,
  );
}

String _readString(Object? value, String field) {
  if (value is! String || value.trim().isEmpty) {
    throw FormatException('Invalid harvest.$field.');
  }
  return value;
}

Map<String, Object?> _readObject(Object? value, String field) {
  if (value is! Map) throw FormatException('Invalid harvest.$field.');
  return Map<String, Object?>.from(value);
}
