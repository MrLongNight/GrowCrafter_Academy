import 'dart:math' as math;

import 'package:growcrafter_academy/core/config/harvest_config.dart';

/// Immutable result of the post-harvest drying stage.
final class DryingBatch {
  /// Starts drying a fresh wet harvest.
  factory DryingBatch.start({
    required double wetWeightGrams,
    required double initialQuality,
  }) {
    _validatePositive(wetWeightGrams, 'wetWeightGrams');
    _validateUnit(initialQuality, 'initialQuality');
    return DryingBatch._(
      wetWeightGrams: wetWeightGrams,
      elapsedSeconds: 0,
      effectiveSeconds: 0,
      moldExposureSeconds: 0,
      initialQuality: initialQuality,
      relativeHumidityPercent: 60,
    );
  }

  const DryingBatch._({
    required this.wetWeightGrams,
    required this.elapsedSeconds,
    required this.effectiveSeconds,
    required this.moldExposureSeconds,
    required this.initialQuality,
    required this.relativeHumidityPercent,
  });

  /// Restores a validated drying batch from save data.
  factory DryingBatch.fromJson(Map<String, Object?> json) {
    final wetWeight = _readFiniteNumber(
      json['wetWeightGrams'],
      'wetWeightGrams',
    );
    final elapsed = _readNonNegativeInt(
      json['elapsedSeconds'],
      'elapsedSeconds',
    );
    final effective = _readFiniteNumber(
      json['effectiveSeconds'],
      'effectiveSeconds',
    );
    final moldExposure = _readNonNegativeInt(
      json['moldExposureSeconds'],
      'moldExposureSeconds',
    );
    final quality = _readUnitNumber(json['initialQuality'], 'initialQuality');
    final humidity = _readBoundedNumber(
      json['relativeHumidityPercent'],
      'relativeHumidityPercent',
      0,
      100,
    );
    if (wetWeight <= 0 || effective < 0) {
      throw const FormatException('Invalid drying batch values.');
    }
    return DryingBatch._(
      wetWeightGrams: wetWeight,
      elapsedSeconds: elapsed,
      effectiveSeconds: effective,
      moldExposureSeconds: moldExposure,
      initialQuality: quality,
      relativeHumidityPercent: humidity,
    );
  }

  /// Serializes every drying input needed for deterministic restoration.
  Map<String, Object?> toJson() => <String, Object?>{
    'wetWeightGrams': wetWeightGrams,
    'elapsedSeconds': elapsedSeconds,
    'effectiveSeconds': effectiveSeconds,
    'moldExposureSeconds': moldExposureSeconds,
    'initialQuality': initialQuality,
    'relativeHumidityPercent': relativeHumidityPercent,
  };

  /// Original wet harvest mass.
  final double wetWeightGrams;

  /// Elapsed simulation seconds at the drying location.
  final int elapsedSeconds;

  /// Environment-adjusted drying time.
  final double effectiveSeconds;

  /// Cumulative time spent above the mold-risk humidity threshold.
  final int moldExposureSeconds;

  /// Quality entering the drying stage.
  final double initialQuality;

  /// Last recorded drying-room relative humidity.
  final double relativeHumidityPercent;

  /// Whether the batch has reached the configured drying endpoint.
  bool get isComplete => effectiveSeconds >= harvestDryingTargetSeconds;

  /// Remaining mass, approaching the configured dry-mass ratio.
  double get currentWeightGrams {
    final progress = (effectiveSeconds / harvestDryingTargetSeconds)
        .clamp(0, 1)
        .toDouble();
    return wetWeightGrams * (1 - (1 - harvestDryWeightRatio) * progress);
  }

  /// Quality after drying speed and humidity-related mold pressure.
  double get qualityFactor {
    final tooFast = math.max(
      0,
      effectiveSeconds / math.max(1, elapsedSeconds) - 1.15,
    );
    final moldPenalty = moldRisk ? harvestDryingMoldPenalty : 0.0;
    return (initialQuality - tooFast * harvestDryingFastPenalty - moldPenalty)
        .clamp(0, 1)
        .toDouble();
  }

