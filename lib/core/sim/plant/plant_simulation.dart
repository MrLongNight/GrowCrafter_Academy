import 'package:growcrafter_academy/core/config/plant_config.dart';
import 'package:growcrafter_academy/core/events/game_event.dart';
import 'package:growcrafter_academy/core/random/seeded_rng.dart';
import 'package:growcrafter_academy/core/sim/climate/tent_climate.dart';
import 'package:growcrafter_academy/core/sim/genetics/seed_germination.dart';
import 'package:growcrafter_academy/core/sim/genetics/strain_def.dart';
import 'package:growcrafter_academy/core/sim/plant/plant_health_rules.dart';
import 'package:growcrafter_academy/core/sim/plant_state.dart';

/// Result of advancing one plant by one fixed simulation minute.
final class PlantSimulationResult {
  /// Creates a plant simulation result.
  PlantSimulationResult({required this.plant, required List<GameEvent> events})
    : events = List<GameEvent>.unmodifiable(events);

  /// Updated plant state.
  final PlantState plant;

  /// Events emitted during this step.
  final List<GameEvent> events;
}

/// Deterministic one-minute plant physiology and growth rules.
final class PlantSimulation {
  /// Advances [plant] by exactly one simulation minute.
  static PlantSimulationResult advanceMinute({
    required PlantState plant,
    required StrainDef strain,
    required TentClimate climate,
    required double lightFactor,
    required double lightHoursPerDay,
    required SeededRng rng,
    bool lightOn = true,
  }) {
    if (!lightFactor.isFinite ||
        lightFactor < 0 ||
        !lightHoursPerDay.isFinite ||
        lightHoursPerDay < 0 ||
        lightHoursPerDay > 24) {
      throw ArgumentError('Invalid plant light conditions.');
    }
    if (plant.stage == PlantStage.ripe ||
        plant.health <= 0 ||
        plant.rootHealth <= 0) {
      return PlantSimulationResult(plant: plant, events: const []);
    }

    final age = plant.ageSimSeconds + 60;
    final waterUse =
        plantBaseWaterConsumption *
        (plantBaseWaterUseOffset + plant.size) *
        (1 +
            (climate.temperatureCelsius - 20).clamp(
                  0,
                  plantTemperatureWaterRangeCelsius,
                ) /
                plantTemperatureWaterDivisor) *
        (plantHumidityWaterOffset + climate.relativeHumidityPercent / 100) *
        (plantLightWaterOffset + lightFactor.clamp(0, 2)) *
        (plantReferencePotSizeLiters / plant.potSizeLiters).clamp(
          plantMinimumPotWaterFactor,
          plantMaximumPotWaterFactor,
        );
    final nutrientUse =
        plantBaseNutrientConsumption *
        (plantBaseNutrientUseOffset + plant.size) *
        _nutrientPhaseMultiplier(plant.stage);
    final moisture = (plant.moisture - waterUse).clamp(0, 100).toDouble();
    final nutrients = (plant.nutrients - nutrientUse).clamp(0, 100).toDouble();

    final stressPressure = _stressPressure(
      moisture: moisture,
      nutrients: nutrients,
      temperature: climate.temperatureCelsius,
      humidity: climate.relativeHumidityPercent,
      lightFactor: lightFactor,
      lightOn: lightOn,
      substratePh: plant.substratePh,
      stage: plant.stage,
    );
    final stressTolerance = _phenotypeValue(
      plant,
      'stressTolerance',
      strain.stressTolerance,
    );
    final adjustedStressPressure =
        stressPressure * (1 - stressTolerance * 0.35);
    final stress =
        (plant.stress +
                adjustedStressPressure * plantStressGainPerMinute -
                (adjustedStressPressure == 0
                    ? plantStressRecoveryPerMinute
                    : 0))
            .clamp(0, 100)
            .toDouble();
    final rootDamage = moisture > 88
        ? plantRootDamagePerMinute
        : -plantRootDamagePerMinute * plantRootRecoveryFactor;
    final rootHealth = (plant.rootHealth - rootDamage).clamp(0, 100).toDouble();
    final moldProbability = PlantHealthRules.moldProbability(
      stage: plant.stage,
      strain: strain,
      climate: climate,
      susceptibilityOverride: _phenotypeValue(
        plant,
        'moldSusceptibility',
        strain.moldSusceptibility,
      ),
    );
    final moldDetected = rng.chance(moldProbability);
    final stageStartedAt = plant.careStats['stageStartedAtSeconds'];
    final stageElapsed = age - (stageStartedAt is int ? stageStartedAt : 0);
    final germinationFailed =
        plant.stage == PlantStage.seed &&
        stageElapsed >= plantSeedGerminationSeconds &&
        !SeedGermination.attempt(
          rng: rng,
          temperatureCelsius: climate.temperatureCelsius,
          moisturePercent: moisture,
        ).germinated;
    final health = moldDetected || germinationFailed
        ? 0.0
        : (plant.health -
                  (stress > 75 ? plantHealthDamagePerMinute : 0) +
                  (stress < 20
                      ? plantStressRecoveryPerMinute * plantHealthRecoveryFactor
                      : 0))
              .clamp(0, 100)
              .toDouble();

    final growthConditions = _growthFactor(
      moisture: moisture,
      nutrients: nutrients,
      temperature: climate.temperatureCelsius,
      humidity: climate.relativeHumidityPercent,
      lightFactor: lightFactor,
      health: health,
      stage: plant.stage,
      substratePh: plant.substratePh,
    );
    final size =
        plant.size +
        plantMaximumGrowthPerMinute *
            growthConditions *
            _phenotypeValue(plant, 'yieldFactor', 1) *
            _phenotypeValue(plant, 'heightFactor', 1);
    final nextStage = germinationFailed
        ? (stage: plant.stage, careStats: plant.careStats)
        : _nextStage(
            current: plant.stage,
            ageSeconds: age,
            strain: strain,
            lightHoursPerDay: lightHoursPerDay,
            careStats: plant.careStats,
          );
    final careStats = _updatedCareStats(
      plant.careStats,
      plant.stage,
      growthConditions >= 0.75,
    );
    final nextCareStats = nextStage.careStats == null
        ? careStats
        : {...careStats, ...nextStage.careStats!};
    final next = plant.copyWith(
      ageSimSeconds: age,
      size: size,
      moisture: moisture,
      nutrients: nutrients,
      health: health,
      stress: stress,
      rootHealth: rootHealth,
      stage: nextStage.stage,
      careStats: nextCareStats,
    );
    final events = <GameEvent>[];
    if (nextStage.stage != plant.stage) {
      events.add(
        PlantStageChanged(
          fromStageIndex: plant.stage.index,
          toStageIndex: nextStage.stage.index,
        ),
      );
    }
    if ((plant.health > 0 && health <= 0) ||
        (plant.rootHealth > 0 && rootHealth <= 0)) {
      final factors = _contributingFactors(
        moisture: moisture,
        nutrients: nutrients,
        temperature: climate.temperatureCelsius,
        humidity: climate.relativeHumidityPercent,
        lightFactor: lightFactor,
        lightOn: lightOn,
        substratePh: plant.substratePh,
        stage: plant.stage,
        mold: moldDetected,
        germinationFailed: germinationFailed,
      );
      events.add(
        PlantDied(
          cause: germinationFailed
              ? PlantDeathCause.other
              : PlantHealthRules.deathCause(
                  mold: moldDetected,
                  rootHealth: rootHealth,
                  nutrients: nutrients,
                  temperatureCelsius: climate.temperatureCelsius,
                ),
          contributingFactors: factors,
        ),
      );
    }
    return PlantSimulationResult(plant: next, events: events);
  }
}

