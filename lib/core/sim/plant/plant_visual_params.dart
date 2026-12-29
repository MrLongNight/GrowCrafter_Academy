import 'dart:math' as math;

import 'package:growcrafter_academy/core/config/diagnosis_config.dart';
import 'package:growcrafter_academy/core/config/plant_config.dart';
import 'package:growcrafter_academy/core/sim/climate/tent_climate.dart';
import 'package:growcrafter_academy/core/sim/diagnosis/diagnosis.dart';
import 'package:growcrafter_academy/core/sim/genetics/strain_def.dart';
import 'package:growcrafter_academy/core/sim/plant_state.dart';

/// How a plant entered the grow cycle.
enum PlantOriginMode {
  /// Started from a germinated seed (shows cotyledons in early stages).
  seed,

  /// Started from a rooted clone/cutting (skips cotyledons).
  cutting,
}

/// Moisture tier mapped to the 2D shop-pot sprite variants.
enum PotMoistureVisualState {
  /// Light, dry soil sprite variant.
  dry,

  /// Balanced moist soil sprite variant.
  normal,

  /// Saturated soil + saucer/runoff sprite variant.
  wet,
}

/// Immutable, continuous (`0.0..1.0`) visual snapshot for driving 3D timelapse
/// plants and 2D shop-pot frames from deterministic simulation state.
final class PlantVisualParams {
  /// Creates a validated visual parameter snapshot.
  PlantVisualParams({
    required this.growthProgress,
    required this.budMaturity,
    required this.originMode,
    required this.heightScale,
    required this.widthScale,
    required this.budScale,
    required List<double> strainTintRgb,
    required this.purpleFade,
    required this.autumnFade,
    required this.circadianPhase,
    required this.circadianWeight,
    required this.windSpeed,
    required this.windWeight,
    required this.droopy,
    required this.yellowLowerLeaves,
    required this.crispyTips,
    required this.curledUp,
    required this.whiteFuzz,
    required this.potMoistureState,
    Map<String, double> extraSymptoms = const {},
  }) : strainTintRgb = List<double>.unmodifiable(strainTintRgb),
       extraSymptoms = Map<String, double>.unmodifiable(extraSymptoms);