  /// Elevated humidity for several days creates a deterministic mold risk.
  bool get moldRisk => moldExposureSeconds >= harvestDryingMoldDelaySeconds;

  /// Advances the batch using one constant environment for this interval.
  DryingBatch advance({
    required Duration elapsed,
    required double temperatureCelsius,
    required double relativeHumidityPercent,
  }) {
    if (elapsed.isNegative ||
        !temperatureCelsius.isFinite ||
        !relativeHumidityPercent.isFinite ||
        temperatureCelsius < 0 ||
        relativeHumidityPercent < 0 ||
        relativeHumidityPercent > 100) {
      throw ArgumentError('Invalid drying interval or environment.');
    }
    if (isComplete || elapsed == Duration.zero) return this;
    final temperatureFactor =
        (temperatureCelsius / harvestDryingReferenceTemperature).clamp(
          0.65,
          1.35,
        );
    final humidityFactor =
        (harvestDryingReferenceHumidity / math.max(1, relativeHumidityPercent))
            .clamp(0.65, 1.35);
    return DryingBatch._(
      wetWeightGrams: wetWeightGrams,
      elapsedSeconds: elapsedSeconds + elapsed.inSeconds,
      effectiveSeconds:
          effectiveSeconds +
          elapsed.inSeconds * temperatureFactor * humidityFactor,
      moldExposureSeconds:
          moldExposureSeconds +
          (relativeHumidityPercent >= harvestDryingMoldHumidityThreshold
              ? elapsed.inSeconds
              : 0),
      initialQuality: initialQuality,
      relativeHumidityPercent: relativeHumidityPercent,
    );
  }

  static void _validatePositive(double value, String name) {
    if (!value.isFinite || value <= 0) throw ArgumentError.value(value, name);
  }

  static void _validateUnit(double value, String name) {
    if (!value.isFinite || value < 0 || value > 1) {
      throw ArgumentError.value(value, name);
    }
  }
}

/// Immutable curing state. Quality gain has diminishing returns over time.
final class CuringJar {
  /// Creates a jar from a completed drying batch.
  factory CuringJar.fromDryingBatch(DryingBatch batch) {
    if (!batch.isComplete || batch.moldRisk) {
      throw StateError('Only a safely dried batch can enter curing.');
    }
    return CuringJar._(
      dryWeightGrams: batch.currentWeightGrams,
      baseQuality: batch.qualityFactor,
      elapsedSeconds: 0,
      highHumiditySeconds: 0,
      burpOffsetPercent: 0,
      burpCount: 0,
    );
  }

  const CuringJar._({
    required this.dryWeightGrams,
    required this.baseQuality,
    required this.elapsedSeconds,
    required this.highHumiditySeconds,
    required this.burpOffsetPercent,
    required this.burpCount,
  });

  /// Restores a validated curing jar from save data.
  factory CuringJar.fromJson(Map<String, Object?> json) {
    final weight = _readFiniteNumber(json['dryWeightGrams'], 'dryWeightGrams');
    final quality = _readUnitNumber(json['baseQuality'], 'baseQuality');
    final elapsed = _readNonNegativeInt(
      json['elapsedSeconds'],
      'elapsedSeconds',
    );
    final humidity = _readNonNegativeInt(
      json['highHumiditySeconds'],
      'highHumiditySeconds',
    );
    final offset = _readFiniteNumber(
      json['burpOffsetPercent'],
      'burpOffsetPercent',
    );
    final burps = _readNonNegativeInt(json['burpCount'], 'burpCount');
    if (weight <= 0 || offset < 0) {
      throw const FormatException('Invalid curing jar values.');
    }
    return CuringJar._(
      dryWeightGrams: weight,
      baseQuality: quality,
      elapsedSeconds: elapsed,
      highHumiditySeconds: humidity,
      burpOffsetPercent: offset,
      burpCount: burps,
    );
  }