({PlantStage stage, Map<String, Object?>? careStats}) _nextStage({
  required PlantStage current,
  required int ageSeconds,
  required StrainDef strain,
  required double lightHoursPerDay,
  required Map<String, Object?> careStats,
}) {
  final rawStart = careStats['stageStartedAtSeconds'];
  final stageStartedAt = rawStart is int ? rawStart : 0;
  final stageAge = ageSeconds - stageStartedAt;

  ({PlantStage stage, Map<String, Object?>? careStats}) transition(
    PlantStage next,
  ) => (
    stage: next,
    careStats: {...careStats, 'stageStartedAtSeconds': ageSeconds},
  );

  switch (current) {
    case PlantStage.seed:
      if (stageAge >= plantSeedGerminationSeconds) {
        return transition(PlantStage.germination);
      }
    case PlantStage.germination:
      if (stageAge >= plantGerminationSeedlingSeconds) {
        return transition(PlantStage.seedling);
      }
    case PlantStage.seedling:
      if (stageAge >= plantSeedlingVegetativeSeconds) {
        return transition(PlantStage.vegetative);
      }
    case PlantStage.vegetative:
      if (strain.type == StrainType.auto &&
          ageSeconds >= plantAutoFloweringAgeSeconds) {
        return transition(PlantStage.flowering);
      }
      if (stageAge >= strain.vegRecommendedDays * 86400) {
        if (lightHoursPerDay <= plantPhotoperiodFloweringHours) {
          return transition(PlantStage.flowering);
        }
        return transition(PlantStage.preflower);
      }
    case PlantStage.preflower:
      if (lightHoursPerDay <= plantPhotoperiodFloweringHours) {
        return transition(PlantStage.flowering);
      }
    case PlantStage.flowering:
      if (stageAge >= strain.floweringDays * 86400) {
        return transition(PlantStage.ripe);
      }
    case PlantStage.ripe:
  }
  return (stage: current, careStats: null);
}