  /// Derives deterministic, continuous visual parameters from simulation state.
  factory PlantVisualParams.from({
    required PlantState plant,
    required TentClimate climate,
    required StrainDef strain,
    List<DiagnosisFinding> findings = const [],
    double timeOfDayHours = 12,
    bool lampOn = true,
    double timeAccelerationFactor = 1,
  }) {
    final originMode = _resolveOriginMode(plant);
    final rawGrowth = _computeGrowthProgress(
      plant: plant,
      strain: strain,
      originMode: originMode,
    );
    final budMaturity = _computeBudMaturity(plant: plant, strain: strain);

    final phenoHeight = _phenotypeOr(
      plant,
      'heightFactor',
      strain.heightFactor,
    );
    final phenoYield = _phenotypeOr(plant, 'yieldFactor', strain.yieldFactor);
    final heightScale = phenoHeight.clamp(0.65, 1.55).toDouble();
    final widthScale =
        (1 + (1 - (heightScale - 1) * 0.45) * 0.15 + (phenoYield - 1) * 0.2)
            .clamp(0.75, 1.4)
            .toDouble();
    final budScale = (0.75 + phenoYield * 0.35).clamp(0.65, 1.65).toDouble();

    final strainTintRgb = _strainTintFor(strain);
    final purpleFade = _computePurpleFade(
      strain: strain,
      climate: climate,
      budMaturity: budMaturity,
    );
    final autumnFade = _computeAutumnFade(
      plant: plant,
      budMaturity: budMaturity,
    );

    final normalizedHour = ((timeOfDayHours % 24) + 24) % 24;
    final circadianPhase = normalizedHour / 24;
    // Slight circadian breathing boost during timelapse so leaves visibly
    // pray under light and relax during dark periods.
    final accelBoost = timeAccelerationFactor > 10
        ? math.min<double>(1, 0.55 + math.log(timeAccelerationFactor) / 10)
        : 0.45;
    final circadianWeight = (lampOn ? accelBoost : accelBoost * 0.85)
        .clamp(0, 1)
        .toDouble();

    final air = climate.airExchangeEffectiveness.clamp(0, 1).toDouble();
    // Damp chaotic wind flutter during extreme timelapse speeds so growth and
    // circadian breathing stay crisp and readable.
    final timelapseWindDamp = timeAccelerationFactor > 30
        ? (1 / (1 + math.log(timeAccelerationFactor / 30)))
        : 1.0;
    final windSpeed = (0.45 + air * 1.35).clamp(0.35, 2).toDouble();
    final windWeight = ((0.12 + air * 0.78) * timelapseWindDamp)
        .clamp(0, 1)
        .toDouble();

    final findingBySymptom = <PlantSymptom, double>{
      for (final f in findings) f.symptom: f.confidence.clamp(0, 1).toDouble(),
    };

    final droopy = _computeDroopy(
      plant: plant,
      findingConfidence: findingBySymptom[PlantSymptom.droopy] ?? 0,
    );
    final yellowLowerLeaves = _computeYellowLowerLeaves(
      plant: plant,
      findingConfidence: findingBySymptom[PlantSymptom.yellowLowerLeaves] ?? 0,
    );
    final crispyTips = _computeCrispyTips(
      plant: plant,
      climate: climate,
      findingConfidence: findingBySymptom[PlantSymptom.crispyTips] ?? 0,
    );
    final curledUp = _computeCurledUp(
      climate: climate,
      findingConfidence: findingBySymptom[PlantSymptom.curledUp] ?? 0,
    );
    final whiteFuzz = _computeWhiteFuzz(
      plant: plant,
      climate: climate,
      strain: strain,
      findingConfidence: findingBySymptom[PlantSymptom.whiteFuzz] ?? 0,
    );

    final extraSymptoms = <String, double>{};
    final phStress = _computeSubstratePhStress(plant.substratePh);
    if (phStress > 0) {
      extraSymptoms['ph_lockout'] = phStress;
    }
    if (plant.rootHealth < 85) {
      extraSymptoms['root_stress'] = ((85 - plant.rootHealth) / 85)
          .clamp(0, 1)
          .toDouble();
    }

    final potMoistureState = _resolvePotMoistureState(plant.moisture);

    return PlantVisualParams(
      growthProgress: rawGrowth,
      budMaturity: budMaturity,
      originMode: originMode,
      heightScale: heightScale,
      widthScale: widthScale,
      budScale: budScale,
      strainTintRgb: strainTintRgb,
      purpleFade: purpleFade,
      autumnFade: autumnFade,
      circadianPhase: circadianPhase,
      circadianWeight: circadianWeight,
      windSpeed: windSpeed,
      windWeight: windWeight,
      droopy: droopy,
      yellowLowerLeaves: yellowLowerLeaves,
      crispyTips: crispyTips,
      curledUp: curledUp,
      whiteFuzz: whiteFuzz,
      potMoistureState: potMoistureState,
      extraSymptoms: extraSymptoms,
    );
  }

  /// Normalized lifecycle growth timeline (`0.0` seed -> `1.0` harvest-ready).
  final double growthProgress;

  /// Normalized flower/bud swelling progress (`0.0` vegetative -> `1.0` ripe).
  final double budMaturity;

  /// Whether the plant started as a seed or a rooted cutting.
  final PlantOriginMode originMode;

  /// Vertical proportion multiplier from strain & phenotype.
  final double heightScale;

  /// Canopy width proportion multiplier from strain & phenotype.
  final double widthScale;

  /// Bud volume multiplier from strain yield genetics.
  final double budScale;

  /// Subtle RGB multiplier (`[r, g, b]` around `1.0`) for strain foliage hue.
  final List<double> strainTintRgb;

  /// Anthocyanin/purple coloration strength (`0.0..1.0`).
  final double purpleFade;

  /// Late-flower senescence / autumn fade strength (`0.0..1.0`).
  final double autumnFade;

  /// Normalized daily cycle phase (`0.0..1.0`, `0.5` = solar noon).
  final double circadianPhase;

  /// Blend weight for the circadian leaf-breathing clip (`0.0..1.0`).
  final double circadianWeight;

  /// Playback speed multiplier for the wind-sway clip.
  final double windSpeed;

  /// Blend weight for the wind-sway clip (`0.0..1.0`).
  final double windWeight;

