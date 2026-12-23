import 'dart:math' as math;

import 'package:growcrafter_academy/core/config/harvest_config.dart';
import 'package:growcrafter_academy/core/config/plant_config.dart';
import 'package:growcrafter_academy/core/sim/genetics/phenotype.dart';
import 'package:growcrafter_academy/core/sim/genetics/strain_def.dart';
import 'package:growcrafter_academy/core/sim/plant_state.dart';

/// Validated equipment values used by the in-game harvest estimator.
final class HarvestEquipment {
  /// Creates a harvest equipment profile.
  HarvestEquipment({
    required this.lampPowerWatts,
    required this.lampEfficiency,
    required this.dailyLightHours,
    required this.coverageFraction,
    required this.plantCount,
  }) {
    if (!lampPowerWatts.isFinite ||
        lampPowerWatts <= 0 ||
        !lampEfficiency.isFinite ||
        lampEfficiency <= 0 ||
        lampEfficiency > 1 ||
        !dailyLightHours.isFinite ||
        dailyLightHours <= 0 ||
        dailyLightHours > 24 ||
        !coverageFraction.isFinite ||
        coverageFraction <= 0 ||
        coverageFraction > 1 ||
        plantCount < 1 ||
        plantCount > plantSlotCount) {
      throw ArgumentError('Invalid harvest equipment profile.');
    }
  }

  /// Installed lamp power in in-game watts.
  final double lampPowerWatts;

  /// Fraction of lamp power converted to useful light, from 0 to 1.
  final double lampEfficiency;

  /// Daily lamp operating time in simulation hours.
  final double dailyLightHours;

  /// Fraction of the grow area covered by useful light, from 0 to 1.
  final double coverageFraction;

  /// Number of plants sharing the same grow area.
  final int plantCount;
}

/// Per-phase care time recorded by the plant simulation.
final class HarvestCareHistory {
  HarvestCareHistory._({
    required Map<PlantStage, int> optimalSecondsByStage,
    required Map<PlantStage, int> totalSecondsByStage,
  }) : optimalSecondsByStage = Map.unmodifiable(optimalSecondsByStage),
       totalSecondsByStage = Map.unmodifiable(totalSecondsByStage);

  /// Reads optimal and total care seconds from a saved plant snapshot.
  ///
  /// Older saves do not contain total phase durations. Those phases remain
  /// unknown and are omitted from the weighted average.
  factory HarvestCareHistory.fromPlantState(PlantState plant) {
    final optimal = <PlantStage, int>{};
    final total = <PlantStage, int>{};
    for (final stage in _stageWeights.keys) {
      final rawTotal = plant.careStats['${stage.name}TotalSeconds'];
      if (rawTotal is! int || rawTotal <= 0) continue;
      final rawOptimal = plant.careStats[stage.name];
      final optimalSeconds = rawOptimal is int && rawOptimal > 0
          ? rawOptimal
          : 0;
      optimal[stage] = optimalSeconds > rawTotal ? rawTotal : optimalSeconds;
      total[stage] = rawTotal;
    }
    return HarvestCareHistory._(
      optimalSecondsByStage: optimal,
      totalSecondsByStage: total,
    );
  }

  static const Map<PlantStage, double> _stageWeights = {
    PlantStage.seed: harvestSeedCareWeight,
    PlantStage.germination: harvestGerminationCareWeight,
    PlantStage.seedling: harvestSeedlingCareWeight,
    PlantStage.vegetative: harvestVegetativeCareWeight,
    PlantStage.preflower: harvestPreflowerCareWeight,
    PlantStage.flowering: harvestFloweringCareWeight,
  };

  /// Optimal-range simulation seconds accumulated in each growth phase.
  final Map<PlantStage, int> optimalSecondsByStage;

  /// Total simulation seconds accumulated in each growth phase.
  final Map<PlantStage, int> totalSecondsByStage;