  /// Serializes the complete curing state for deterministic restoration.
  Map<String, Object?> toJson() => <String, Object?>{
    'dryWeightGrams': dryWeightGrams,
    'baseQuality': baseQuality,
    'elapsedSeconds': elapsedSeconds,
    'highHumiditySeconds': highHumiditySeconds,
    'burpOffsetPercent': burpOffsetPercent,
    'burpCount': burpCount,
  };

  /// Dry mass stored in this jar.
  final double dryWeightGrams;

  /// Quality entering the curing stage.
  final double baseQuality;

  /// Total simulated curing time.
  final int elapsedSeconds;

  /// Time spent in excessively humid storage conditions.
  final int highHumiditySeconds;

  /// Remaining relative-humidity reduction from the most recent burp.
  final double burpOffsetPercent;

  /// Number of player-triggered jar ventilation actions.
  final int burpCount;

  /// Curing improves quality with a diminishing return, capped at eight weeks.
  double get qualityFactor {
    final days = elapsedSeconds / harvestSecondsPerDay;
    final improvement =
        harvestCuringMaximumImprovement *
        (1 - math.exp(-days / harvestCuringImprovementHalfLifeDays));
    final humidityPenalty =
        highHumiditySeconds /
        harvestSecondsPerDay *
        harvestCuringHighHumidityPenaltyPerDay;
    return (baseQuality + improvement - humidityPenalty).clamp(0, 1).toDouble();
  }

  /// Current estimated humidity inside the jar.
  double humidityAfter(Duration sinceLastBurp, double roomHumidityPercent) {
    if (!roomHumidityPercent.isFinite ||
        roomHumidityPercent < 0 ||
        roomHumidityPercent > 100 ||
        sinceLastBurp.isNegative) {
      throw ArgumentError('Invalid curing humidity input.');
    }
    final decay = math.pow(0.5, sinceLastBurp.inSeconds / harvestSecondsPerDay);
    return (roomHumidityPercent - burpOffsetPercent * decay)
        .clamp(0, 100)
        .toDouble();
  }

  /// Advances curing; use the same ambient humidity for chunking equivalence.
  CuringJar advance({
    required Duration elapsed,
    required double roomHumidityPercent,
  }) {
    if (elapsed.isNegative ||
        !roomHumidityPercent.isFinite ||
        roomHumidityPercent < 0 ||
        roomHumidityPercent > 100) {
      throw ArgumentError('Invalid curing interval or humidity.');
    }
    return CuringJar._(
      dryWeightGrams: dryWeightGrams,
      baseQuality: baseQuality,
      elapsedSeconds: elapsedSeconds + elapsed.inSeconds,
      highHumiditySeconds:
          highHumiditySeconds +
          (roomHumidityPercent >= harvestCuringHighHumidityThreshold
              ? elapsed.inSeconds
              : 0),
      burpOffsetPercent:
          burpOffsetPercent *
          math.pow(0.5, elapsed.inSeconds / harvestSecondsPerDay),
      burpCount: burpCount,
    );
  }

  /// Player action: ventilates the jar and temporarily lowers its humidity.
  CuringJar burpJar() => CuringJar._(
    dryWeightGrams: dryWeightGrams,
    baseQuality: baseQuality,
    elapsedSeconds: elapsedSeconds,
    highHumiditySeconds: highHumiditySeconds,
    burpOffsetPercent: burpOffsetPercent + harvestCuringBurpHumidityReduction,
    burpCount: burpCount + 1,
  );
}

double _readFiniteNumber(Object? value, String field) {
  if (value is! num || !value.toDouble().isFinite) {
    throw FormatException('Invalid $field.');
  }
  return value.toDouble();
}

int _readNonNegativeInt(Object? value, String field) {
  if (value is! int || value < 0) throw FormatException('Invalid $field.');
  return value;
}

double _readUnitNumber(Object? value, String field) {
  final number = _readFiniteNumber(value, field);
  if (number < 0 || number > 1) throw FormatException('Invalid $field.');
  return number;
}

double _readBoundedNumber(
  Object? value,
  String field,
  double minimum,
  double maximum,
) {
  final number = _readFiniteNumber(value, field);
  if (number < minimum || number > maximum) {
    throw FormatException('Invalid $field.');
  }
  return number;
}