  /// Continuous droop morph weight (`0.0..1.0`) for moisture/root stress.
  final double droopy;

  /// Continuous lower-leaf yellowing intensity (`0.0..1.0`).
  final double yellowLowerLeaves;

  /// Continuous leaf-tip/margin burn intensity (`0.0..1.0`).
  final double crispyTips;

  /// Continuous upward leaf-edge heat curl weight (`0.0..1.0`).
  final double curledUp;

  /// Continuous powdery-mildew surface coverage (`0.0..1.0`).
  final double whiteFuzz;

  /// Soil visual state driving the 2D shop-pot sprite selection.
  final PotMoistureVisualState potMoistureState;

  /// Open-ended continuous intensities (`0.0..1.0`) for future pathogens,
  /// nutrient disorders, or training markers.
  final Map<String, double> extraSymptoms;

  /// Smoothly interpolates between two visual snapshots for high-speed
  /// timelapse rendering without frame jumps.
  PlantVisualParams lerp(PlantVisualParams other, double t) {
    final k = t.clamp(0, 1).toDouble();
    double mix(double a, double b) => a + (b - a) * k;

    final mergedKeys = <String>{
      ...extraSymptoms.keys,
      ...other.extraSymptoms.keys,
    };
    final mergedExtra = <String, double>{
      for (final key in mergedKeys)
        key: mix(extraSymptoms[key] ?? 0, other.extraSymptoms[key] ?? 0),
    };

    return PlantVisualParams(
      growthProgress: mix(growthProgress, other.growthProgress),
      budMaturity: mix(budMaturity, other.budMaturity),
      originMode: k < 0.5 ? originMode : other.originMode,
      heightScale: mix(heightScale, other.heightScale),
      widthScale: mix(widthScale, other.widthScale),
      budScale: mix(budScale, other.budScale),
      strainTintRgb: [
        mix(strainTintRgb[0], other.strainTintRgb[0]),
        mix(strainTintRgb[1], other.strainTintRgb[1]),
        mix(strainTintRgb[2], other.strainTintRgb[2]),
      ],
      purpleFade: mix(purpleFade, other.purpleFade),
      autumnFade: mix(autumnFade, other.autumnFade),
      circadianPhase: _lerpWrapped(circadianPhase, other.circadianPhase, k),
      circadianWeight: mix(circadianWeight, other.circadianWeight),
      windSpeed: mix(windSpeed, other.windSpeed),
      windWeight: mix(windWeight, other.windWeight),
      droopy: mix(droopy, other.droopy),
      yellowLowerLeaves: mix(yellowLowerLeaves, other.yellowLowerLeaves),
      crispyTips: mix(crispyTips, other.crispyTips),
      curledUp: mix(curledUp, other.curledUp),
      whiteFuzz: mix(whiteFuzz, other.whiteFuzz),
      potMoistureState: k < 0.5 ? potMoistureState : other.potMoistureState,
      extraSymptoms: mergedExtra,
    );
  }
}

PlantOriginMode _resolveOriginMode(PlantState plant) {
  final raw = plant.careStats['originMode'] ?? plant.phenotype['originMode'];
  if (raw is String && raw.toLowerCase() == 'cutting') {
    return PlantOriginMode.cutting;
  }
  return PlantOriginMode.seed;
}

double _stageFraction(PlantState plant, int durationSeconds) {
  if (durationSeconds <= 0) return 1;
  final rawStart = plant.careStats['stageStartedAtSeconds'];
  final startedAt = rawStart is int ? rawStart : 0;
  final elapsed = math.max(0, plant.ageSimSeconds - startedAt);
  return (elapsed / durationSeconds).clamp(0, 1).toDouble();
}