List<String> _contributingFactors({
  required double moisture,
  required double nutrients,
  required double temperature,
  required double humidity,
  required double lightFactor,
  required bool lightOn,
  required double substratePh,
  required PlantStage stage,
  required bool mold,
  required bool germinationFailed,
}) {
  final factors = <String>[];
  if (germinationFailed) factors.add('germinationFailed');
  if (mold) factors.add('moldPressure');
  if (substratePh < plantLowSubstratePhStress ||
      substratePh > plantUpperSubstratePhStress) {
    factors.add('substratePhStress');
  }
  if (moisture < plantLowMoistureStressPercent) factors.add('underwatering');
  if (moisture > plantUpperMoistureStressPercent) factors.add('overwatering');
  if (nutrients < plantLowNutrientStressPercent) {
    factors.add('nutrientDeficiency');
  }
  if (nutrients > plantUpperNutrientStressPercent) factors.add('nutrientBurn');
  if (temperature < plantLowTemperatureStressCelsius) {
    factors.add('coldStress');
  }
  if (temperature > plantUpperTemperatureStressCelsius) {
    factors.add('heatStress');
  }
  if (humidity < plantLowHumidityStressPercent) {
    factors.add('lowHumidity');
  }
  if (humidity > _upperHumidityStressLimit(stage)) {
    factors.add('highHumidity');
  }
  if (lightOn && lightFactor < plantLowLightStressFactor) {
    factors.add('lightInsufficient');
  }
  if (lightFactor > plantUpperLightStressFactor) {
    factors.add('lightTooClose');
  }
  return List<String>.unmodifiable(factors);
}

double _nutrientPhaseMultiplier(PlantStage stage) => switch (stage) {
  PlantStage.seed => plantSeedNutrientMultiplier,
  PlantStage.germination => plantGerminationNutrientMultiplier,
  PlantStage.seedling => plantSeedlingNutrientMultiplier,
  PlantStage.vegetative => plantVegetativeNutrientMultiplier,
  PlantStage.preflower => plantPreflowerNutrientMultiplier,
  PlantStage.flowering => plantFloweringNutrientMultiplier,
  PlantStage.ripe => plantRipeNutrientMultiplier,
};

double _upperHumidityStressLimit(PlantStage stage) =>
    stage == PlantStage.flowering ? 75 : plantUpperHumidityStressPercent;