  /// Weighted fraction of recorded care time spent in the optimal ranges.
  ///
  /// Unknown phases are excluded; if no phase totals exist, a neutral
  /// provisional value is returned for backwards compatibility.
  double get optimalCareFraction {
    var weightedCare = 0.0;
    var knownWeight = 0.0;
    for (final entry in _stageWeights.entries) {
      final total = totalSecondsByStage[entry.key] ?? 0;
      if (total <= 0) continue;
      final optimal = optimalSecondsByStage[entry.key] ?? 0;
      final fraction = (optimal / total).clamp(0, 1).toDouble();
      weightedCare += fraction * entry.value;
      knownWeight += entry.value;
    }
    if (knownWeight == 0) return harvestUnknownCareAdherence;
    return weightedCare / knownWeight;
  }
}

/// Deterministic output from the MVP harvest calculation.
final class HarvestResult {
  /// Creates one harvest estimate and its explainable factor breakdown.
  const HarvestResult({
    required this.wetWeightGrams,
    required this.dryWeightGrams,
    required this.qualityFactor,
    required this.lightEnergyFactor,
    required this.careYieldFactor,
    required this.stressFactor,
    required this.potSizeFactor,
    required this.plantDensityFactor,
    required this.ripenessYieldFactor,
  });

  /// Restores a validated harvest estimate from save data.
  factory HarvestResult.fromJson(Map<String, Object?> json) {
    double read(String key, {double minimum = 0, double? maximum}) {
      final raw = json[key];
      if (raw is! num || !raw.toDouble().isFinite) {
        throw FormatException('Invalid harvest.$key.');
      }
      final value = raw.toDouble();
      if (value < minimum || (maximum != null && value > maximum)) {
        throw FormatException('Invalid harvest.$key.');
      }
      return value;
    }

    return HarvestResult(
      wetWeightGrams: read('wetWeightGrams', minimum: 0.000001),
      dryWeightGrams: read('dryWeightGrams', minimum: 0.000001),
      qualityFactor: read('qualityFactor', maximum: 1),
      lightEnergyFactor: read('lightEnergyFactor', minimum: 0.000001),
      careYieldFactor: read('careYieldFactor', minimum: 0.000001),
      stressFactor: read('stressFactor', minimum: 0.000001),
      potSizeFactor: read('potSizeFactor', minimum: 0.000001),
      plantDensityFactor: read('plantDensityFactor', minimum: 0.000001),
      ripenessYieldFactor: read('ripenessYieldFactor', minimum: 0.000001),
    );
  }

  /// Estimated wet plant mass in grams.
  final double wetWeightGrams;

  /// Estimated dry mass in grams.
  final double dryWeightGrams;

  /// Normalized quality factor from 0 to 1 for the later report feature.
  final double qualityFactor;

  /// Normalized factor derived from delivered light energy.
  final double lightEnergyFactor;

  /// Yield factor derived from the recorded care history.
  final double careYieldFactor;

  /// Yield factor remaining after accumulated plant stress.
  final double stressFactor;

  /// Yield factor derived from the plant's pot volume.
  final double potSizeFactor;

  /// Yield factor derived from the number of plants in the grow area.
  final double plantDensityFactor;

  /// Yield factor derived from the supplied normalized ripeness.
  final double ripenessYieldFactor;

  /// Serializes the estimate for deterministic tests and later reports.
  Map<String, Object?> toJson() => <String, Object?>{
    'wetWeightGrams': wetWeightGrams,
    'dryWeightGrams': dryWeightGrams,
    'qualityFactor': qualityFactor,
    'lightEnergyFactor': lightEnergyFactor,
    'careYieldFactor': careYieldFactor,
    'stressFactor': stressFactor,
    'potSizeFactor': potSizeFactor,
    'plantDensityFactor': plantDensityFactor,
    'ripenessYieldFactor': ripenessYieldFactor,
  };
}