double _computeGrowthProgress({
  required PlantState plant,
  required StrainDef strain,
  required PlantOriginMode originMode,
}) {
  final vegSeconds = strain.type == StrainType.auto
      ? math.max(
          86400,
          plantAutoFloweringAgeSeconds -
              plantSeedGerminationSeconds -
              plantGerminationSeedlingSeconds -
              plantSeedlingVegetativeSeconds,
        )
      : math.max(86400, strain.vegRecommendedDays * 86400);
  final flowerSeconds = math.max(86400, strain.floweringDays * 86400);

  final progress = switch (plant.stage) {
    PlantStage.seed =>
      0.03 * _stageFraction(plant, plantSeedGerminationSeconds),
    PlantStage.germination =>
      0.03 + 0.06 * _stageFraction(plant, plantGerminationSeedlingSeconds),
    PlantStage.seedling =>
      0.09 + 0.13 * _stageFraction(plant, plantSeedlingVegetativeSeconds),
    PlantStage.vegetative => 0.22 + 0.30 * _stageFraction(plant, vegSeconds),
    PlantStage.preflower => 0.52 + 0.08 * _stageFraction(plant, 7 * 86400),
    PlantStage.flowering => 0.60 + 0.34 * _stageFraction(plant, flowerSeconds),
    PlantStage.ripe => 0.94 + 0.06 * _stageFraction(plant, 7 * 86400),
  };

  if (originMode == PlantOriginMode.cutting && progress < 0.18) {
    return 0.18;
  }
  return progress.clamp(0, 1).toDouble();
}

double _computeBudMaturity({
  required PlantState plant,
  required StrainDef strain,
}) {
  final flowerSeconds = math.max(86400, strain.floweringDays * 86400);
  return switch (plant.stage) {
    PlantStage.seed ||
    PlantStage.germination ||
    PlantStage.seedling ||
    PlantStage.vegetative => 0.0,
    PlantStage.preflower => 0.05 + 0.15 * _stageFraction(plant, 7 * 86400),
    PlantStage.flowering => 0.20 + 0.72 * _stageFraction(plant, flowerSeconds),
    PlantStage.ripe => 0.92 + 0.08 * _stageFraction(plant, 7 * 86400),
  }.clamp(0, 1).toDouble();
}

double _phenotypeOr(PlantState plant, String key, double fallback) {
  final v = plant.phenotype[key];
  if (v is num && v.toDouble().isFinite && v.toDouble() > 0) {
    return v.toDouble();
  }
  return fallback;
}

List<double> _strainTintFor(StrainDef strain) => switch (strain.id) {
  'amber_drift' => const [1.03, 1.02, 0.95],
  'cloudberry_fable' => const [0.98, 1.01, 1.05],
  'copper_comet' => const [1.05, 0.99, 0.93],
  'velvet_orbit' => const [0.96, 0.98, 1.04],
  'silver_meadow' => const [0.96, 1.05, 1.01],
  'night_market' => const [0.95, 0.94, 1.08],
  _ => const [1, 1, 1],
};

double _computePurpleFade({
  required StrainDef strain,
  required TentClimate climate,
  required double budMaturity,
}) {
  if (budMaturity <= 0.1) return 0;
  final geneticAffinity = switch (strain.id) {
    'night_market' => 0.72,
    'velvet_orbit' => 0.42,
    'cloudberry_fable' => 0.30,
    _ => 0.10,
  };
  final coolBonus = climate.temperatureCelsius < 20.5
      ? ((20.5 - climate.temperatureCelsius) / 6).clamp(0, 0.45).toDouble()
      : 0.0;
  return ((geneticAffinity + coolBonus) * budMaturity).clamp(0, 1).toDouble();
}

double _computeAutumnFade({
  required PlantState plant,
  required double budMaturity,
}) {
  if (plant.stage == PlantStage.ripe) {
    return (0.45 + 0.45 * ((budMaturity - 0.92) / 0.08).clamp(0, 1))
        .clamp(0, 1)
        .toDouble();
  }
  if (plant.stage == PlantStage.flowering && budMaturity > 0.72) {
    return (((budMaturity - 0.72) / 0.20) * 0.45).clamp(0, 0.45).toDouble();
  }
  return 0;
}

double _computeDroopy({
  required PlantState plant,
  required double findingConfidence,
}) {
  var value = 0.0;
  // Early warning ramp starting slightly before hard diagnosis thresholds.
  if (plant.moisture < diagnosisDryMoistureThreshold + 8) {
    value = math.max(
      value,
      ((diagnosisDryMoistureThreshold + 8 - plant.moisture) / 28)
          .clamp(0, 1)
          .toDouble(),
    );
  }
  if (plant.moisture > diagnosisWetMoistureThreshold - 6) {
    value = math.max(
      value,
      ((plant.moisture - (diagnosisWetMoistureThreshold - 6)) / 18)
          .clamp(0, 1)
          .toDouble(),
    );
  }
  if (plant.rootHealth < 70) {
    value = math.max(
      value,
      ((70 - plant.rootHealth) / 70).clamp(0, 0.9).toDouble(),
    );
  }
  return math.max(value, findingConfidence * 0.85).clamp(0, 1).toDouble();
}