double _stressPressure({
  required double moisture,
  required double nutrients,
  required double temperature,
  required double humidity,
  required double lightFactor,
  required bool lightOn,
  required double substratePh,
  required PlantStage stage,
}) {
  var pressure = 0.0;
  if (moisture < plantLowMoistureStressPercent ||
      moisture > plantUpperMoistureStressPercent) {
    pressure += plantMoistureStressWeight;
  }
  if (nutrients < plantLowNutrientStressPercent ||
      nutrients > plantUpperNutrientStressPercent) {
    pressure += plantNutrientStressWeight;
  }
  if (temperature < plantLowTemperatureStressCelsius ||
      temperature > plantUpperTemperatureStressCelsius) {
    pressure += plantTemperatureStressWeight;
  }
  if (humidity < plantLowHumidityStressPercent) {
    pressure += plantLowHumidityStressWeight;
  }
  if (humidity > _upperHumidityStressLimit(stage)) {
    pressure += plantUpperHumidityStressWeight;
  }
  if (substratePh < plantLowSubstratePhStress ||
      substratePh > plantUpperSubstratePhStress) {
    pressure += plantSubstratePhStressWeight;
  }
  if ((lightOn && lightFactor < plantLowLightStressFactor) ||
      lightFactor > plantUpperLightStressFactor) {
    pressure += plantLightStressWeight;
  }
  return pressure;
}

double _growthFactor({
  required double moisture,
  required double nutrients,
  required double temperature,
  required double humidity,
  required double lightFactor,
  required double health,
  required PlantStage stage,
  required double substratePh,
}) {
  double closeness(double value, double center, double radius) =>
      (1 - (value - center).abs() / radius).clamp(0, 1).toDouble();
  final moistureFactor = closeness(
    moisture,
    plantOptimalMoisturePercent,
    plantMoistureGrowthTolerance,
  );
  final nutrientFactor = closeness(
    nutrients,
    plantOptimalNutrientPercent,
    plantNutrientGrowthTolerance,
  );
  final temperatureTarget = switch (stage) {
    PlantStage.seed ||
    PlantStage.germination => plantGerminationTargetTemperatureCelsius,
    PlantStage.seedling => plantSeedlingTargetTemperatureCelsius,
    PlantStage.vegetative ||
    PlantStage.preflower => plantVegetativeTargetTemperatureCelsius,
    PlantStage.flowering ||
    PlantStage.ripe => plantFloweringTargetTemperatureCelsius,
  };
  final humidityTarget = switch (stage) {
    PlantStage.seed ||
    PlantStage.germination => plantGerminationTargetHumidityPercent,
    PlantStage.seedling => plantSeedlingTargetHumidityPercent,
    PlantStage.vegetative ||
    PlantStage.preflower => plantVegetativeTargetHumidityPercent,
    PlantStage.flowering ||
    PlantStage.ripe => plantFloweringTargetHumidityPercent,
  };
  final temperatureFactor = closeness(
    temperature,
    temperatureTarget,
    plantTemperatureGrowthToleranceCelsius,
  );
  final humidityFactor = closeness(
    humidity,
    humidityTarget,
    plantHumidityGrowthTolerancePercent,
  );
  final substratePhFactor = closeness(
    substratePh,
    plantOptimalSubstratePh,
    plantSubstratePhGrowthTolerance,
  );
  final light = lightFactor.clamp(0, 1).toDouble();
  final healthFactor = health / 100;
  return moistureFactor *
      nutrientFactor *
      temperatureFactor *
      humidityFactor *
      substratePhFactor *
      light *
      healthFactor;
}

Map<String, Object?> _updatedCareStats(
  Map<String, Object?> current,
  PlantStage stage,
  bool optimal,
) {
  final existingOptimal = current[stage.name];
  final optimalSeconds = existingOptimal is int && existingOptimal >= 0
      ? existingOptimal
      : 0;
  final totalKey = '${stage.name}TotalSeconds';
  final existingTotal = current[totalKey];
  final totalSeconds = existingTotal is int && existingTotal >= 0
      ? existingTotal
      : 0;
  return {
    ...current,
    stage.name: optimalSeconds + (optimal ? 60 : 0),
    totalKey: totalSeconds + 60,
  };
}

double _phenotypeValue(PlantState plant, String key, double fallback) {
  final value = plant.phenotype[key];
  if (value is! num || !value.toDouble().isFinite) return fallback;
  if (key == 'stressTolerance' || key == 'moldSusceptibility') {
    return value.toDouble().clamp(0, 1);
  }
  return value.toDouble().clamp(0.5, 1.5);
}