/// Pure, deterministic calculation of the MVP wet and dry harvest estimate.
abstract final class HarvestCalculator {
  /// Calculates a harvest estimate from the plant, equipment and care history.
  ///
  /// [phenotype] already contains the strain's base yield factor plus its
  /// deterministic seed-specific variation.
  static HarvestResult calculateHarvest({
    required PlantState plant,
    required StrainDef strain,
    required Phenotype phenotype,
    required HarvestEquipment equipment,
    required HarvestCareHistory careHistory,
    required double ripeness,
  }) {
    if (plant.strainId != strain.id) {
      throw ArgumentError('Plant and strain identifiers do not match.');
    }
    if (strain.status != StrainReviewStatus.approved) {
      throw StateError('Harvest calculation requires an approved strain.');
    }
    if (plant.stage != PlantStage.ripe ||
        plant.health <= 0 ||
        plant.rootHealth <= 0) {
      throw StateError('Only a living, ripe plant can be harvested.');
    }
    if (!ripeness.isFinite || ripeness < 0 || ripeness > 1) {
      throw ArgumentError.value(ripeness, 'ripeness');
    }
    final growDays = plant.ageSimSeconds / harvestSecondsPerDay;
    if (growDays <= 0) {
      throw StateError('A ripe plant must have a positive simulation age.');
    }

    final deliveredLightEnergy =
        equipment.lampPowerWatts *
        equipment.lampEfficiency *
        equipment.dailyLightHours *
        growDays *
        equipment.coverageFraction;
    const referenceLightEnergy =
        harvestReferenceLampPowerWatts *
        harvestReferenceLampEfficiency *
        harvestReferenceDailyLightHours *
        harvestReferenceGrowDays *
        harvestReferenceCoverageFraction;
    final lightEnergyFactor = (deliveredLightEnergy / referenceLightEnergy)
        .clamp(harvestMinimumLightFactor, harvestMaximumLightFactor);

    final careAdherence = careHistory.optimalCareFraction;
    final careYieldFactor =
        harvestMinimumCareYieldFactor +
        careAdherence * (1 - harvestMinimumCareYieldFactor);
    final stressFactor = 1 - plant.stress / 100 * harvestStressYieldPenalty;
    final potSizeFactor = math
        .pow(
          plant.potSizeLiters / harvestReferencePotSizeLiters,
          harvestPotSizeExponent,
        )
        .toDouble()
        .clamp(harvestMinimumPotSizeFactor, harvestMaximumPotSizeFactor);
    final plantDensityFactor =
        (1 -
                (equipment.plantCount - 1) *
                    harvestPlantCrowdingPenaltyPerAdditionalPlant)
            .clamp(0, 1)
            .toDouble();
    final maximumRipenessDeviation = math.max(
      harvestOptimalRipeness,
      1 - harvestOptimalRipeness,
    );
    final ripenessDeviation =
        ((ripeness - harvestOptimalRipeness).abs() / maximumRipenessDeviation)
            .clamp(0, 1)
            .toDouble();
    final ripenessYieldFactor =
        1 - ripenessDeviation * harvestRipenessYieldPenalty;
    final ripenessQualityFactor =
        1 - ripenessDeviation * harvestRipenessQualityPenalty;

    final wetWeightGrams =
        harvestReferenceWetWeightGrams *
        lightEnergyFactor *
        phenotype.yieldFactor *
        careYieldFactor *
        stressFactor *
        potSizeFactor *
        plantDensityFactor *
        ripenessYieldFactor;
    final dryWeightGrams = wetWeightGrams * harvestDryWeightRatio;
    final qualityFactor =
        (careAdherence * harvestCareQualityWeight +
            stressFactor * harvestStressQualityWeight +
            ripenessQualityFactor * harvestRipenessQualityWeight) /
        harvestQualityWeightTotal;

    return HarvestResult(
      wetWeightGrams: wetWeightGrams,
      dryWeightGrams: dryWeightGrams,
      qualityFactor: qualityFactor.clamp(0, 1).toDouble(),
      lightEnergyFactor: lightEnergyFactor,
      careYieldFactor: careYieldFactor,
      stressFactor: stressFactor,
      potSizeFactor: potSizeFactor,
      plantDensityFactor: plantDensityFactor,
      ripenessYieldFactor: ripenessYieldFactor,
    );
  }
}