double _computeYellowLowerLeaves({
  required PlantState plant,
  required double findingConfidence,
}) {
  var value = 0.0;
  if (plant.nutrients < diagnosisLowNutrientThreshold + 10) {
    value = ((diagnosisLowNutrientThreshold + 10 - plant.nutrients) / 24)
        .clamp(0, 1)
        .toDouble();
  }
  return math.max(value, findingConfidence * 0.85).clamp(0, 1).toDouble();
}

double _computeCrispyTips({
  required PlantState plant,
  required TentClimate climate,
  required double findingConfidence,
}) {
  var value = 0.0;
  if (plant.nutrients > diagnosisHighNutrientThreshold - 8) {
    value = math.max(
      value,
      ((plant.nutrients - (diagnosisHighNutrientThreshold - 8)) / 16)
          .clamp(0, 1)
          .toDouble(),
    );
  }
  if (climate.relativeHumidityPercent < diagnosisDryAirThresholdPercent + 8) {
    value = math.max(
      value,
      ((diagnosisDryAirThresholdPercent + 8 - climate.relativeHumidityPercent) /
              20)
          .clamp(0, 0.85)
          .toDouble(),
    );
  }
  return math.max(value, findingConfidence * 0.85).clamp(0, 1).toDouble();
}

double _computeCurledUp({
  required TentClimate climate,
  required double findingConfidence,
}) {
  var value = 0.0;
  if (climate.temperatureCelsius > diagnosisHeatThresholdCelsius - 2) {
    value =
        ((climate.temperatureCelsius - (diagnosisHeatThresholdCelsius - 2)) / 8)
            .clamp(0, 1)
            .toDouble();
  }
  return math.max(value, findingConfidence * 0.85).clamp(0, 1).toDouble();
}

double _computeWhiteFuzz({
  required PlantState plant,
  required TentClimate climate,
  required StrainDef strain,
  required double findingConfidence,
}) {
  if (plant.stage != PlantStage.flowering && plant.stage != PlantStage.ripe) {
    return (findingConfidence * 0.5).clamp(0, 1).toDouble();
  }
  var value = 0.0;
  if (climate.relativeHumidityPercent >
          diagnosisMoldHumidityThresholdPercent - 5 &&
      climate.airExchangeEffectiveness <
          diagnosisMoldAirExchangeThreshold + 0.15) {
    final rhExcess =
        ((climate.relativeHumidityPercent -
                    (diagnosisMoldHumidityThresholdPercent - 5)) /
                20)
            .clamp(0, 1)
            .toDouble();
    final airDeficit =
        (((diagnosisMoldAirExchangeThreshold + 0.15) -
                    climate.airExchangeEffectiveness) /
                0.5)
            .clamp(0, 1)
            .toDouble();
    value = (rhExcess * airDeficit * (0.6 + strain.moldSusceptibility * 0.6))
        .clamp(0, 1)
        .toDouble();
  }
  return math.max(value, findingConfidence * 0.85).clamp(0, 1).toDouble();
}

double _computeSubstratePhStress(double substratePh) {
  if (substratePh < plantLowSubstratePhStress) {
    return ((plantLowSubstratePhStress - substratePh) / 1.5)
        .clamp(0, 1)
        .toDouble();
  }
  if (substratePh > plantUpperSubstratePhStress) {
    return ((substratePh - plantUpperSubstratePhStress) / 1.5)
        .clamp(0, 1)
        .toDouble();
  }
  return 0;
}

PotMoistureVisualState _resolvePotMoistureState(double moisture) {
  if (moisture < 35) return PotMoistureVisualState.dry;
  if (moisture > 78) return PotMoistureVisualState.wet;
  return PotMoistureVisualState.normal;
}

double _lerpWrapped(double a, double b, double t) {
  var delta = b - a;
  if (delta > 0.5) delta -= 1;
  if (delta < -0.5) delta += 1;
  return ((a + delta * t) % 1 + 1) % 1;
}
